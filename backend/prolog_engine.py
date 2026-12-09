"""Integracao entre Python e o motor declarativo SWI-Prolog do MatchTrip.

Todas as decisoes de viabilidade, filtro obrigatorio de time favorito,
precificacao dinamica, pontuacao, ranking, justificativa, diagnostico e
montagem de roteiro sao delegadas exclusivamente ao SWI-Prolog via
`subprocess` (`swipl -q -s ... -g ... -t halt`).
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from typing import Any


ATOM_PATTERN = re.compile(r"^[a-z][a-z0-9_]*$")
VALID_TEAM_MODES = ("obrigatorio", "preferencial")

UBUNTU_INSTALL_HINT = (
    "SWI-Prolog (comando `swipl`) nao foi encontrado no PATH do sistema.\n"
    "Para instalar no Ubuntu/Debian, execute no terminal:\n\n"
    "    sudo apt update && sudo apt install -y swi-prolog\n\n"
    "Depois confirme a instalacao com `swipl --version` e recarregue esta pagina."
)


@dataclass(frozen=True)
class TripRequest:
    """Parametros de entrada do planejamento enviados ao motor Prolog."""

    orcamento: int
    data_inicio: date
    dias: int
    time_favorito: str = "nenhum"
    modo_time: str = "preferencial"
    peso_futebol: int = 5
    peso_turismo: int = 4
    peso_gastronomia: int = 3


@dataclass
class EngineResponse:
    """Resultado padronizado de uma consulta ao motor SWI-Prolog."""

    ok: bool
    swipl_available: bool
    prolog_goal: str
    command_preview: str
    data: dict[str, Any] | None = None
    error: str | None = None
    stderr: str | None = None
    install_hint: str = UBUNTU_INSTALL_HINT


class MatchTripPrologEngine:
    """Controlador de execucao do motor logico SWI-Prolog."""

    def __init__(
        self,
        project_root: Path | None = None,
        swipl_bin: str | None = None,
        timeout_seconds: int = 15,
    ) -> None:
        self.project_root = (
            Path(project_root)
            if project_root is not None
            else Path(__file__).resolve().parent.parent
        )
        self.kb_path = self.project_root / "prolog" / "kb_matchtrip.pl"
        self.rules_path = self.project_root / "prolog" / "rules_planner.pl"
        self.timeout_seconds = timeout_seconds
        self._explicit_swipl = swipl_bin or os.environ.get("SWIPL_PATH")

    def find_swipl(self) -> str | None:
        """Retorna o caminho do executavel `swipl` ou None se indisponivel."""
        if self._explicit_swipl:
            candidate = Path(self._explicit_swipl)
            if candidate.is_file() and os.access(candidate, os.X_OK):
                return str(candidate)
            found = shutil.which(self._explicit_swipl)
            if found:
                return found
        return shutil.which("swipl")

    def get_swipl_status(self) -> tuple[bool, str]:
        """Verifica se o SWI-Prolog esta instalado e retorna sua versao."""
        swipl_path = self.find_swipl()
        if not swipl_path:
            return False, "SWI-Prolog (swipl) nao encontrado no PATH."
        try:
            proc = subprocess.run(
                [swipl_path, "--version"],
                capture_output=True,
                text=True,
                encoding="utf-8",
                timeout=5,
                check=False,
            )
            version_line = (proc.stdout or proc.stderr or "").strip().splitlines()
            return True, version_line[0] if version_line else swipl_path
        except OSError as exc:
            return False, f"Falha ao executar swipl: {exc}"

    @staticmethod
    def _validate_atom(value: str, field_name: str) -> str:
        clean = value.strip()
        if not ATOM_PATTERN.match(clean):
            raise ValueError(
                f"Valor invalido para {field_name}: '{value}'. "
                "Esperado atomo Prolog em minusculas (ex.: flamengo, nenhum)."
            )
        return clean

    @staticmethod
    def _validate_team_mode(value: str) -> str:
        clean = value.strip()
        if clean not in VALID_TEAM_MODES:
            raise ValueError(
                f"Modo de time favorito invalido: '{value}'. "
                f"Use um de: {', '.join(VALID_TEAM_MODES)}."
            )
        return clean

    @staticmethod
    def _validate_int_range(
        value: int, field_name: str, min_val: int, max_val: int
    ) -> int:
        if not isinstance(value, int) or isinstance(value, bool):
            raise ValueError(f"{field_name} deve ser um numero inteiro.")
        if value < min_val or value > max_val:
            raise ValueError(
                f"{field_name} deve estar entre {min_val} e {max_val} "
                f"(recebido: {value})."
            )
        return value

    def _run_prolog_json_goal(self, goal: str) -> EngineResponse:
        rel_rules = "prolog/rules_planner.pl"
        preview = f'swipl -q -s {rel_rules} -g "{goal}" -t halt'

        if not self.rules_path.is_file() or not self.kb_path.is_file():
            return EngineResponse(
                ok=False,
                swipl_available=False,
                prolog_goal=goal,
                command_preview=preview,
                error=(
                    "Arquivos Prolog nao encontrados em "
                    f"{self.rules_path.parent}."
                ),
            )

        swipl_path = self.find_swipl()
        if not swipl_path:
            return EngineResponse(
                ok=False,
                swipl_available=False,
                prolog_goal=goal,
                command_preview=preview,
                error=(
                    "Motor SWI-Prolog indisponivel neste ambiente. "
                    "As regras declarativas exigem `swipl` instalado."
                ),
            )

        cmd = [
            swipl_path,
            "-q",
            "-s",
            str(self.rules_path),
            "-g",
            goal,
            "-t",
            "halt",
        ]
        env = dict(os.environ)
        env.setdefault("LANG", "C.UTF-8")

        try:
            proc = subprocess.run(
                cmd,
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                encoding="utf-8",
                timeout=self.timeout_seconds,
                env=env,
                check=False,
            )
        except subprocess.TimeoutExpired:
            return EngineResponse(
                ok=False,
                swipl_available=True,
                prolog_goal=goal,
                command_preview=preview,
                error=(
                    "Tempo limite excedido ao consultar SWI-Prolog "
                    f"({self.timeout_seconds}s)."
                ),
            )
        except OSError as exc:
            return EngineResponse(
                ok=False,
                swipl_available=False,
                prolog_goal=goal,
                command_preview=preview,
                error=f"Erro ao iniciar SWI-Prolog: {exc}",
            )

        stdout = (proc.stdout or "").strip()
        stderr = (proc.stderr or "").strip()

        if proc.returncode != 0:
            return EngineResponse(
                ok=False,
                swipl_available=True,
                prolog_goal=goal,
                command_preview=preview,
                error=(
                    f"SWI-Prolog encerrou com codigo {proc.returncode}. "
                    "Verifique o objetivo e a base de regras."
                ),
                stderr=stderr or stdout,
            )

        try:
            parsed = json.loads(stdout)
        except json.JSONDecodeError as exc:
            return EngineResponse(
                ok=False,
                swipl_available=True,
                prolog_goal=goal,
                command_preview=preview,
                error=f"Falha ao interpretar retorno JSON do SWI-Prolog: {exc}",
                stderr=stderr or stdout,
            )

        return EngineResponse(
            ok=True,
            swipl_available=True,
            prolog_goal=goal,
            command_preview=preview,
            data=parsed,
            stderr=stderr or None,
        )

    def plan_trip(self, request: TripRequest) -> EngineResponse:
        """Executa o planejamento completo no motor SWI-Prolog."""
        orc = self._validate_int_range(
            request.orcamento, "orcamento", 300, 50000
        )
        dias = self._validate_int_range(request.dias, "dias", 2, 4)
        time_fav = self._validate_atom(request.time_favorito, "time_favorito")
        modo_time = self._validate_team_mode(request.modo_time)
        p_fut = self._validate_int_range(
            request.peso_futebol, "peso_futebol", 1, 5
        )
        p_tur = self._validate_int_range(
            request.peso_turismo, "peso_turismo", 1, 5
        )
        p_gas = self._validate_int_range(
            request.peso_gastronomia, "peso_gastronomia", 1, 5
        )

        d = request.data_inicio
        goal = (
            f"executar_planejamento_json({orc}, "
            f"data({d.year}, {d.month}, {d.day}), {dias}, "
            f"{time_fav}, {modo_time}, {p_fut}, {p_tur}, {p_gas})"
        )
        return self._run_prolog_json_goal(goal)

    def build_itinerary_for_option(
        self,
        cidade_id: str,
        partida_id: str,
        dia_jogo: int,
        request: TripRequest,
    ) -> EngineResponse:
        """Solicita ao SWI-Prolog o roteiro de uma opcao viavel especifica."""
        cid = self._validate_atom(cidade_id, "cidade_id")
        pid = self._validate_atom(partida_id, "partida_id")
        dias = self._validate_int_range(request.dias, "dias", 2, 4)
        dj = self._validate_int_range(dia_jogo, "dia_jogo", 1, dias)
        time_fav = self._validate_atom(request.time_favorito, "time_favorito")
        modo_time = self._validate_team_mode(request.modo_time)
        p_fut = self._validate_int_range(
            request.peso_futebol, "peso_futebol", 1, 5
        )
        p_tur = self._validate_int_range(
            request.peso_turismo, "peso_turismo", 1, 5
        )
        p_gas = self._validate_int_range(
            request.peso_gastronomia, "peso_gastronomia", 1, 5
        )

        goal = (
            f"executar_roteiro_json({cid}, {pid}, {dj}, {dias}, "
            f"{time_fav}, {modo_time}, {p_fut}, {p_tur}, {p_gas})"
        )
        return self._run_prolog_json_goal(goal)

    def load_catalog(self) -> tuple[dict[str, Any], bool]:
        """Carrega cidades, clubes e partidas via SWI-Prolog (ou leitura estatica do .pl).

        A leitura estatica serve apenas para popular os seletores do formulario
        caso o usuario abra a interface antes de instalar o `swipl`; nenhuma
        regra de decisao e executada em Python.
        """
        resp = self._run_prolog_json_goal("exportar_catalogo_json")
        if resp.ok and resp.data:
            return resp.data, True
        return self._parse_kb_catalog_readonly(), False

    def _parse_kb_catalog_readonly(self) -> dict[str, Any]:
        """Extrai apenas nomes de cidades, clubes e partidas do arquivo KB."""
        catalog: dict[str, Any] = {
            "cidades": [],
            "clubes": [],
            "partidas": [],
            "cenarios_rapidos": [],
        }
        if not self.kb_path.is_file():
            return catalog

        text = self.kb_path.read_text(encoding="utf-8")
        region_labels = {
            "norte": "Norte",
            "nordeste": "Nordeste",
            "centro_oeste": "Centro-Oeste",
            "sudeste": "Sudeste",
            "sul": "Sul",
        }
        city_map: dict[str, tuple[str, str, str]] = {}
        club_map: dict[str, str] = {}
        stadium_map: dict[str, str] = {}

        city_re = re.compile(
            r"cidade\(\s*([a-z0-9_]+)\s*,\s*'([^']+)'\s*,\s*'([^']+)'\s*,"
            r"\s*([a-z0-9_]+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,"
            r"\s*'([^']+)'\s*\)\."
        )
        for m in city_re.finditer(text):
            cid, nome, uf, reg, desloc, diaria, dur_min, perfil = m.groups()
            reg_nome = region_labels.get(reg, reg)
            city_map[cid] = (nome, uf, reg_nome)
            catalog["cidades"].append(
                {
                    "id": cid,
                    "nome": nome,
                    "uf": uf,
                    "regiao": reg,
                    "regiao_nome": reg_nome,
                    "custo_deslocamento": int(desloc),
                    "custo_diaria": int(diaria),
                    "duracao_minima": int(dur_min),
                    "perfil": perfil,
                }
            )

        club_re = re.compile(
            r"clube\(\s*([a-z0-9_]+)\s*,\s*'([^']+)'\s*,\s*([a-z0-9_]+)\s*,"
            r"\s*[a-z0-9_]+\s*\)\."
        )
        for m in club_re.finditer(text):
            cl_id, nome, cid = m.groups()
            club_map[cl_id] = nome
            cidade_nome, _, reg_nome = city_map.get(cid, (cid, "", ""))
            catalog["clubes"].append(
                {
                    "id": cl_id,
                    "nome": nome,
                    "cidade_id": cid,
                    "cidade_nome": cidade_nome,
                    "regiao_nome": reg_nome,
                }
            )

        est_re = re.compile(r"estadio\(\s*([a-z0-9_]+)\s*,\s*'([^']+)'\s*,")
        for m in est_re.finditer(text):
            stadium_map[m.group(1)] = m.group(2)

        match_re = re.compile(
            r"partida\(\s*([a-z0-9_]+)\s*,\s*([a-z0-9_]+)\s*,"
            r"\s*([a-z0-9_]+)\s*,\s*([a-z0-9_]+)\s*,\s*([a-z0-9_]+)\s*,"
            r"\s*data\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)\s*,"
            r"\s*horario\(\s*(\d+)\s*,\s*(\d+)\s*\)\s*,"
            r"\s*(\d+)\s*,\s*([a-z0-9_]+)\s*,\s*(\d+)\s*\)\."
        )
        type_labels = {
            "abertura": "Abertura (1a rodada)",
            "classico": "Classico",
            "final": "Encerramento / Final (38a rodada)",
            "regular": "Rodada regular",
        }
        for m in match_re.finditer(text):
            (
                pid,
                cid,
                est,
                mand,
                vis,
                ano,
                mes,
                dia,
                hora,
                minuto,
                rodada,
                tipo,
                base,
            ) = m.groups()
            cidade_nome, uf, reg_nome = city_map.get(cid, (cid, "", ""))
            catalog["partidas"].append(
                {
                    "id": pid,
                    "cidade_id": cid,
                    "cidade_nome": cidade_nome,
                    "uf": uf,
                    "regiao_nome": reg_nome,
                    "rodada": int(rodada),
                    "data": f"{int(dia):02d}/{int(mes):02d}/{ano}",
                    "data_iso": f"{ano}-{int(mes):02d}-{int(dia):02d}",
                    "mandante": club_map.get(mand, mand),
                    "visitante": club_map.get(vis, vis),
                    "horario": f"{int(hora):02d}:{int(minuto):02d}",
                    "estadio": stadium_map.get(est, est),
                    "tipo_jogo": tipo,
                    "tipo_jogo_rotulo": type_labels.get(tipo, tipo),
                    "custo_ingresso_base": int(base),
                    "custo_ingresso": int(base),
                }
            )

        return catalog
