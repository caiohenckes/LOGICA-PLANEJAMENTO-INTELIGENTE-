# MatchTrip (Football Trip Planner)

Planejador inteligente de viagens futebolisticas para o **Campeonato Brasileiro Serie A 2026**, construido com motor logico declarativo em **SWI-Prolog** e camada fina de interface web em **Python (Streamlit)**, seguindo rigorosamente as convencoes da disciplina (`MC336 / Clocksin & Mellish`).

Todas as decisoes de viabilidade, filtro rigido ou preferencial de time favorito, precificacao dinamica de eventos, pontuacao, ranking, diagnostico de descartes, justificativa de escolhas e montagem/auditoria do roteiro diario sao executadas exclusivamente por regras declarativas em Prolog.

## Arquitetura do Projeto

```text
LOGICA-PLANEJAMENTO-INTELIGENTE-/
├── prolog/
│   ├── kb_matchtrip.pl      # Base de conhecimento Serie A 2026 (10 cidades nas 5 regioes, 20 clubes, 18 estadios, 33 partidas, 91 atracoes)
│   └── rules_planner.pl     # Motor logico (viabilidade, modo obrigatorio/preferencial, precificacao dinamica, ranking, diagnosticos, roteiro e JSON)
├── backend/
│   ├── __init__.py
│   └── prolog_engine.py     # Ponte Python <-> SWI-Prolog via subprocess (`swipl -q -s ... -g ... -t halt`)
├── frontend/
│   ├── index.html           # Interface web editorial integrada ao motor SWI-Prolog
│   ├── styles.css           # Estilos da Hero com scroll e blocos interativos
│   ├── main.js              # Animacao canvas por scroll + ponte fina de API
│   └── imagens_carro/       # 20 frames da animacao controlada pelo scroll
├── server.py                # Camada HTTP fina em FastAPI servindo `/api/*` e `frontend/`
├── app.py                   # Interface web Streamlit (4 abas + Cenarios Rapidos pelas 5 regioes do Brasil)
├── requirements.txt         # Dependencias Python (Streamlit, FastAPI e Uvicorn)
└── README.md                # Guia de execucao e testes no terminal `swipl`, FastAPI e Streamlit
```

## Principais Funcionalidades do Motor Prolog

1. **Prioridade do Time Favorito (`obrigatorio` vs. `preferencial`)**:
   - **`obrigatorio` (Filtro Rigido)**: `viavel_time_favorito/3` restringe a busca exclusivamente as partidas em que o `TimeFavorito` joga (mandante ou visitante). Se nao houver partida viavel dentro do orcamento, janela de datas ou duracao, o motor nao substitui silenciosamente por outro clube — retorna `Ranking = []` e `diagnosticar_falha_time_obrigatorio/5` explicando exatamente o bloqueio e sugerindo rodadas disponiveis do clube.
   - **`preferencial` (Bonus de Pontuacao)**: concede bonus elevado ao time favorito (`bonus_time_favorito/5`), mas permite recomendar outras partidas compativeis caso o clube nao jogue na janela.
2. **Base de Conhecimento Brasileirao Serie A 2026 (5 Regioes do Brasil)**:
   - 20 clubes da Serie A 2026 e 10 cidades-sede cobrindo **Norte** (Belem), **Nordeste** (Salvador), **Centro-Oeste** (Brasilia), **Sudeste** (Rio de Janeiro, Sao Paulo, Santos, Belo Horizonte) e **Sul** (Porto Alegre, Curitiba, Chapeco).
   - Partidas modeladas com aridade 10:
     `partida(Id, Cidade, Estadio, Mandante, Visitante, Data, Horario, Rodada, TipoJogo, CustoIngressoBase)`
   - Rodadas cobrindo **1a rodada (`abertura`)**, rodadas intermediarias com **classicos regionais/nacionais (`classico`)** e **jogos regulares (`regular`)**, e **38a rodada (`final`)**.
3. **Peso e Precificacao Dinamica por `TipoJogo`**:
   - Regras `adicional_ingresso_tipo/2`, `adicional_demanda_viagem/2`, `custo_viagem/4` e `pontos_tipo_jogo/2` aplicam maior pontuacao de atratividade e acrescimo no custo total para `final`, `classico` e `abertura`, impactando diretamente `viavel_orcamento/2` (`Custo =< Orcamento`).
4. **Roteiro Consistente (2 a 4 dias) com Auditoria Declarativa**:
   - Preenche todos os dias `1..Dias` sem lacunas (`roteiro_cobre_dias/2`) e sem duplicacao de atracoes via lista acumuladora `Usadas` (`roteiro_sem_duplicacoes/1`).
   - Respeita os tres turnos de partida (`manha`, `tarde`, `noite`) em `classificar_turno_jogo/2` e `montar_grade_dia_jogo/9`, proibindo atividades de esforco `alto` antes do jogo (`esforco_pre_jogo_permitido/1` e `roteiro_respeita_esforco/2`).
   - Prioriza passeios de `estadio` e `futebol` coerentes com a cidade e regiao do estadio da partida.

## Conceitos da Apostila Aplicados ao Motor Prolog

- **Termos, Unificacao e Estruturas Compostas**: atomos em minusculas (`belem`, `remo`, `obrigatorio`, `abertura`, `classico`, `final`), variaveis com inicial maiuscula, variaveis anonimas (`_`) e estruturas compostas (`data/3`, `horario/2`, `preferencias/5`, `avaliacao/6`, `dia_roteiro/3`, `atividade/7`, `motivo/2`).
- **Aritmetica Declarativa**: calculo exclusivo via `is` com variaveis ja instanciadas a direita e comparacoes com `=<`, `>=`, `<`, `>`, `=:=`, `=\=`.
- **Recursao, Listas e Acumuladores**: `somar_lista/2`, `contar_lista/2`, `ordenar_avaliacoes/2`, `lista_sem_duplicatas/1`, `montar_dias/9` (acumulador `Usadas`), `member/2`, `append/3` e `findall/3`.
- **Corte (`!`), Negacao e Estilo**: negacao por corte-falha (`nao/1` e `\+`), cortes controlados apenas em clausulas exclusivas, zero uso do operador `;` (substituido por clausulas separadas), agrupamento de predicados e indentacao por `TAB`.

## Pre-requisitos e Instalacao no Ubuntu

### 1. Instalar SWI-Prolog

```bash
sudo apt update
sudo apt install -y swi-prolog
swipl --version
```

### 2. Configurar Ambiente Python (Streamlit)

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Executando as Interfaces Web (FastAPI + Front-end Editorial ou Streamlit)

Na raiz do repositorio, com o ambiente virtual ativo:

### Opcao 1: Front-end Web Editorial Integrado (FastAPI + Uvicorn)

```bash
uvicorn server:app --reload
```

Acesse `http://127.0.0.1:8000` para abrir o front-end servido por `server.py` (com os endpoints finos `GET /api/status`, `GET /api/catalog`, `POST /api/plan` e `POST /api/itinerary` delegando 100% da inferencia ao SWI-Prolog).

### Opcao 2: Interface Web em Streamlit

```bash
streamlit run app.py
```

As 4 abas da interface + barra lateral de **Cenarios Rapidos por Regiao**:
1. **Planejar Viagem**: atalhos rapidos cobrindo as 5 regioes do Brasil (Norte, Nordeste, Centro-Oeste, Sudeste e Sul) + formulario com orcamento, data, duracao (2 a 4 dias), time favorito, seletor **Obrigatorio vs. Preferencial** e pesos de experiencia.
2. **Destinos Recomendados & Jogos**: destino lider, rodada, tipo de evento, turno do jogo, acrescimo dinamico de preco, folga orcamentaria e tabela comparativa de pontuacao.
3. **Meu Roteiro**: agenda diaria renderizada sem HTML cru, com selecao de qualquer destino viavel do ranking e exibicao das 3 auditorias declarativas do Prolog (`roteiro_respeita_esforco/2`, `roteiro_cobre_dias/2`, `roteiro_sem_duplicacoes/1`).
4. **Por que essa viagem?**: diagnostico de busca rigida, justificativas do lider, motivos de rebaixamento, descartes por cidade e comando exato executado no `swipl`.

## Testando Diretamente no Terminal `swipl`

Inicie o interpretador carregando o motor logico:

```bash
swipl -s prolog/rules_planner.pl
```

Exemplos de consultas no prompt `?-`:

### 1. Norte — Abertura (Rodada 1) em Belem com Remo Obrigatorio

```prolog
?- planejar_viagem(2100, data(2026, 1, 27), 3,
     preferencias(remo, obrigatorio, 5, 4, 4),
     Ranking, Roteiro, Justificativas, Rebaixados, Descartados, Diag).
```

### 2. Bloqueio Rigido — Flamengo Obrigatorio acima do Orcamento (Classico Fla-Flu)

```prolog
?- planejar_viagem(2000, data(2026, 5, 15), 3,
     preferencias(flamengo, obrigatorio, 5, 4, 3),
     Ranking, Roteiro, _, _, Descartados, Diag).
```

Resultado esperado: `Ranking = []` e `Diag` detalhando o jogo `Flamengo x Fluminense` (R$ 2.720 com acrescimo de R$ 300 por classico, excesso de R$ 720) sem substituir o Flamengo por outro time.

### 3. Sudeste — Final (38a Rodada) no Maracana

```prolog
?- destino_viavel(Cidade, 3500, data(2026, 12, 1), 3,
     flamengo, obrigatorio, PartidaId, DiaJogo, Custo).
```

### 4. Jogo Matinal (11h00) + 2 dias — Roteiro e Auditorias Logicas

```prolog
?- montar_roteiro(santos, p14, 2, 2,
     preferencias(santos, obrigatorio, 5, 3, 4), Roteiro),
   roteiro_respeita_esforco(Roteiro, 2),
   roteiro_cobre_dias(Roteiro, 2),
   roteiro_sem_duplicacoes(Roteiro).
```

### 5. Chamada JSON Completa Usada pelo Backend Python

```bash
swipl -q -s prolog/rules_planner.pl \
  -g "executar_planejamento_json(2200, data(2026, 5, 15), 3, bahia, preferencial, 5, 4, 5)" \
  -t halt
```
