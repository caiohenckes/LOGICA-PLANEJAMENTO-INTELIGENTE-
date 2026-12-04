# MatchTrip (Football Trip Planner)

Planejador inteligente de viagens futebolísticas para o **Campeonato Brasileiro Série A 2026**, desenvolvido como projeto de **Programação Lógica (UFPB)** com motor declarativo em **SWI-Prolog** e camada fina de interface web em **Python (FastAPI + Front-end Editorial)** e **Streamlit**.

**Premissa arquitetural:** 100% da lógica de negócio — classificação de clássicos/abertura/final, restrições rígidas de orçamento/duração/data, filtro obrigatório vs. preferencial de time favorito (mandante ou visitante), precificação dinâmica de eventos, pontuação, ranking, diagnóstico de bloqueios/descartes, filtro de torcida/rivalidade, montagem recursiva de roteiro e auditorias — reside exclusivamente em **SWI-Prolog** (`prolog/rules_planner.pl`). O Python (`backend/prolog_engine.py`, `server.py`, `app.py`) e o JavaScript (`frontend/main.js`) atuam apenas como ponte de entrada/saída e renderização do JSON emitido pelo Prolog.

---

## Arquitetura do Projeto

```text
LOGICA-PLANEJAMENTO-INTELIGENTE-/
├── prolog/
│   ├── kb_matchtrip.pl      # Base de conhecimento (380 partidas, 14 cidades nas 5 regiões, 20 clubes, 25 estádios, 16 clássicos, 155 atrações CSV + vínculos de torcida)
│   └── rules_planner.pl     # Motor lógico SWI-Prolog (viabilidade, precificação dinâmica, score/ranking, filtro de torcida/rivalidade, roteiro, 4 auditorias e JSON)
├── MAIS DADOS/
│   ├── brasileirao_2026_380_jogos.csv          # Dataset fonte dos 380 jogos da Série A 2026
│   └── atracoes_turisticas_brasileirao_2026.csv # Dataset fonte das 155 atrações turísticas/culturais/gastronômicas
├── backend/
│   ├── __init__.py
│   └── prolog_engine.py     # Ponte Python <-> SWI-Prolog via subprocess (`swipl -q -s ... -g ... -t halt`) com caminhos relativos
├── frontend/
│   ├── index.html           # Interface web editorial (HTML/Tailwind CDN) servida por server.py
│   ├── styles.css           # Estilos da Hero Section com animação por scroll e seções interativas
│   ├── main.js              # Animação <canvas> por scroll + chamadas fetch para /api/*
│   └── imagens_carro/       # 20 frames da animação da Hero Section
├── server.py                # Camada HTTP fina em FastAPI (porta 8000: serve /api/* e frontend/ na raiz /)
├── app.py                   # Interface web alternativa em Streamlit (porta 8501)
├── requirements.txt         # Dependências Python do projeto
├── .gitignore
└── README.md
```

---

## Como o Motor SWI-Prolog Funciona

1. **Classificação Declarativa de Jogos e Precificação Dinâmica (380 partidas)**:
   - `classificar_tipo_jogo/4` e `tipo_jogo_partida/2` classificam declarativamente cada partida em `abertura` (Rodada 1 — 10 jogos), `final` (Rodada 38 — 10 jogos), `classico` (16 clássicos oficiais turno e returno — 32 jogos via `classico_par/2` e `eh_classico/2`) ou `regular` (328 jogos).
   - `adicional_ingresso_tipo/2`, `adicional_demanda_viagem/2`, `custo_viagem/4` e `pontos_tipo_jogo/2` aplicam maior pontuação e acréscimo dinâmico de custo para `final`, `classico` e `abertura`, impactando diretamente `viavel_orcamento/2` (`Custo =< Orcamento`).
2. **Time Favorito (`obrigatorio` vs. `preferencial`) em Casa ou Fora**:
   - `time_participa_partida/3` e `viavel_time_favorito/3` consideram o clube favorito tanto como `mandante` quanto como `visitante` em qualquer uma das 38 rodadas.
   - Em modo `obrigatorio`, se não houver jogo viável dentro da janela de datas, orçamento e duração, o motor retorna `Ranking = []` e explica o bloqueio em `diagnosticar_falha_time_obrigatorio/5` sem substituir por outro clube.
