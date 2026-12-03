"""MatchTrip (Football Trip Planner) - Interface Web em Streamlit.

MVP v1 integrado ao motor declarativo SWI-Prolog (`prolog/rules_planner.pl`).
Toda a logica de viabilidade, pontuacao, ranking, justificativas e roteiro
e executada pelas regras em Prolog.
"""

from __future__ import annotations

from datetime import date
import html
from typing import Any

import streamlit as st

from backend.prolog_engine import (
    MatchTripPrologEngine,
    TripRequest,
    UBUNTU_INSTALL_HINT,
)


st.set_page_config(
    page_title="MatchTrip | Planejador Inteligente de Viagens Futebolisticas",
    layout="wide",
    initial_sidebar_state="collapsed",
)


CUSTOM_CSS = """
<style>
    .block-container {
        padding-top: 1.8rem;
        padding-bottom: 3rem;
        max-width: 1180px;
    }
    .mt-header {
        border-bottom: 2px solid #1b5e3a;
        padding-bottom: 0.9rem;
        margin-bottom: 1.4rem;
    }
    .mt-brand {
        font-size: 2rem;
        font-weight: 700;
        letter-spacing: -0.02em;
        color: #1b5e3a;
        margin: 0;
    }
    .mt-subtitle {
        font-size: 0.98rem;
        color: #475569;
        margin-top: 0.25rem;
    }
    .mt-card {
        border: 1px solid #cbd5e1;
        border-radius: 10px;
        padding: 1rem 1.2rem;
        margin-bottom: 0.9rem;
        background-color: #ffffff;
    }
    .mt-card-highlight {
        border: 2px solid #1b5e3a;
        border-radius: 10px;
        padding: 1.15rem 1.3rem;
        margin-bottom: 1rem;
        background-color: #f4faf6;
    }
    .mt-card-title {
        font-size: 1.15rem;
        font-weight: 700;
        color: #0f172a;
        margin-bottom: 0.35rem;
    }
    .mt-meta {
        font-size: 0.92rem;
        color: #334155;
        margin-bottom: 0.2rem;
    }
    .mt-badge {
        display: inline-block;
        padding: 0.16rem 0.55rem;
        border-radius: 999px;
        font-size: 0.78rem;
        font-weight: 600;
        margin-right: 0.4rem;
        background-color: #e2e8f0;
        color: #1e293b;
    }
    .mt-badge-match {
        background-color: #1b5e3a;
        color: #ffffff;
    }
    .mt-badge-low {
        background-color: #dcfce7;
        color: #166534;
    }
    .mt-badge-med {
        background-color: #fef9c3;
        color: #854d0e;
    }
    .mt-badge-high {
        background-color: #fee2e2;
        color: #991b1b;
    }
    .mt-day-header {
        font-size: 1.05rem;
        font-weight: 700;
        color: #1b5e3a;
        border-left: 4px solid #1b5e3a;
        padding-left: 0.65rem;
        margin-top: 1rem;
        margin-bottom: 0.6rem;
    }
</style>
"""

st.markdown(CUSTOM_CSS, unsafe_allow_html=True)


SCENARIO_PRESETS: dict[str, dict[str, Any]] = {
    "Personalizado": {},
    "Conflito completo (15/05, 3 dias, R$ 2.000)": {
        "orcamento": 2000,
        "data_inicio": date(2026, 5, 15),
        "dias": 3,
        "time_favorito": "nenhum",
        "peso_futebol": 5,
        "peso_turismo": 4,
        "peso_gastronomia": 4,
    },
    "Classico no Maracana (15/05, 3 dias, R$ 3.000, Flamengo)": {
        "orcamento": 3000,
        "data_inicio": date(2026, 5, 15),
        "dias": 3,
        "time_favorito": "flamengo",
        "peso_futebol": 5,
        "peso_turismo": 4,
        "peso_gastronomia": 3,
    },
    "Viagem curta - conflito de duracao (15/05, 2 dias, R$ 2.000)": {
        "orcamento": 2000,
        "data_inicio": date(2026, 5, 15),
        "dias": 2,
        "time_favorito": "sport",
        "peso_futebol": 5,
        "peso_turismo": 3,
        "peso_gastronomia": 4,
    },
    "Rodada economica em Curitiba (22/05, 3 dias, R$ 1.600)": {
        "orcamento": 1600,
        "data_inicio": date(2026, 5, 22),
        "dias": 3,
        "time_favorito": "nenhum",
        "peso_futebol": 4,
        "peso_turismo": 4,
        "peso_gastronomia": 4,
    },
}

