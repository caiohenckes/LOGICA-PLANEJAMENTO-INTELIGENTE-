"""MatchTrip (Football Trip Planner) - Interface Web em Streamlit.

Camada fina de interface integrada ao motor declarativo SWI-Prolog
(`prolog/rules_planner.pl`). Toda a logica de viabilidade, filtro rigido
de time favorito, precificacao dinamica, pontuacao, ranking, justificativas,
diagnosticos e montagem de roteiro e executada exclusivamente em Prolog.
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
    initial_sidebar_state="expanded",
)


def render_html(fragment: str) -> None:
    """Renderiza HTML diretamente via st.html sem passar pelo parser Markdown."""
    if hasattr(st, "html"):
        st.html(fragment)
    else:
        st.markdown(fragment, unsafe_allow_html=True)


CUSTOM_CSS = (
    "<style>"
    ".block-container { padding-top: 1.4rem; padding-bottom: 3rem; max-width: 1180px; }"
    # Hero com tematica limpa de viagem e deslocamento (sem emojis)
    ".mt-hero { background: linear-gradient(135deg, #f1f8f4 0%, #f8fafc 58%, #eef4f8 100%); "
    "border: 1px solid #cfe0d6; border-left: 5px solid #1b5e3a; border-radius: 14px; "
    "padding: 1.35rem 1.55rem; margin-bottom: 1.1rem; }"
    ".mt-hero-kicker { font-size: 0.74rem; font-weight: 700; letter-spacing: 0.08em; "
    "text-transform: uppercase; color: #1b5e3a; margin-bottom: 0.3rem; }"
    ".mt-hero-top { display: flex; flex-wrap: wrap; align-items: flex-end; "
    "justify-content: space-between; gap: 1rem; }"
    ".mt-brand { font-size: 2.05rem; font-weight: 800; letter-spacing: -0.025em; "
    "color: #0f172a; margin: 0; line-height: 1.1; }"
    ".mt-subtitle { font-size: 0.96rem; color: #475569; margin-top: 0.35rem; max-width: 680px; }"
    ".mt-route-strip { display: flex; align-items: center; gap: 0.55rem; "
    "background-color: #ffffff; border: 1px solid #d8e5de; border-radius: 999px; "
    "padding: 0.42rem 0.95rem; font-size: 0.8rem; font-weight: 600; color: #1e293b; }"
    ".mt-route-stop { display: inline-flex; align-items: center; gap: 0.35rem; white-space: nowrap; }"
    ".mt-route-dot { width: 8px; height: 8px; border-radius: 50%; background-color: #94a3b8; "
    "display: inline-block; }"
    ".mt-route-dot-active { background-color: #1b5e3a; }"
    ".mt-route-dash { width: 26px; border-top: 2px dashed #94a3b8; display: inline-block; }"
    ".mt-hero-pills { display: flex; flex-wrap: wrap; gap: 0.45rem; margin-top: 0.95rem; }"
    ".mt-hero-pill { font-size: 0.76rem; font-weight: 600; color: #334155; "
    "background-color: rgba(255, 255, 255, 0.85); border: 1px solid #d5e2db; "
    "border-radius: 999px; padding: 0.2rem 0.65rem; }"
    # Cards gerais e destaque
    ".mt-card { border: 1px solid #cbd5e1; border-radius: 10px; padding: 1rem 1.2rem; "
    "margin-bottom: 0.85rem; background-color: #ffffff; "
    "transition: border-color 0.2s ease, box-shadow 0.2s ease; }"
    ".mt-card:hover { border-color: #94a3b8; box-shadow: 0 3px 10px rgba(15, 23, 42, 0.05); }"
    ".mt-card-highlight { border: 2px solid #1b5e3a; border-radius: 12px; padding: 1.15rem 1.35rem; "
    "margin-bottom: 1rem; background-color: #f4faf6; }"
    ".mt-card-title { font-size: 1.08rem; font-weight: 700; color: #0f172a; margin-bottom: 0.3rem; }"
    ".mt-meta { font-size: 0.9rem; color: #334155; margin-bottom: 0.25rem; line-height: 1.45; }"
    ".mt-badges { margin-top: 0.5rem; display: flex; flex-wrap: wrap; gap: 0.38rem; }"
    ".mt-badge { display: inline-block; padding: 0.18rem 0.58rem; border-radius: 999px; "
    "font-size: 0.77rem; font-weight: 600; background-color: #e2e8f0; color: #1e293b; }"
    ".mt-badge-match { background-color: #1b5e3a; color: #ffffff; }"
    ".mt-badge-region { background-color: #dbeafe; color: #1e40af; }"
    ".mt-badge-low { background-color: #dcfce7; color: #166534; }"
    ".mt-badge-med { background-color: #fef9c3; color: #854d0e; }"
    ".mt-badge-high { background-color: #fee2e2; color: #991b1b; }"
    # Resumo da viagem no topo do roteiro
    ".mt-trip-bar { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); "
    "gap: 0.75rem; background-color: #f8fafc; border: 1px solid #cbd5e1; border-radius: 12px; "
    "padding: 0.95rem 1.15rem; margin: 0.75rem 0 1.25rem 0; }"
    ".mt-trip-bar-label { font-size: 0.72rem; font-weight: 700; text-transform: uppercase; "
    "letter-spacing: 0.06em; color: #64748b; margin-bottom: 0.2rem; }"
    ".mt-trip-bar-value { font-size: 0.94rem; font-weight: 700; color: #0f172a; }"
    ".mt-trip-bar-sub { font-size: 0.8rem; color: #475569; margin-top: 0.12rem; }"
    # Linha do tempo sequencial limpa (marcadores numerados + conector vertical discreto)
    ".mt-timeline { position: relative; margin: 0.5rem 0 1.25rem 0; }"
    ".mt-tl-day { display: flex; align-items: stretch; gap: 1.05rem; }"
    ".mt-tl-rail { display: flex; flex-direction: column; align-items: center; "
    "width: 38px; flex-shrink: 0; }"
    ".mt-tl-marker { width: 34px; height: 34px; border-radius: 50%; "
    "display: flex; align-items: center; justify-content: center; "
    "font-size: 0.9rem; font-weight: 700; background-color: #ffffff; "
    "color: #1b5e3a; border: 2px solid #1b5e3a; flex-shrink: 0; "
    "transition: background-color 0.2s ease, color 0.2s ease; }"
    ".mt-tl-marker-match { background-color: #1b5e3a; color: #ffffff; "
    "box-shadow: 0 0 0 4px rgba(27, 94, 58, 0.14); }"
    ".mt-tl-line { width: 2px; flex-grow: 1; background-color: #cbd5e1; "
    "margin: 0.35rem 0; min-height: 24px; }"
    ".mt-tl-day-last .mt-tl-line { display: none; }"
    ".mt-tl-body { flex: 1; padding-bottom: 1.4rem; min-width: 0; }"
    ".mt-tl-day-last .mt-tl-body { padding-bottom: 0.25rem; }"
    ".mt-tl-day-head { display: flex; flex-wrap: wrap; align-items: center; "
    "gap: 0.55rem; margin-bottom: 0.65rem; padding-top: 0.2rem; }"
    ".mt-tl-day-title { font-size: 1.05rem; font-weight: 700; color: #0f172a; }"
    ".mt-tl-day-role { font-size: 0.84rem; font-weight: 600; color: #475569; }"
    ".mt-tl-cards { display: flex; flex-direction: column; gap: 0.65rem; }"
    ".mt-tl-card { border: 1px solid #cbd5e1; border-radius: 10px; "
    "padding: 0.9rem 1.1rem; background-color: #ffffff; "
    "transition: border-color 0.2s ease, box-shadow 0.2s ease, transform 0.2s ease; }"
    ".mt-tl-card:hover { border-color: #1b5e3a; box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06); "
    "transform: translateY(-1px); }"
    ".mt-tl-card-match { border: 2px solid #1b5e3a; background-color: #f4faf6; }"
    ".mt-tl-card-match:hover { box-shadow: 0 5px 14px rgba(27, 94, 58, 0.12); }"
    ".mt-tl-turno { font-size: 0.78rem; font-weight: 700; letter-spacing: 0.03em; "
    "text-transform: uppercase; color: #1b5e3a; margin-bottom: 0.22rem; }"
    ".mt-tl-name { font-size: 1.02rem; font-weight: 700; color: #0f172a; line-height: 1.35; }"
    "</style>"
)

render_html(CUSTOM_CSS)


REGIONAL_SCENARIOS: list[dict[str, Any]] = [
    {
        "id": "norte_abertura",
        "regiao": "Norte",
        "label": "Norte: Abertura em Belem (Remo Obrigatorio)",
        "descricao": "Rodada 1 (abertura) no Mangueirao com filtro rigido para o Remo (R$ 2.100, 3 dias).",
        "params": {
            "orcamento": 2100,
            "data_inicio": date(2026, 1, 27),
            "dias": 3,
            "time_favorito": "remo",
            "modo_time": "obrigatorio",
            "peso_futebol": 5,
            "peso_turismo": 4,
            "peso_gastronomia": 4,
        },
    },
    {
        "id": "nordeste_bavi",
        "regiao": "Nordeste",
        "label": "Nordeste: Classico Ba-Vi em Salvador",
        "descricao": "Rodada 14 (classico) na Fonte Nova com orcamento ajustado que descarta RJ/SP (R$ 2.200, 3 dias).",
        "params": {
            "orcamento": 2200,
            "data_inicio": date(2026, 5, 15),
            "dias": 3,
            "time_favorito": "bahia",
            "modo_time": "preferencial",
            "peso_futebol": 5,
            "peso_turismo": 4,
            "peso_gastronomia": 5,
        },
    },
    {
        "id": "centro_oeste_bsb",
        "regiao": "Centro-Oeste",
        "label": "Centro-Oeste: Classico em Brasilia (Botafogo Obrigatorio)",
        "descricao": "Botafogo x Vasco na Arena Mane Garrincha com modo obrigatorio (R$ 2.400, 3 dias).",
        "params": {
            "orcamento": 2400,
            "data_inicio": date(2026, 5, 15),
            "dias": 3,
            "time_favorito": "botafogo",
            "modo_time": "obrigatorio",
            "peso_futebol": 5,
            "peso_turismo": 4,
            "peso_gastronomia": 3,
        },
    },
    {
        "id": "sudeste_final",
        "regiao": "Sudeste",
        "label": "Sudeste: Final (38a Rodada) no Maracana",
        "descricao": "Flamengo x Palmeiras na rodada decisiva com acrescimo dinamico de final (R$ 3.500, 3 dias).",
        "params": {
            "orcamento": 3500,
            "data_inicio": date(2026, 12, 1),
            "dias": 3,
            "time_favorito": "flamengo",
            "modo_time": "obrigatorio",
            "peso_futebol": 5,
            "peso_turismo": 4,
            "peso_gastronomia": 3,
        },
    },
    {
        "id": "sul_athletiba",
        "regiao": "Sul",
        "label": "Sul: Athletiba Economico em Curitiba",
        "descricao": "Rodada 23 (classico) na Ligga Arena dentro de orcamento enxuto (R$ 1.800, 3 dias).",
        "params": {
            "orcamento": 1800,
            "data_inicio": date(2026, 8, 21),
            "dias": 3,
            "time_favorito": "athletico_pr",
            "modo_time": "preferencial",
            "peso_futebol": 5,
            "peso_turismo": 4,
            "peso_gastronomia": 4,
        },
    },
    {
        "id": "bloqueio_rigido",
        "regiao": "Restricao Rigida",
        "label": "Bloqueio Rigido: Fla-Flu acima do orcamento",
        "descricao": "Flamengo obrigatorio com R$ 2.000 em 15/05: Prolog bloqueia e explica excesso do classico sem substituir o time.",
        "params": {
            "orcamento": 2000,
            "data_inicio": date(2026, 5, 15),
            "dias": 3,
            "time_favorito": "flamengo",
            "modo_time": "obrigatorio",
            "peso_futebol": 5,
            "peso_turismo": 4,
            "peso_gastronomia": 3,
        },
    },
    {
        "id": "manha_santos",
        "regiao": "Turno Manha",
        "label": "Jogo Matinal (11h) + 2 dias: Santos na Vila Belmiro",
        "descricao": "Classico Santos x Corinthians as 11h00 com viagem curta de 2 dias e roteiro pos-jogo.",
        "params": {
            "orcamento": 1900,
            "data_inicio": date(2026, 5, 16),
            "dias": 2,
            "time_favorito": "santos",
            "modo_time": "obrigatorio",
            "peso_futebol": 5,
            "peso_turismo": 3,
            "peso_gastronomia": 4,
        },
    },
]

TEAM_MODE_LABELS = {
    "obrigatorio": "Obrigatorio (Prioridade Maxima / Filtro Rigido)",
    "preferencial": "Preferencial (Bonus de Pontuacao)",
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

SHIFT_LABELS = {
    "manha": "Manha",
    "tarde": "Tarde",
    "noite": "Noite",
}


def format_brl(value: int | float) -> str:
    return f"R$ {int(value):,}".replace(",", ".")


def init_state() -> None:
    defaults = {
        "orcamento": 2200,
        "data_inicio": date(2026, 5, 15),
        "dias": 3,
        "time_favorito": "bahia",
        "modo_time": "preferencial",
        "peso_futebol": 5,
        "peso_turismo": 4,
        "peso_gastronomia": 4,
        "last_request": None,
        "last_response": None,
        "selected_itinerary_city": None,
        "custom_itinerary_cache": {},
        "active_scenario_label": None,
    }
    for key, value in defaults.items():
        if key not in st.session_state:
            st.session_state[key] = value


def build_request_from_state() -> TripRequest:
    return TripRequest(
        orcamento=int(st.session_state["orcamento"]),
        data_inicio=st.session_state["data_inicio"],
        dias=int(st.session_state["dias"]),
        time_favorito=str(st.session_state["time_favorito"]),
        modo_time=str(st.session_state["modo_time"]),
        peso_futebol=int(st.session_state["peso_futebol"]),
        peso_turismo=int(st.session_state["peso_turismo"]),
        peso_gastronomia=int(st.session_state["peso_gastronomia"]),
    )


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


def apply_and_run_scenario(
    engine: MatchTripPrologEngine, scenario: dict[str, Any]
) -> None:
    for key, val in scenario["params"].items():
        st.session_state[key] = val
    st.session_state["active_scenario_label"] = scenario["label"]
    req = build_request_from_state()
    execute_planning(engine, req)


def build_hero_html() -> str:
    """Cabecalho limpo com tematica de viagem/deslocamento e zero emojis."""
    return (
        '<div class="mt-hero">'
        '<div class="mt-hero-kicker">Roteiro de Viagem Futebolistica &middot; '
        "Brasileirao Serie A 2026</div>"
        '<div class="mt-hero-top">'
        "<div>"
        '<div class="mt-brand">MatchTrip</div>'
        '<div class="mt-subtitle">Planejador inteligente de deslocamento, '
        "jogos e roteiros diarios nas 5 regioes do Brasil, com inferencia "
        "simbolica integral em SWI-Prolog.</div>"
        "</div>"
        '<div class="mt-route-strip">'
        '<span class="mt-route-stop"><span class="mt-route-dot"></span>Origem</span>'
        '<span class="mt-route-dash"></span>'
        '<span class="mt-route-stop"><span class="mt-route-dot mt-route-dot-active"></span>'
        "Cidade &amp; Estadio</span>"
        '<span class="mt-route-dash"></span>'
        '<span class="mt-route-stop"><span class="mt-route-dot mt-route-dot-active"></span>'
        "Roteiro Diario</span>"
        "</div>"
        "</div>"
        '<div class="mt-hero-pills">'
        '<span class="mt-hero-pill">5 Regioes do Brasil</span>'
        '<span class="mt-hero-pill">20 Clubes Serie A 2026</span>'
        '<span class="mt-hero-pill">Prioridade Obrigatoria / Preferencial</span>'
        '<span class="mt-hero-pill">Precificacao Dinamica de Eventos</span>'
        '<span class="mt-hero-pill">100% Decisao em SWI-Prolog</span>'
        "</div>"
        "</div>"
    )


def build_itinerary_summary_html(
    chosen_option: dict[str, Any], dias: int
) -> str:
    match = chosen_option["partida"]
    turno_lbl = SHIFT_LABELS.get(
        match.get("turno_jogo", ""), match.get("turno_jogo", "")
    )
    return (
        '<div class="mt-trip-bar">'
        "<div>"
        '<div class="mt-trip-bar-label">Destino da Viagem</div>'
        f'<div class="mt-trip-bar-value">{html.escape(chosen_option["cidade_nome"])} '
        f'({html.escape(chosen_option["uf"])})</div>'
        f'<div class="mt-trip-bar-sub">Regiao {html.escape(chosen_option.get("regiao_nome", ""))} '
        f"&middot; {dias} dias</div>"
        "</div>"
        "<div>"
        '<div class="mt-trip-bar-label">Partida Principal</div>'
        f'<div class="mt-trip-bar-value">{html.escape(match["mandante"])} x '
        f'{html.escape(match["visitante"])}</div>'
        f'<div class="mt-trip-bar-sub">Rodada {match["rodada"]} &middot; '
        f'{html.escape(match["tipo_jogo_rotulo"])}</div>'
        "</div>"
        "<div>"
        '<div class="mt-trip-bar-label">Estadio &amp; Turno</div>'
        f'<div class="mt-trip-bar-value">{html.escape(match["estadio"])}</div>'
        f'<div class="mt-trip-bar-sub">Dia {chosen_option["dia_jogo"]} de {dias} &middot; '
        f'{html.escape(match["data"])} as {html.escape(match["horario"])} '
        f"({html.escape(turno_lbl)})</div>"
        "</div>"
        "<div>"
        '<div class="mt-trip-bar-label">Custo Estimado</div>'
        f'<div class="mt-trip-bar-value">{format_brl(chosen_option["custo_estimado"])}</div>'
        f'<div class="mt-trip-bar-sub">Ingresso final: '
        f'{format_brl(match["custo_ingresso"])}</div>'
        "</div>"
        "</div>"
    )


def build_timeline_activity_html(ativ: dict[str, Any]) -> str:
    is_match = ativ["tipo"] == "jogo"
    card_cls = "mt-tl-card mt-tl-card-match" if is_match else "mt-tl-card"
    cat_label = CATEGORY_LABELS.get(ativ["categoria"], ativ["categoria"])
    esf_label, esf_cls = EFFORT_LABELS.get(
        ativ["esforco"], (ativ["esforco"], "mt-badge")
    )
    regiao_fmt = ativ["regiao"].replace("_", " ").title()

    badges: list[str] = []
    if is_match:
        badges.append(
            '<span class="mt-badge mt-badge-match">Evento Principal</span>'
        )
    badges.append(f'<span class="mt-badge">{html.escape(cat_label)}</span>')
    badges.append(
        f'<span class="mt-badge {esf_cls}">{html.escape(esf_label)}</span>'
    )
    badges.append(
        f'<span class="mt-badge">Regiao: {html.escape(regiao_fmt)}</span>'
    )

    return (
        f'<div class="{card_cls}">'
        f'<div class="mt-tl-turno">{html.escape(str(ativ["turno"]))}</div>'
        f'<div class="mt-tl-name">{html.escape(str(ativ["nome"]))}</div>'
        f'<div class="mt-badges">{"".join(badges)}</div>'
        "</div>"
    )


def build_itinerary_timeline_html(
    roteiro: list[dict[str, Any]], dia_jogo: int
) -> str:
    """Monta a linha do tempo vertical numerada (1..N) com conector continuo."""
    total_days = len(roteiro)
    day_blocks: list[str] = []

    for idx, dia_info in enumerate(roteiro):
        dia_num = int(dia_info["dia"])
        is_match_day = dia_num == dia_jogo
        is_last = idx == total_days - 1

        row_cls = "mt-tl-day mt-tl-day-last" if is_last else "mt-tl-day"
        marker_cls = (
            "mt-tl-marker mt-tl-marker-match" if is_match_day else "mt-tl-marker"
        )
        match_day_pill = (
            '<span class="mt-badge mt-badge-match">Dia da Partida</span>'
            if is_match_day
            else ""
        )

        cards_html = "".join(
            build_timeline_activity_html(ativ)
            for ativ in dia_info.get("atividades", [])
        )

        day_blocks.append(
            f'<div class="{row_cls}">'
            '<div class="mt-tl-rail">'
            f'<div class="{marker_cls}">{dia_num}</div>'
            '<div class="mt-tl-line"></div>'
            "</div>"
            '<div class="mt-tl-body">'
            '<div class="mt-tl-day-head">'
            f'<span class="mt-tl-day-title">Dia {dia_num}</span>'
            f'<span class="mt-tl-day-role">&mdash; {html.escape(str(dia_info["papel"]))}</span>'
            f"{match_day_pill}"
            "</div>"
            f'<div class="mt-tl-cards">{cards_html}</div>'
            "</div>"
            "</div>"
        )

    return f'<div class="mt-timeline">{"".join(day_blocks)}</div>'


def build_highlight_destination_html(
    top: dict[str, Any], folga: int
) -> str:
    match = top["partida"]
    turno_lbl = SHIFT_LABELS.get(
        match.get("turno_jogo", ""), match.get("turno_jogo", "")
    )
    acresc_total = int(match.get("acrescimo_total", 0))
    acresc_txt = (
        f" | acrescimo dinamico: {format_brl(acresc_total)}"
        if acresc_total > 0
        else " | sem acrescimo de evento"
    )
    return (
        '<div class="mt-card-highlight">'
        f'<div class="mt-card-title">#{top["posicao"]} '
        f'{html.escape(top["cidade_nome"])} ({html.escape(top["uf"])}) &mdash; '
        f'{top["score"]} pontos '
        f'<span class="mt-badge mt-badge-region">{html.escape(top.get("regiao_nome", ""))}</span>'
        "</div>"
        f'<div class="mt-meta"><strong>Partida principal (Dia {top["dia_jogo"]} | '
        f'Rodada {match["rodada"]}):</strong> '
        f'{html.escape(match["mandante"])} x {html.escape(match["visitante"])} | '
        f'{html.escape(match["data"])} as {html.escape(match["horario"])} ({html.escape(turno_lbl)}) | '
        f'{html.escape(match["estadio"])} [{html.escape(match["tipo_jogo_rotulo"])}]</div>'
        f'<div class="mt-meta"><strong>Custo estimado:</strong> {format_brl(top["custo_estimado"])} '
        f'(ingresso final: {format_brl(match["custo_ingresso"])}, '
        f'base {format_brl(match["custo_ingresso_base"])}{acresc_txt} | '
        f'folga no orcamento: {format_brl(folga)})</div>'
        f'<div class="mt-meta">{html.escape(top["perfil"])}</div>'
        "</div>"
    )


def build_discarded_card_html(desc: dict[str, Any]) -> str:
    motivos_html = "".join(
        f"<li><strong>{html.escape(m['codigo'].replace('_', ' ').title())}:</strong> "
        f"{html.escape(m['texto'])}</li>"
        for m in desc.get("motivos", [])
    )
    regiao_badge = (
        f'<span class="mt-badge mt-badge-region">{html.escape(desc["regiao_nome"])}</span>'
        if desc.get("regiao_nome")
        else ""
    )
    return (
        '<div class="mt-card">'
        '<div class="mt-card-title">'
        f'{html.escape(desc["cidade_nome"])} ({html.escape(desc["uf"])}) '
        f"{regiao_badge}"
        f'<span class="mt-badge">Custo ref.: {format_brl(desc["custo_referencia"])}</span>'
        f'<span class="mt-badge">Min. {desc["duracao_minima"]} dias</span>'
        "</div>"
        f'<ul style="margin: 0.4rem 0 0 1.2rem; color: #334155;">{motivos_html}</ul>'
        "</div>"
    )


def render_swipl_banner(engine: MatchTripPrologEngine) -> bool:
    available, status_text = engine.get_swipl_status()
    if available:
        st.caption(f"Motor logico ativo: {status_text} | Base: Brasileirao Serie A 2026")
        return True

    st.error(
        "SWI-Prolog (`swipl`) nao foi detectado neste ambiente. "
        "As decisoes do MatchTrip dependem exclusivamente do motor Prolog."
    )
    st.code("sudo apt update && sudo apt install -y swi-prolog", language="bash")
    return False


def render_sidebar_scenarios(engine: MatchTripPrologEngine) -> None:
    with st.sidebar:
        st.header("Cenarios Rapidos por Regiao")
        st.caption(
            "Clique em qualquer atalho abaixo para executar uma consulta real "
            "no motor SWI-Prolog cobrindo as 5 regioes do Brasil e restricoes."
        )
        for sc in REGIONAL_SCENARIOS:
            if st.button(
                sc["label"],
                key=f"sb_sc_{sc['id']}",
                help=sc["descricao"],
                width="stretch",
            ):
                apply_and_run_scenario(engine, sc)
                st.rerun()

        st.divider()
        st.caption(
            "Regras ativas em `prolog/rules_planner.pl`: "
            "filtro obrigatorio/preferencial de time, precificacao dinamica "
            "(abertura/classico/final), roteiro sem repeticao por turno e "
            "auditoria de esforco pre-jogo."
        )


def render_search_diagnostics(data: dict[str, Any], has_ranking: bool) -> None:
    diags = data.get("diagnostico_busca", [])
    if not diags:
        return
    if has_ranking:
        for item in diags:
            st.info(item["texto"])
    else:
        for item in diags:
            st.error(
                f"**{item['codigo'].replace('_', ' ').title()}:** {item['texto']}"
            )


def render_tab_planejar(
    engine: MatchTripPrologEngine,
    catalog: dict[str, Any],
    swipl_ok: bool,
) -> None:
    st.subheader("Cenarios Rapidos (5 Regioes do Brasil + Restricoes)")
    st.write(
        "Escolha um cenario pronto para acionar imediatamente o motor SWI-Prolog "
        "ou configure os parametros personalizados logo abaixo."
    )

    row1 = st.columns(3)
    row2 = st.columns(4)
    for idx, sc in enumerate(REGIONAL_SCENARIOS[:3]):
        with row1[idx]:
            if st.button(
                sc["label"],
                key=f"top_sc_{sc['id']}",
                help=sc["descricao"],
                width="stretch",
            ):
                apply_and_run_scenario(engine, sc)
                st.rerun()
    for idx, sc in enumerate(REGIONAL_SCENARIOS[3:]):
        with row2[idx]:
            if st.button(
                sc["label"],
                key=f"top_sc_{sc['id']}",
                help=sc["descricao"],
                width="stretch",
            ):
                apply_and_run_scenario(engine, sc)
                st.rerun()

    st.divider()
    st.subheader("Configurar parametros da viagem")

    club_options: list[tuple[str, str]] = [
        ("nenhum", "Nenhum (neutro / foco no melhor evento)")
    ]
    for cl in sorted(catalog.get("clubes", []), key=lambda x: x["nome"]):
        reg_suffix = f" - {cl['regiao_nome']}" if cl.get("regiao_nome") else ""
        club_options.append(
            (cl["id"], f"{cl['nome']} ({cl['cidade_nome']}{reg_suffix})")
        )
    club_ids = [c[0] for c in club_options]
    club_label_map = dict(club_options)

    current_club = st.session_state["time_favorito"]
    if current_club not in club_ids:
        current_club = "nenhum"

    mode_ids = list(TEAM_MODE_LABELS.keys())
    current_mode = st.session_state["modo_time"]
    if current_mode not in mode_ids:
        current_mode = "preferencial"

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

        t1, t2 = st.columns(2)
        with t1:
            time_favorito = st.selectbox(
                "Time favorito (Campeonato Brasileiro Serie A 2026)",
                options=club_ids,
                index=club_ids.index(current_club),
                format_func=lambda cid: club_label_map[cid],
            )
        with t2:
            modo_time = st.radio(
                "Prioridade do time favorito",
                options=mode_ids,
                index=mode_ids.index(current_mode),
                format_func=lambda m: TEAM_MODE_LABELS[m],
                help=(
                    "Obrigatorio: o Prolog so aceita viagens em que seu time joga "
                    "(falha com diagnostico se nao houver jogo viavel). "
                    "Preferencial: concede alto bonus, mas permite outros jogos."
                ),
            )

        st.markdown(
            "**Pesos de preferencia (1 = baixo interesse, 5 = prioridade maxima)**"
        )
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
            width="stretch",
        )

    if submitted:
        st.session_state["orcamento"] = int(orcamento)
        st.session_state["data_inicio"] = data_inicio
        st.session_state["dias"] = int(dias)
        st.session_state["time_favorito"] = time_favorito
        st.session_state["modo_time"] = modo_time
        st.session_state["peso_futebol"] = int(peso_futebol)
        st.session_state["peso_turismo"] = int(peso_turismo)
        st.session_state["peso_gastronomia"] = int(peso_gastronomia)
        st.session_state["active_scenario_label"] = None

        req = build_request_from_state()
        execute_planning(engine, req)

    resp = st.session_state.get("last_response")
    if resp is not None:
        if st.session_state.get("active_scenario_label"):
            st.caption(
                f"Ultimo cenario executado: {st.session_state['active_scenario_label']}"
            )
        if resp.ok and resp.data:
            ranking = resp.data.get("ranking", [])
            if ranking:
                top = ranking[0]
                match = top["partida"]
                st.success(
                    f"Planejamento concluido: {top['cidade_nome']} ({top['uf']}, "
                    f"{top.get('regiao_nome', '')}) lidera com {top['score']} pontos "
                    f"({match['mandante']} x {match['visitante']} - Rodada {match['rodada']}). "
                    "Confira as abas ao lado."
                )
                render_search_diagnostics(resp.data, has_ranking=True)
            else:
                st.warning(
                    "Nenhum destino satisfez todas as restricoes rigidas desta consulta."
                )
                render_search_diagnostics(resp.data, has_ranking=False)
        else:
            st.error(resp.error or "Erro ao consultar o motor SWI-Prolog.")
            if not swipl_ok:
                st.info(UBUNTU_INSTALL_HINT)
            st.code(resp.command_preview, language="bash")

    with st.expander(
        "Calendario cadastrado na base Prolog — Brasileirao Serie A 2026"
    ):
        partidas = catalog.get("partidas", [])
        if partidas:
            rows = [
                {
                    "Rodada": f"R{p['rodada']}",
                    "Data": p["data"],
                    "Horario": p["horario"],
                    "Regiao": p.get("regiao_nome", ""),
                    "Cidade": f"{p['cidade_nome']} ({p['uf']})",
                    "Partida": f"{p['mandante']} x {p['visitante']}",
                    "Estadio": p["estadio"],
                    "Tipo de Jogo": p["tipo_jogo_rotulo"],
                    "Ingresso Base": format_brl(p["custo_ingresso_base"]),
                    "Acresc. Evento": format_brl(p.get("acrescimo_total", 0)),
                    "Ingresso Final": format_brl(p["custo_ingresso"]),
                }
                for p in sorted(
                    partidas, key=lambda item: (item["data_iso"], item["horario"])
                )
            ]
            st.dataframe(rows, width="stretch", hide_index=True)
        else:
            st.info("Nenhuma partida carregada da base de conhecimento.")


def render_tab_destinos() -> None:
    resp = st.session_state.get("last_response")
    req: TripRequest | None = st.session_state.get("last_request")

    if resp is None or req is None:
        st.info(
            "Execute um planejamento ou clique em um Cenario Rapido na aba "
            "'Planejar Viagem' para visualizar os destinos recomendados."
        )
        return

    if not resp.ok or not resp.data:
        st.error(resp.error or "Motor SWI-Prolog indisponivel.")
        st.code(resp.command_preview, language="bash")
        return

    ranking = resp.data.get("ranking", [])
    if not ranking:
        st.warning(
            "Nenhum destino atendeu simultaneamente as restricoes rigidas ativas."
        )
        render_search_diagnostics(resp.data, has_ranking=False)
        st.write(
            "Veja os motivos exatos de descarte de cada cidade na aba "
            "'Por que essa viagem?' ou ajuste orcamento, data, duracao ou modo de time."
        )
        return

    render_search_diagnostics(resp.data, has_ranking=True)

    top = ranking[0]
    folga = req.orcamento - top["custo_estimado"]

    st.subheader("Destino recomendado em 1o lugar")
    render_html(build_highlight_destination_html(top, folga))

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
                "Regiao": item.get("regiao_nome", ""),
                "Destino": f"{item['cidade_nome']} ({item['uf']})",
                "Rodada": f"R{p['rodada']}",
                "Partida": f"{p['mandante']} x {p['visitante']}",
                "Tipo": p["tipo_jogo_rotulo"],
                "Data": f"{p['data']} {p['horario']}",
                "Estadio": p["estadio"],
                "Acresc. Evento": format_brl(p.get("acrescimo_total", 0)),
                "Custo Total": format_brl(item["custo_estimado"]),
                "Score": item["score"],
                "Time Fav": d["time_favorito"],
                "Peso Jogo": d["importancia_partida"],
                "Futebol": d["futebol_estadio"],
                "Turismo": d["turismo"],
                "Gastronomia": d["gastronomia"],
                "Economia": d["economia"],
            }
        )
    st.dataframe(table_rows, width="stretch", hide_index=True)

    st.caption(
        "Viabilidade, precificacao dinamica (`custo_viagem/4`) e score "
        "(`calcular_pontuacao/7`) calculados integralmente em `prolog/rules_planner.pl`."
    )


def render_tab_roteiro(engine: MatchTripPrologEngine) -> None:
    resp = st.session_state.get("last_response")
    req: TripRequest | None = st.session_state.get("last_request")

    if resp is None or req is None:
        st.info(
            "Execute um planejamento na aba 'Planejar Viagem' para gerar o "
            "roteiro diario via SWI-Prolog."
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
        render_search_diagnostics(resp.data, has_ranking=False)
        return

    options = {
        item["cidade_id"]: (
            f"#{item['posicao']} {item['cidade_nome']} ({item['uf']}) - "
            f"{item['partida']['mandante']} x {item['partida']['visitante']} "
            f"(R{item['partida']['rodada']})"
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

    chosen_option = next(
        item for item in ranking if item["cidade_id"] == chosen_id
    )
    if chosen_id == ranking[0]["cidade_id"]:
        roteiro = resp.data.get("roteiro", [])
        esforco_ok = resp.data.get("regra_esforco_pre_jogo_ok", True)
        dias_ok = resp.data.get("roteiro_dias_completos_ok", True)
        sem_dup_ok = resp.data.get("roteiro_sem_duplicacoes_ok", True)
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
        dias_ok = sub_resp.data.get("roteiro_dias_completos_ok", True)
        sem_dup_ok = sub_resp.data.get("roteiro_sem_duplicacoes_ok", True)

    st.subheader(
        f"Linha do Tempo da Viagem — {chosen_option['cidade_nome']} "
        f"({chosen_option['uf']})"
    )

    render_html(build_itinerary_summary_html(chosen_option, req.dias))

    if esforco_ok and dias_ok and sem_dup_ok:
        st.success(
            "Auditorias declarativas aprovadas pelo Prolog: "
            "sem esforco alto antes do jogo (`roteiro_respeita_esforco/2`), "
            "todos os dias preenchidos (`roteiro_cobre_dias/2`) e "
            "zero atracoes duplicadas (`roteiro_sem_duplicacoes/1`)."
        )
    else:
        st.warning(
            "Atencao: uma das auditorias declarativas do roteiro sinalizou alerta."
        )

    render_html(
        build_itinerary_timeline_html(roteiro, int(chosen_option["dia_jogo"]))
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

    st.subheader("1. Diagnostico geral e justificativa da escolha")
    render_search_diagnostics(resp.data, has_ranking=bool(ranking))

    if ranking and justificativas:
        top = ranking[0]
        st.write(
            f"O motor logico selecionou **{top['cidade_nome']} ({top['uf']})** "
            f"com **{top['score']} pontos** pelos seguintes criterios:"
        )
        for item in justificativas:
            st.markdown(
                f"- **{item['codigo'].replace('_', ' ').title()}:** {item['texto']}"
            )
    elif not resp.data.get("diagnostico_busca"):
        st.warning(
            "Nenhum destino cumpriu todas as restricoes rigidas nesta consulta. "
            "Veja abaixo os motivos de descarte de cada cidade da base."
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
            "Apenas um destino satisfez todas as restricoes rigidas ativas; "
            "nao houve outros destinos viaveis concorrentes."
        )
    else:
        st.info("Sem destinos viaveis para comparacao de ranking.")

    st.subheader("3. Por que outras cidades foram descartadas (restricoes rigidas)")
    if descartados:
        for desc in descartados:
            render_html(build_discarded_card_html(desc))
    else:
        st.success(
            "Nenhuma cidade foi descartada: todas atenderam orcamento, "
            "duracao, janela de datas e filtro de time favorito."
        )

    with st.expander("Auditoria tecnica: consulta executada no SWI-Prolog"):
        st.write("Comando equivalente para reproducao direta no terminal Ubuntu:")
        st.code(resp.command_preview, language="bash")
        st.write("Objetivo Prolog avaliado:")
        st.code(resp.prolog_goal, language="prolog")


def main() -> None:
    init_state()
    engine = MatchTripPrologEngine()

    render_html(build_hero_html())

    swipl_ok = render_swipl_banner(engine)
    catalog, _ = engine.load_catalog()

    render_sidebar_scenarios(engine)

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