3. **Filtro Rigoroso de Torcida e Rivalidade (155 atrações CSV + experiências de clube)**:
   - `clube_rival/2`, `atracao_torcida/3`, `clube_torcida_referencia/3` e `atracao_compativel_torcida/2` garantem que um torcedor de `TimeA` nunca receba esquentas, concentrações ou tours de clube ligados a outro clube/rival (incluindo o adversário do confronto). Quando `TimeFavorito = nenhum`, o roteiro assume o mandante como referência e bloqueia a torcida adversária.
4. **Roteiro Recursivo (2 a 4 dias) com 4 Auditorias Declarativas**:
   - `roteiro_respeita_esforco/2`: nenhuma atividade de esforço `alto` antes do jogo principal.
   - `roteiro_cobre_dias/2`: todos os dias `1..Dias` preenchidos sem lacunas.
   - `roteiro_sem_duplicacoes/1`: zero atrações duplicadas (lista acumuladora `Usadas`).
   - `roteiro_respeita_torcida/3`: zero atrações de torcida rival ou adversária no roteiro.

---

## Instalação e Execução Local (Passo a Passo)

### 1. Pré-requisitos

- **Python 3.10+** — verifique com `python3 --version` (ou `python --version` no Windows).
- **SWI-Prolog (`swipl`) disponível no `PATH`**:
  - **Linux (Ubuntu / Debian):**
    ```bash
    sudo apt update && sudo apt install -y swi-prolog
    ```
  - **Windows:**
    Instale pelo `winget` ou pelo instalador oficial em [swi-prolog.org](https://www.swi-prolog.org/Download.html) marcando a opção **"Add swipl to the system PATH"**:
    ```powershell
    winget install SWI-Prolog.SWI-Prolog
    ```
  - **macOS (Homebrew):**
    ```bash
    brew install swi-prolog
    ```
  - Confirme a instalação em qualquer sistema:
    ```bash
    swipl --version
    ```
- **Node.js / npm:** **não é necessário**. O diretório `frontend/` utiliza HTML, CSS e JavaScript estáticos servidos diretamente pelo servidor FastAPI (`server.py`) na mesma origem (`http://127.0.0.1:8000`), sem etapa de build e sem problemas de CORS.

### 2. Clonagem do Repositório e Ambiente Virtual

```bash
git clone https://github.com/caiohenckes/LOGICA-PLANEJAMENTO-INTELIGENTE-.git
cd LOGICA-PLANEJAMENTO-INTELIGENTE-
```

Crie e ative o ambiente virtual `.venv`:

- **Linux / macOS:**
  ```bash
  python3 -m venv .venv
  source .venv/bin/activate
  ```
- **Windows (PowerShell):**
  ```powershell
  python -m venv .venv
  .\.venv\Scripts\Activate.ps1
  ```
- **Windows (Prompt de Comando / CMD):**
  ```bat
  python -m venv .venv
  .venv\Scripts\activate.bat
  ```

Com o `.venv` ativo, instale as dependências Python:

```bash
pip install -r requirements.txt
```

### 3. Como Rodar a Aplicação

Execute os comandos abaixo a partir da **raiz do repositório**, com o ambiente virtual `.venv` ativado.

#### Opção A — Front-end Web Editorial + API FastAPI (Recomendado)

```bash
uvicorn server:app --reload
```

Abra no navegador: **`http://127.0.0.1:8000`**

- O próprio `server.py` serve os arquivos estáticos de `frontend/` em `/` e expõe os endpoints finos:
  - `GET /api/status` — versão do `swipl` ativo
  - `GET /api/catalog` — 14 cidades, 20 clubes e 380 partidas vindos de `exportar_catalogo_json`
  - `POST /api/plan` — planejamento completo via `executar_planejamento_json/8`
  - `POST /api/itinerary` — roteiro auditado de outra cidade viável via `executar_roteiro_json/9`
- A documentação interativa da API também fica disponível em `http://127.0.0.1:8000/docs`.

#### Opção B — Interface Alternativa em Streamlit

```bash
streamlit run app.py
```

Abra no navegador o endereço exibido no terminal (por padrão **`http://localhost:8501`**).

#### Opção C — Testando o Motor SWI-Prolog Diretamente no Terminal

Carregue o motor lógico (que importa automaticamente `prolog/kb_matchtrip.pl` por caminho relativo):

```bash
swipl -s prolog/rules_planner.pl
```

No prompt `?-`, execute consultas declarativas diretamente:

```prolog
% 1. Conferir contagens declarativas dos 380 jogos (10 abertura, 10 final, 32 classicos, 328 regulares)
?- findall(P, tipo_jogo_partida(P, abertura), A), length(A, NA),
   findall(P, tipo_jogo_partida(P, final), F), length(F, NF),
   findall(P, tipo_jogo_partida(P, classico), C), length(C, NC),
   findall(P, tipo_jogo_partida(P, regular), R), length(R, NR).

% 2. Rodada 1 (Abertura) com Remo obrigatorio atuando fora de casa (Vitoria x Remo)
?- planejar_viagem(2200, data(2026, 1, 27), 3,
     preferencias(remo, obrigatorio, 5, 4, 4),
     Ranking, Roteiro, Justificativas, Rebaixados, Descartados, Diag).

% 3. Classico fora de casa (Fluminense x Flamengo, 12/04/2026) + todas as 4 auditorias
?- planejar_viagem(3800, data(2026, 4, 11), 3,
     preferencias(flamengo, obrigatorio, 5, 4, 3),
     Ranking, Roteiro, _, _, _, _),
   roteiro_respeita_esforco(Roteiro, 2),
   roteiro_cobre_dias(Roteiro, 3),
   roteiro_sem_duplicacoes(Roteiro),
   roteiro_respeita_torcida(Roteiro, flamengo, p101).

% 4. Bloqueio rigido: Flamengo obrigatorio acima do orcamento (retorna Ranking = [] com diagnostico)
?- planejar_viagem(1800, data(2026, 4, 11), 3,
     preferencias(flamengo, obrigatorio, 5, 4, 3),
     Ranking, _, _, _, _, Diag).

% 5. Final (Rodada 38) fora de casa: Corinthians em Belem (Remo x Corinthians, bloqueando torcida do Remo)
?- planejar_viagem(3500, data(2026, 12, 1), 3,
     preferencias(corinthians, obrigatorio, 5, 4, 4),
     Ranking, Roteiro, _, _, _, _),
   roteiro_respeita_torcida(Roteiro, corinthians, p380).
```

Para testar a saída JSON exatamente como o backend Python invoca o SWI-Prolog:

```bash
swipl -q -s prolog/rules_planner.pl \
  -g "executar_planejamento_json(3800, data(2026, 4, 11), 3, flamengo, obrigatorio, 5, 4, 3)" \
  -t halt
```

---

## Solução Rápida de Problemas Comuns

### 1. Porta `8000` ocupada (`[Errno 98] Address already in use`)

- **Alternativa imediata:** inicie o servidor em outra porta (ex.: `8001`):
  ```bash
  uvicorn server:app --reload --port 8001
  ```
  E acesse `http://127.0.0.1:8001` (como o front-end usa caminhos relativos `/api/*`, tudo continua funcionando automaticamente).
- **Ou libere a porta `8000`:**
  - Linux / macOS: `lsof -i :8000` e `kill -9 <PID>` (ou `fuser -k 8000/tcp` no Linux).
  - Windows (PowerShell): `netstat -ano | findstr :8000` e `taskkill /PID <PID> /F`.

### 2. Erro `swipl` não encontrado no `PATH`

- Confirme se o executável está visível no terminal com `which swipl` (Linux/macOS) ou `where swipl` (Windows).
- No **Windows**, se o SWI-Prolog estiver instalado em `C:\Program Files\swipl\bin`, adicione esse diretório às Variáveis de Ambiente (`Path`) e reinicie o terminal.
- Como alternativa imediata sem alterar o `PATH`, defina a variável de ambiente `SWIPL_PATH` antes de rodar o servidor:
  - Linux / macOS: `SWIPL_PATH=/usr/bin/swipl uvicorn server:app --reload`
  - Windows (PowerShell): `$env:SWIPL_PATH="C:\Program Files\swipl\bin\swipl.exe"; uvicorn server:app --reload`

### 3. Erro ao criar ou ativar o ambiente virtual `.venv`

- **Ubuntu/Debian (`ensurepip is not available`):** instale o pacote `venv` do Python:
  ```bash
  sudo apt update && sudo apt install -y python3-venv
  rm -rf .venv && python3 -m venv .venv
  ```
- **Windows PowerShell (`execução de scripts desabilitada`):** libere a execução para o usuário atual e ative novamente:
  ```powershell
  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
  .\.venv\Scripts\Activate.ps1
  ```