CATEGORY_LABELS = {
    "estadio": "Estadio",
    "futebol": "Futebol",
    "turismo": "Turismo",
    "gastronomia": "Gastronomia",
}

EFFORT_LABELS = {
    "baixo": ("Esforco baixo", "mt-badge-low"),
    "medio": ("Esforco medio", "mt-badge-med"),
    "alto": ("Esforco alto", "mt-badge-high"),
}


def format_brl(value: int | float) -> str:
    return f"R$ {int(value):,}".replace(",", ".")


def init_state() -> None:
    defaults = {
        "orcamento": 2000,
        "data_inicio": date(2026, 5, 15),
        "dias": 3,
        "time_favorito": "nenhum",
        "peso_futebol": 5,
        "peso_turismo": 4,
        "peso_gastronomia": 4,
        "last_request": None,
        "last_response": None,
        "selected_itinerary_city": None,
        "custom_itinerary_cache": {},
    }
    for key, value in defaults.items():
        if key not in st.session_state:
            st.session_state[key] = value


def apply_preset(preset_name: str) -> None:
    preset = SCENARIO_PRESETS.get(preset_name, {})
    for key, val in preset.items():
        st.session_state[key] = val


def execute_planning(engine: MatchTripPrologEngine, req: TripRequest) -> None:
    resp = engine.plan_trip(req)
    st.session_state["last_request"] = req
    st.session_state["last_response"] = resp
    st.session_state["custom_itinerary_cache"] = {}
    if resp.ok and resp.data and resp.data.get("ranking"):
        st.session_state["selected_itinerary_city"] = resp.data["ranking"][0][
            "cidade_id"
        ]
    else:
        st.session_state["selected_itinerary_city"] = None


def render_swipl_banner(engine: MatchTripPrologEngine) -> bool:
    available, status_text = engine.get_swipl_status()
    if available:
        st.caption(f"Motor logico ativo: {status_text}")
        return True

    st.error(
        "SWI-Prolog (`swipl`) nao foi detectado neste ambiente. "
        "As decisoes do MatchTrip dependem exclusivamente do motor Prolog."
    )
    st.code("sudo apt update && sudo apt install -y swi-prolog", language="bash")
    return False


