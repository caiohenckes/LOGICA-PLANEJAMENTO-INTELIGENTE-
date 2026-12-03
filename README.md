# MatchTrip (Football Trip Planner)

Planejador inteligente de viagens futebolisticas construido com motor logico declarativo em **SWI-Prolog** e interface web em **Python (Streamlit)**, seguindo as diretrizes de programacao em Prolog da apostila do curso (`MC336 / Clocksin & Mellish`).

Todas as decisoes de viabilidade, compatibilidade, pontuacao, ranking, diagnostico de descartes, justificativa de escolhas e montagem de roteiro diario sao tomadas exclusivamente por regras declarativas em Prolog.

## Arquitetura do Projeto

```text
LOGICA-PLANEJAMENTO-INTELIGENTE-/
├── prolog/
│   ├── kb_matchtrip.pl      # Base de conhecimento local (8 cidades, 20 clubes, 11 estadios, 16 partidas, 56 atracoes)
│   └── rules_planner.pl     # Motor logico (viabilidade, pontuacao, ranking, diagnosticos, roteiro e saida JSON)
├── backend/
│   ├── __init__.py
│   └── prolog_engine.py     # Integracao Python <-> SWI-Prolog via subprocess (`swipl -q -s ... -g ... -t halt`)
├── app.py                   # Interface web Streamlit nas 4 abas do MatchTrip
├── requirements.txt         # Dependencias Python (Streamlit)
└── README.md                # Guia de execucao e testes no Ubuntu (swipl + Streamlit)
```

## Conceitos da Apostila Aplicados ao Motor Prolog

- **Sintaxe e Estruturas Compostas**: atomos em minusculas (`recife`, `sport`, `classico_regional`), variaveis em maiusculas (`Cidade`, `Orcamento`, `Score`), variaveis anonimas (`_`) e termos compostos (`data(Ano, Mes, Dia)`, `horario(Hora, Min)`, `preferencias(TimeFav, PF, PT, PG)`, `avaliacao(...)`, `dia_roteiro(...)`, `atividade(...)`, `motivo(...)`).
- **Aritmetica Declarativa**: avaliacao com `is` somente com expressoes instanciadas a direita (`custo_viagem/4`, `data_para_ordinal/2`, `calcular_pontuacao/7`) e comparacoes numericas (`=<`, `>=`, `<`, `>`, `=:=`).
- **Recursao, Listas e Acumuladores**:
  - `somar_lista/2` + `somar_lista_acc/3` e `contar_lista/2` + `contar_lista_acc/3` (acumuladores de cauda).
  - `ordenar_avaliacoes/2` e `inserir_avaliacao/3` (ordenacao recursiva por insercao sobre `[H|T]`).
  - `montar_dias/8` (montagem recursiva de 2 a 4 dias com lista acumuladora `Usadas` + `member/2` para evitar repeticao de atracoes).
  - `append/3` e `findall/3` para composicao de justificativas, notas e candidatos.
- **Negacao e Uso Criterioso do Corte (`!`)**:
  - Negacao por corte-falha (`nao/1`) e `\+` para diagnosticar cidades inviaveis e bloquear atividades de esforco `alto` antes do jogo (`esforco_pre_jogo_permitido/1` e `roteiro_respeita_esforco/2`).
  - Cortes posicionados apenas para confirmar casos mutuamente exclusivos (`bonus_time_favorito/4`, `limitar_valor/4`, selecao de turno/dia), preservando geracao de multiplas solucoes em `destino_viavel/7`.
  - Clausulas separadas no lugar de `;` e indentacao por `TAB` em submetas.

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

## Executando a Interface Web (Streamlit)

Na raiz do repositorio, com o ambiente virtual ativo:

```bash
streamlit run app.py
```

Acesse o endereco exibido no terminal (por padrao `http://localhost:8501`).

As 4 abas da interface:
1. **Planejar Viagem**: define orcamento, data de inicio, duracao (2 a 4 dias), time favorito opcional, pesos de futebol/estadio, turismo e gastronomia, alem de cenarios rapidos de teste.
2. **Destinos Recomendados & Jogos**: exibe o destino lider, partida compativel, custo estimado, folga orcamentaria e tabela comparativa de pontuacao.
3. **Meu Roteiro**: apresenta a agenda diaria gerada recursivamente pelo Prolog (permitindo consultar o roteiro de qualquer destino viavel do ranking) e a auditoria da regra de esforco pre-jogo.
4. **Por que essa viagem?**: mostra as justificativas do lider, os motivos de rebaixamento dos demais destinos viaveis, o diagnostico de descarte das cidades eliminadas pelas restricoes rigidas e o comando exato executado no `swipl`.

