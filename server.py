from __future__ import annotations
from fastapi.middleware.cors import CORSMiddleware
"""Camada HTTP fina em FastAPI para conectar o front-end web ao motor SWI-Prolog.

Este servidor atua exclusivamente como ponte de entrada/saida: recebe os
parametros do formulario, delega 100% da inferencia ao `MatchTripPrologEngine`
(`prolog/rules_planner.pl`) e devolve o JSON retornado pelo SWI-Prolog.
"""


from datetime import date
from pathlib import Path
from typing import Any

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

from backend.prolog_engine import MatchTripPrologEngine, TripRequest


PROJECT_ROOT = Path(__file__).resolve().parent
FRONTEND_DIR = PROJECT_ROOT / "frontend"

engine = MatchTripPrologEngine(project_root=PROJECT_ROOT)

app = FastAPI(
    title="MatchTrip API",
    description=(
        "Ponte HTTP fina entre o front-end editorial do MatchTrip e o motor "
        "declarativo SWI-Prolog (MC336)."
    ),
    version="1.0.0",
)


class PlanPayload(BaseModel):
    orcamento: int = Field(..., ge=300, le=50000)
    data_inicio: date
    dias: int = Field(..., ge=2, le=4)
    time_favorito: str = Field(default="nenhum")
    modo_time: str = Field(default="preferencial")
    peso_futebol: int = Field(default=5, ge=1, le=5)
    peso_turismo: int = Field(default=4, ge=1, le=5)
    peso_gastronomia: int = Field(default=3, ge=1, le=5)


class ItineraryPayload(BaseModel):
    cidade_id: str
    partida_id: str
    dia_jogo: int = Field(..., ge=1, le=4)
    dias: int = Field(..., ge=2, le=4)
    time_favorito: str = Field(default="nenhum")
    modo_time: str = Field(default="preferencial")
    peso_futebol: int = Field(default=5, ge=1, le=5)
    peso_turismo: int = Field(default=4, ge=1, le=5)
    peso_gastronomia: int = Field(default=3, ge=1, le=5)


@app.get("/api/status")
def api_status() -> dict[str, Any]:
    """Retorna a disponibilidade e a versao do executavel `swipl`."""
    available, version = engine.get_swipl_status()
    return {
        "available": available,
        "version": version,
    }


@app.get("/api/catalog")
def api_catalog() -> dict[str, Any]:
    """Retorna 14 cidades, 20 clubes e 380 partidas diretamente do motor Prolog."""
    catalog, via_prolog = engine.load_catalog()
    return {
        "ok": True,
        "via_prolog": via_prolog,
        **catalog,
    }


@app.post("/api/plan")
def api_plan(payload: PlanPayload) -> JSONResponse:
    """Executa o planejamento completo no motor SWI-Prolog."""
    req = TripRequest(
        orcamento=payload.orcamento,
        data_inicio=payload.data_inicio,
        dias=payload.dias,
        time_favorito=payload.time_favorito,
        modo_time=payload.modo_time,
        peso_futebol=payload.peso_futebol,
        peso_turismo=payload.peso_turismo,
        peso_gastronomia=payload.peso_gastronomia,
    )
    try:
        resp = engine.plan_trip(req)
    except ValueError as exc:
        return JSONResponse(
            status_code=400,
            content={
                "ok": False,
                "prolog_goal": "",
                "command_preview": "",
                "data": None,
                "error": str(exc),
            },
        )

    status_code = 200 if resp.ok else 503 if not resp.swipl_available else 500
    return JSONResponse(
        status_code=status_code,
        content={
            "ok": resp.ok,
            "prolog_goal": resp.prolog_goal,
            "command_preview": resp.command_preview,
            "data": resp.data,
            "error": resp.error,
        },
    )


@app.post("/api/itinerary")
def api_itinerary(payload: ItineraryPayload) -> JSONResponse:
    """Solicita ao SWI-Prolog o roteiro auditado de uma opcao viavel do ranking."""
    req = TripRequest(
        orcamento=2000,
        data_inicio=date(2026, 5, 15),
        dias=payload.dias,
        time_favorito=payload.time_favorito,
        modo_time=payload.modo_time,
        peso_futebol=payload.peso_futebol,
        peso_turismo=payload.peso_turismo,
        peso_gastronomia=payload.peso_gastronomia,
    )
    try:
        resp = engine.build_itinerary_for_option(
            cidade_id=payload.cidade_id,
            partida_id=payload.partida_id,
            dia_jogo=payload.dia_jogo,
            request=req,
        )
    except ValueError as exc:
        return JSONResponse(
            status_code=400,
            content={
                "ok": False,
                "prolog_goal": "",
                "command_preview": "",
                "data": None,
                "error": str(exc),
            },
        )

    status_code = 200 if resp.ok else 503 if not resp.swipl_available else 500
    return JSONResponse(
        status_code=status_code,
        content={
            "ok": resp.ok,
            "prolog_goal": resp.prolog_goal,
            "command_preview": resp.command_preview,
            "data": resp.data,
            "error": resp.error,
        },
    )


if FRONTEND_DIR.is_dir():
    app.mount(
        "/",
        StaticFiles(directory=str(FRONTEND_DIR), html=True),
        name="frontend",
    )


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)