def render_tab_planejar(
    engine: MatchTripPrologEngine,
    catalog: dict[str, Any],
    swipl_ok: bool,
) -> None:
    st.subheader("Configurar parametros da viagem")
    st.write(
        "Defina suas restricoes rigidas (orcamento, data de inicio e duracao) "
        "e suas preferencias de experiencia. O motor SWI-Prolog avaliara todas "
        "as cidades e partidas da base local."
    )

    col_preset, col_btn = st.columns([3, 1])
    with col_preset:
        chosen_preset = st.selectbox(
            "Cenario rapido de teste (opcional)",
            options=list(SCENARIO_PRESETS.keys()),
            index=0,
            help=(
                "Selecione um cenario pronto para observar conflitos reais "
                "de data, orcamento e duracao."
            ),
        )
    with col_btn:
        st.markdown("<div style='height: 1.75rem;'></div>", unsafe_allow_html=True)
        if st.button("Aplicar cenario", use_container_width=True):
            if chosen_preset != "Personalizado":
                apply_preset(chosen_preset)
                st.rerun()

    club_options: list[tuple[str, str]] = [
        ("nenhum", "Nenhum (neutro / foco no melhor evento)")
    ]
    for cl in sorted(catalog.get("clubes", []), key=lambda x: x["nome"]):
        club_options.append(
            (cl["id"], f"{cl['nome']} ({cl['cidade_nome']})")
        )
    club_ids = [c[0] for c in club_options]
    club_label_map = dict(club_options)

    current_club = st.session_state["time_favorito"]
    if current_club not in club_ids:
        current_club = "nenhum"

    with st.form("form_planejar_viagem"):
        c1, c2, c3 = st.columns(3)
        with c1:
            orcamento = st.number_input(
                "Orcamento maximo (R$)",
                min_value=800,
                max_value=15000,
                step=100,
                value=int(st.session_state["orcamento"]),
            )
        with c2:
            data_inicio = st.date_input(
                "Data de inicio da viagem",
                value=st.session_state["data_inicio"],
                format="DD/MM/YYYY",
            )
        with c3:
            dias = st.slider(
                "Duracao da viagem (dias)",
                min_value=2,
                max_value=4,
                value=int(st.session_state["dias"]),
            )

        time_favorito = st.selectbox(
            "Time favorito (opcional)",
            options=club_ids,
            index=club_ids.index(current_club),
            format_func=lambda cid: club_label_map[cid],
        )

        st.markdown("**Pesos de preferencia (1 = baixo interesse, 5 = prioridade maxima)**")
        p1, p2, p3 = st.columns(3)
        with p1:
            peso_futebol = st.slider(
                "Futebol e experiencia de estadio",
                min_value=1,
                max_value=5,
                value=int(st.session_state["peso_futebol"]),
            )
        with p2:
            peso_turismo = st.slider(
                "Turismo e cultura local",
                min_value=1,
                max_value=5,
                value=int(st.session_state["peso_turismo"]),
            )
        with p3:
            peso_gastronomia = st.slider(
                "Gastronomia regional",
                min_value=1,
                max_value=5,
                value=int(st.session_state["peso_gastronomia"]),
            )

        submitted = st.form_submit_button(
            "Planejar viagem com motor SWI-Prolog",
            type="primary",
            use_container_width=True,
        )

    if submitted:
        st.session_state["orcamento"] = int(orcamento)
        st.session_state["data_inicio"] = data_inicio
        st.session_state["dias"] = int(dias)
        st.session_state["time_favorito"] = time_favorito
        st.session_state["peso_futebol"] = int(peso_futebol)
        st.session_state["peso_turismo"] = int(peso_turismo)
        st.session_state["peso_gastronomia"] = int(peso_gastronomia)

        req = TripRequest(
            orcamento=int(orcamento),
            data_inicio=data_inicio,
            dias=int(dias),
            time_favorito=time_favorito,
            peso_futebol=int(peso_futebol),
            peso_turismo=int(peso_turismo),
            peso_gastronomia=int(peso_gastronomia),
        )
        execute_planning(engine, req)
        resp = st.session_state["last_response"]
        if resp and resp.ok:
            ranking = resp.data.get("ranking", [])
            if ranking:
                top = ranking[0]
                st.success(
                    f"Planejamento concluido: {top['cidade_nome']} ({top['uf']}) "
                    f"lidera com {top['score']} pontos. Confira as abas ao lado."
                )
            else:
                st.warning(
                    "Nenhum destino satisfez todas as restricoes rigidas. "
                    "Consulte a aba 'Por que essa viagem?' para o diagnostico."
                )
        elif resp:
            st.error(resp.error or "Erro ao consultar o motor SWI-Prolog.")
            if not swipl_ok:
                st.info(UBUNTU_INSTALL_HINT)
            st.code(resp.command_preview, language="bash")

    with st.expander("Calendario de partidas cadastradas na base local (demonstracao)"):
        partidas = catalog.get("partidas", [])
        if partidas:
            rows = [
                {
                    "Data": p["data"],
                    "Horario": p["horario"],
                    "Cidade": f"{p['cidade_nome']} ({p['uf']})",
                    "Partida": f"{p['mandante']} x {p['visitante']}",
                    "Estadio": p["estadio"],
                    "Peso do Jogo": p["importancia"],
                }
                for p in sorted(partidas, key=lambda item: item["data_iso"])
            ]
            st.dataframe(rows, use_container_width=True, hide_index=True)
        else:
            st.info("Nenhuma partida carregada da base de conhecimento.")