## Testando Cenarios de Restricao Diretamente no Terminal `swipl`

Inicie o interpretador carregando o motor logico (que carrega automaticamente `kb_matchtrip.pl`):

```bash
swipl -s prolog/rules_planner.pl
```

No prompt `?-`, teste os cenarios abaixo (pressione `;` para listar multiplas solucoes onde aplicavel):

### Cenario 1: Conflito completo (15/05/2026, 3 dias, orcamento R$ 2.000)

- **Curitiba** (mais barata) e descartada por nao ter jogo na janela de 15/05 a 17/05 (seu jogo e em 23/05).
- **Rio de Janeiro** (Fla-Flu no Maracana em 16/05, R$ 2.550) e **Sao Paulo** (R$ 2.260) sao descartados por excederem R$ 2.000.
- **Recife**, **Belo Horizonte**, **Salvador**, **Fortaleza** e **Porto Alegre** permanecem viaveis.

```prolog
?- destino_viavel(Cidade, 2000, data(2026, 5, 15), 3, Partida, DiaJogo, Custo).
```

Para ver o diagnostico completo dos descartes:

```prolog
?- diagnosticar_descartados(2000, data(2026, 5, 15), 3, Descartados).
```

### Cenario 2: Orcamento ampliado + time favorito (`flamengo`, R$ 3.000)

Com R$ 3.000, o Rio de Janeiro torna-se viavel e sobe para o 1o lugar gracas ao bonus de time favorito (+35 pts) e ao classico nacional no Maracana:

```prolog
?- ranquear_destinos(3000, data(2026, 5, 15), 3, preferencias(flamengo, 5, 4, 3), Ranking).
```

### Cenario 3: Conflito de duracao (viagem curta de 2 dias)

Cidades que exigem `duracao_minima = 3` (`rio_de_janeiro`, `salvador`, `porto_alegre`, `fortaleza`) sao descartadas por `duracao_insuficiente`:

```prolog
?- diagnosticar_descartados(2000, data(2026, 5, 15), 2, Descartados).
```

### Cenario 4: Rodada economica em Curitiba (22/05/2026, 3 dias, R$ 1.600)

Na rodada de 23/05, Curitiba possui classico regional na Ligga Arena (`p08`) com custo total de R$ 1.380, vencendo dentro de um orcamento apertado:

```prolog
?- planejar_viagem(1600, data(2026, 5, 22), 3, preferencias(nenhum, 4, 4, 4), Ranking, Roteiro, Justificativas, Rebaixados, Descartados).
```

### Cenario 5: Montagem recursiva de roteiro e auditoria da regra de esforco pre-jogo

```prolog
?- montar_roteiro(recife, p01, 2, 3, preferencias(sport, 5, 3, 4), Roteiro),
   roteiro_respeita_esforco(Roteiro, 2).
```

### Cenario 6: Executar exatamente a chamada JSON usada pelo backend Python

```bash
swipl -q -s prolog/rules_planner.pl \
  -g "executar_planejamento_json(2000, data(2026, 5, 15), 3, nenhum, 5, 4, 4)" \
  -t halt
```

## Testando os Mesmos Cenarios no Streamlit

Na aba **Planejar Viagem**, utilize o seletor **Cenario rapido de teste** e clique em **Aplicar cenario** seguido de **Planejar viagem com motor SWI-Prolog**:

1. **Conflito completo (15/05, 3 dias, R$ 2.000)**: confirma descarte de Curitiba (sem jogo na janela), Rio e Sao Paulo (acima do orcamento) e ranking equilibrado dos destinos viaveis.
2. **Classico no Maracana (15/05, 3 dias, R$ 3.000, Flamengo)**: demonstra o impacto do aumento de orcamento + time favorito promovendo Rio de Janeiro ao topo.
3. **Viagem curta - conflito de duracao (15/05, 2 dias, R$ 2.000)**: evidencia o bloqueio por duracao minima recomendada e o foco em Recife (`sport`).
4. **Rodada economica em Curitiba (22/05, 3 dias, R$ 1.600)**: demonstra a liberacao de Curitiba na rodada seguinte como opcao mais economica.