def render_tab_destinos() -> None:
    resp = st.session_state.get("last_response")
    req: TripRequest | None = st.session_state.get("last_request")

    if resp is None or req is None:
        st.info(
            "Execute um planejamento na aba 'Planejar Viagem' para visualizar "
            "os destinos recomendados e as partidas compativeis."
        )
        return

    if not resp.ok or not resp.data:
        st.error(resp.error or "Motor SWI-Prolog indisponivel.")
        st.code(resp.command_preview, language="bash")
        return

    ranking = resp.data.get("ranking", [])
    if not ranking:
        st.warning(
            "Nenhum destino atendeu simultaneamente as restricoes de "
            "orcamento, duracao e janela de datas."
        )
        st.write(
            "Veja os motivos exatos de descarte de cada cidade na aba "
            "'Por que essa viagem?' ou ajuste orcamento, data ou duracao."
        )
        return

    top = ranking[0]
    match = top["partida"]
    folga = req.orcamento - top["custo_estimado"]

    st.subheader("Destino recomendado em 1o lugar")
    st.markdown(
        f"""
        <div class="mt-card-highlight">
            <div class="mt-card-title">
                #1 {top['cidade_nome']} ({top['uf']}) &mdash; {top['score']} pontos
            </div>
            <div class="mt-meta">
                <strong>Partida principal (Dia {top['dia_jogo']}):</strong>
                {match['mandante']} x {match['visitante']} | {match['data']} as {match['horario']}
                | {match['estadio']} ({match['importancia']})
            </div>
            <div class="mt-meta">
                <strong>Custo estimado:</strong> {format_brl(top['custo_estimado'])}
                (ingresso incluso: {format_brl(match['custo_ingresso'])} |
                folga no orcamento: {format_brl(folga)})
            </div>
            <div class="mt-meta">{top['perfil']}</div>
        </div>
        """,
        unsafe_allow_html=True,
    )

    m1, m2, m3, m4 = st.columns(4)
    m1.metric("Pontuacao total", f"{top['score']} pts")
    m2.metric("Custo estimado", format_brl(top["custo_estimado"]))
    m3.metric("Folga no orcamento", format_brl(folga))
    m4.metric("Dia do jogo no roteiro", f"Dia {top['dia_jogo']} de {req.dias}")

    st.subheader("Ranking completo de destinos viaveis")
    table_rows = []
    for item in ranking:
        p = item["partida"]
        d = item["detalhes_score"]
        table_rows.append(
            {
                "Posicao": f"#{item['posicao']}",
                "Destino": f"{item['cidade_nome']} ({item['uf']})",
                "Partida": f"{p['mandante']} x {p['visitante']}",
                "Data": f"{p['data']} {p['horario']}",
                "Estadio": p["estadio"],
                "Custo (R$)": format_brl(item["custo_estimado"]),
                "Score": item["score"],
                "Time Fav": d["time_favorito"],
                "Jogo": d["importancia_partida"],
                "Futebol": d["futebol_estadio"],
                "Turismo": d["turismo"],
                "Gastronomia": d["gastronomia"],
                "Economia": d["economia"],
            }
        )
    st.dataframe(table_rows, use_container_width=True, hide_index=True)

    st.caption(
        "Composicao de score calculada integralmente por regras declarativas "
        "em `prolog/rules_planner.pl` (`calcular_pontuacao/7` e `somar_lista/2`)."
    )


def render_tab_roteiro(engine: MatchTripPrologEngine) -> None:
    resp = st.session_state.get("last_response")
    req: TripRequest | None = st.session_state.get("last_request")

    if resp is None or req is None:
        st.info(
            "Execute um planejamento na aba 'Planejar Viagem' para gerar o "
            "roteiro diario via Prolog."
        )
        return

    if not resp.ok or not resp.data:
        st.error(resp.error or "Motor SWI-Prolog indisponivel.")
        return

    ranking = resp.data.get("ranking", [])
    if not ranking:
        st.warning(
            "Nao ha destino viavel para gerar roteiro com os criterios atuais."
        )
        return

    options = {
        item["cidade_id"]: (
            f"#{item['posicao']} {item['cidade_nome']} ({item['uf']}) - "
            f"{item['partida']['mandante']} x {item['partida']['visitante']}"
        )
        for item in ranking
    }
    option_ids = list(options.keys())
    selected_id = st.session_state.get("selected_itinerary_city")
    if selected_id not in option_ids:
        selected_id = option_ids[0]

    chosen_id = st.selectbox(
        "Visualizar roteiro gerado pelo Prolog para:",
        options=option_ids,
        index=option_ids.index(selected_id),
        format_func=lambda cid: options[cid],
    )
    st.session_state["selected_itinerary_city"] = chosen_id

    chosen_option = next(item for item in ranking if item["cidade_id"] == chosen_id)
    if chosen_id == ranking[0]["cidade_id"]:
        roteiro = resp.data.get("roteiro", [])
        esforco_ok = resp.data.get("regra_esforco_pre_jogo_ok", True)
    else:
        cache = st.session_state["custom_itinerary_cache"]
        if chosen_id not in cache:
            sub_resp = engine.build_itinerary_for_option(
                cidade_id=chosen_option["cidade_id"],
                partida_id=chosen_option["partida"]["id"],
                dia_jogo=chosen_option["dia_jogo"],
                request=req,
            )
            cache[chosen_id] = sub_resp
        sub_resp = cache[chosen_id]
        if not sub_resp.ok or not sub_resp.data:
            st.error(sub_resp.error or "Falha ao consultar roteiro no Prolog.")
            return
        roteiro = sub_resp.data.get("roteiro", [])
        esforco_ok = sub_resp.data.get("regra_esforco_pre_jogo_ok", True)

    st.subheader(
        f"Roteiro de {req.dias} dias em {chosen_option['cidade_nome']} ({chosen_option['uf']})"
    )
    if esforco_ok:
        st.success(
            "Regra de esforco verificada pelo Prolog (`roteiro_respeita_esforco/2`): "
            "nenhuma atividade de esforco alto alocada antes do jogo principal."
        )
    else:
        st.warning("Atencao: a auditoria de esforco pre-jogo sinalizou alerta.")

    for dia_info in roteiro:
        st.markdown(
            f"<div class='mt-day-header'>Dia {dia_info['dia']} &mdash; "
            f"{dia_info['papel']}</div>",
            unsafe_allow_html=True,
        )
        for ativ in dia_info.get("atividades", []):
            is_match = ativ["tipo"] == "jogo"
            card_cls = "mt-card-highlight" if is_match else "mt-card"
            cat_label = CATEGORY_LABELS.get(ativ["categoria"], ativ["categoria"])
            esf_label, esf_cls = EFFORT_LABELS.get(
                ativ["esforco"], (ativ["esforco"], "mt-badge")
            )
            match_badge = (
                "<span class='mt-badge mt-badge-match'>Evento Principal</span>"
                if is_match
                else ""
            )
            regiao_fmt = ativ["regiao"].replace("_", " ").title()
            st.markdown(
                f"""
                <div class="{card_cls}">
                    <div class="mt-meta"><strong>{ativ['turno']}</strong></div>
                    <div class="mt-card-title">{ativ['nome']}</div>
                    <div>
                        {match_badge}
                        <span class="mt-badge">{cat_label}</span>
                        <span class="mt-badge {esf_cls}">{esf_label}</span>
                        <span class="mt-badge">Regiao: {regiao_fmt}</span>
                    </div>
                </div>
                """,
                unsafe_allow_html=True,
            )


def render_tab_explicacao() -> None:
    resp = st.session_state.get("last_response")
    req: TripRequest | None = st.session_state.get("last_request")

    if resp is None or req is None:
        st.info(
            "Execute um planejamento na aba 'Planejar Viagem' para inspecionar "
            "a explicacao logica da escolha e dos descartes."
        )
        return

    if not resp.ok or not resp.data:
        st.error(resp.error or "Motor SWI-Prolog indisponivel.")
        st.code(resp.command_preview, language="bash")
        return

    ranking = resp.data.get("ranking", [])
    justificativas = resp.data.get("justificativas", [])
    rebaixados = resp.data.get("rebaixados", [])
    descartados = resp.data.get("descartados", [])

    st.subheader("1. Por que o destino principal foi escolhido")
    if ranking and justificativas:
        top = ranking[0]
        st.write(
            f"O motor logico selecionou **{top['cidade_nome']} ({top['uf']})** "
            f"com **{top['score']} pontos** pelos seguintes criterios:"
        )
        for item in justificativas:
            st.markdown(f"- **{item['codigo'].replace('_', ' ').title()}:** {item['texto']}")
    else:
        st.warning(
            "Nenhum destino cumpriu todas as restricoes rigidas nesta consulta. "
            "Veja abaixo os motivos de descarte de todas as cidades da base."
        )

    st.subheader("2. Por que outros destinos viaveis perderam posicoes")
    if rebaixados:
        for reb in rebaixados:
            with st.container():
                st.markdown(
                    f"**{reb['cidade_nome']} ({reb['uf']})** &mdash; "
                    f"{reb['score']} pts (-{reb['diferenca_lider']} pts em relacao ao 1o lugar)"
                )
                for m in reb.get("motivos", []):
                    st.markdown(f"  - {m['texto']}")
    elif ranking:
        st.info(
            "Apenas um destino satisfez todas as restricoes rigidas; "
            "nao houve outros destinos viaveis concorrentes."
        )
    else:
        st.info("Sem destinos viaveis para comparacao de ranking.")

    st.subheader("3. Por que outras cidades foram descartadas (restricoes rigidas)")
    if descartados:
        for desc in descartados:
            motivos_html = "".join(
                f"<li><strong>{html.escape(m['codigo'].replace('_', ' ').title())}:</strong> "
                f"{html.escape(m['texto'])}</li>"
                for m in desc.get("motivos", [])
            )
            st.markdown(
                f"""
                <div class="mt-card">
                    <div class="mt-card-title">
                        {html.escape(desc['cidade_nome'])} ({html.escape(desc['uf'])})
                        <span class="mt-badge">Custo ref.: {format_brl(desc['custo_referencia'])}</span>
                        <span class="mt-badge">Min. {desc['duracao_minima']} dias</span>
                    </div>
                    <ul style="margin: 0.4rem 0 0 1.2rem; color: #334155;">
                        {motivos_html}
                    </ul>
                </div>
                """,
                unsafe_allow_html=True,
            )
    else:
        st.success(
            "Nenhuma cidade foi descartada: todas atenderam orcamento, "
            "duracao e disponibilidade de partida."
        )

    with st.expander("Auditoria tecnica: consulta executada no SWI-Prolog"):
        st.write("Comando equivalente para reproducao direta no terminal Ubuntu:")
        st.code(resp.command_preview, language="bash")
        st.write("Objetivo Prolog avaliado:")
        st.code(resp.prolog_goal, language="prolog")


def main() -> None:
    init_state()
    engine = MatchTripPrologEngine()

    st.markdown(
        """
        <div class="mt-header">
            <div class="mt-brand">MatchTrip</div>
            <div class="mt-subtitle">
                Planejador Inteligente de Viagens Futebolisticas &mdash;
                Motor Logico em SWI-Prolog + Interface Web Streamlit
            </div>
        </div>
        """,
        unsafe_allow_html=True,
    )

    swipl_ok = render_swipl_banner(engine)
    catalog, _ = engine.load_catalog()

    tab1, tab2, tab3, tab4 = st.tabs(
        [
            "Planejar Viagem",
            "Destinos Recomendados & Jogos",
            "Meu Roteiro",
            "Por que essa viagem?",
        ]
    )

    with tab1:
        render_tab_planejar(engine, catalog, swipl_ok)
    with tab2:
        render_tab_destinos()
    with tab3:
        render_tab_roteiro(engine)
    with tab4:
        render_tab_explicacao()


if __name__ == "__main__":
    main()
