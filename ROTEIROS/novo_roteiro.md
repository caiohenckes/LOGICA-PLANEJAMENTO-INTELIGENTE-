# MatchTrip: Planejamento Inteligente de Viagens Futebolísticas com Prolog

**Caio Vinicius Henckes Melo, Gabriel Marques Rodrigues da Silva, João Paulo de Oliveira Xavier**  
Centro de Informática – Universidade Federal da Paraíba (UFPB)  
João Pessoa – PB – Brasil  
`2007gabrielmarques@gmail.com`, `henckescaio@gmail.com`, `joaopauloxavier333@gmail.com`

---

**Resumo.** Este artigo apresenta a versão consolidada do *MatchTrip*, um planejador inteligente de viagens para acompanhar partidas do Campeonato Brasileiro Série A 2026 em que o SWI-Prolog atua como único motor lógico de inferência. Apoiada nos fundamentos do paradigma lógico descritos por Meidanis (2011), a base de conhecimento integra os 380 jogos da temporada (normalizados em 14 cidades-sede, 20 clubes e 25 estádios, incluindo a normalização da Arena Barueri em Barueri) e 155 atrações turísticas, culturais e gastronômicas (abrangendo 10 destinos em municípios vizinhos/satélites), complementadas por 44 experiências de estádio e torcida. As regras declarativas classificam automaticamente jogos de abertura, final e os 16 clássicos estaduais (32 partidas), avaliam viabilidade (orçamento, janela de datas, duração mínima e filtro obrigatório ou preferencial do time favorito como mandante ou visitante), aplicam precificação dinâmica, ranqueiam destinos, bloqueiam atividades de torcidas rivais ou adversárias e constroem roteiros de 2 a 4 dias validados por quatro auditorias lógicas. Nos testes exaustivos sobre todas as 380 partidas, os 1.140 roteiros gerados passaram integralmente nas auditorias e o motor explicou cada escolha e bloqueio sem substituir silenciosamente o clube selecionado.

**Abstract.** This paper presents the consolidated version of *MatchTrip*, an intelligent trip planner for attending 2026 Brazilian Série A football matches in which SWI-Prolog serves as the sole logical inference engine. Grounded in the logic programming principles presented by Meidanis (2011), the knowledge base integrates all 380 league fixtures (normalized across 14 host cities, 20 clubs, and 25 stadiums, including the normalization of Arena Barueri to Barueri) and 155 tourist, cultural, and gastronomic attractions (including 10 attractions in neighboring satellite municipalities), complemented by 44 stadium and fan experiences. Declarative rules automatically classify opening, final, and 16 state derby fixtures (32 matches), verify feasibility (budget, date window, minimum stay, and mandatory or preferential favorite-team filtering both home and away), compute dynamic event pricing, rank destinations, filter out rival or opposing fan activities, and synthesize 2-to-4-day itineraries verified by four logical audits. In exhaustive testing across all 380 fixtures, all 1,140 generated itineraries passed every audit and the engine justified every recommendation and rejection without silently replacing the chosen club.

---

## 1. Introdução

Planejar uma viagem para assistir a uma partida do Campeonato Brasileiro Série A exige conciliar simultaneamente múltiplas restrições interdependentes: teto orçamentário, janela de datas, duração mínima recomendada em cada cidade-sede, disponibilidade do time favorito (atuando como mandante ou visitante) e perfil de experiências desejadas. Além disso, o custo total varia conforme a relevância esportiva do confronto — rodadas de abertura, clássicos estaduais e a rodada final encarecem ingressos e logística —, enquanto a montagem do roteiro diário precisa respeitar o turno do jogo, a proximidade ao estádio, o esforço físico pré-jogo e a compatibilidade de torcida, evitando indicar concentrações de clubes rivais ou adversários.

Problemas combinatórios guiados por restrições e explicabilidade ajustam-se naturalmente ao paradigma da programação em lógica. Conforme Meidanis (2011), programar em Prolog consiste em descrever objetos e relações do domínio por meio de fatos e regras, delegando a busca de soluções ao mecanismo de unificação e retrocesso (*backtracking*) do interpretador. Neste trabalho apresentamos a arquitetura consolidada do **MatchTrip**, planejador de viagens futebolísticas para o Campeonato Brasileiro Série A de 2026. A partir de orçamento, data de início, duração (2 a 4 dias), time favorito, modo de prioridade (`obrigatorio` ou `preferencial`) e pesos de interesse (futebol/estádio, turismo e gastronomia), o sistema devolve o ranking de destinos viáveis, o roteiro diário auditado e a explicação declarativa de cada escolha, rebaixamento ou descarte.

A decisão arquitetural central foi concentrar 100% da inferência no SWI-Prolog (`prolog/rules_planner.pl` sobre `prolog/kb_matchtrip.pl`). Tanto a camada HTTP em FastAPI (`server.py`) com o front-end editorial (`frontend/`) quanto a interface alternativa em Streamlit (`app.py`) atuam exclusivamente como pontes finas de entrada e saída, sem recalcular custos, notas, filtros ou roteiros em Python ou JavaScript. O restante do texto detalha o desenvolvimento (Seção 2), a metodologia (Seção 3), os resultados e discussões (Seção 4) e a conclusão (Seção 5).

---

## 2. Desenvolvimento

### 2.1. Arquitetura

O sistema organiza-se em cinco camadas com separação estrita entre interface e raciocínio lógico (Figura 1):

```mermaid
flowchart LR
    U["Usuario (Navegador)"] --> FE["Front-end Editorial<br/>(frontend/: HTML/CSS/JS)"]
    U --> ST["Interface Alternativa<br/>(app.py: Streamlit)"]
    FE --> API["Ponte HTTP Fina<br/>(server.py: FastAPI)"]
    API --> ENG["Ponte Python<br/>(backend/prolog_engine.py)"]
    ST --> ENG
    ENG -->|"swipl -q -s prolog/rules_planner.pl -g ... -t halt"| PL["Motor Logico SWI-Prolog<br/>(prolog/rules_planner.pl)"]
    PL --> KB["Base de Conhecimento<br/>(prolog/kb_matchtrip.pl)"]
    CSV["Planilhas Fonte<br/>(MAIS DADOS/*.csv)"] -.->|"conversao para fatos"| KB
    PL -->|"JSON puro (write/1, put_code/1)"| ENG
```

*Figura 1. Arquitetura atual do MatchTrip, destacando o SWI-Prolog como único motor de decisão.*

A interface editorial em `frontend/` (`index.html`, `styles.css`, `main.js` e `imagens_carro/`) é servida diretamente por `server.py` na porta `8000` (eliminando problemas de CORS e dispensando Node.js), expondo apenas quatro endpoints finos: `GET /api/status`, `GET /api/catalog`, `POST /api/plan` e `POST /api/itinerary`. Paralelamente, `app.py` oferece a interface em Streamlit sobre a mesma classe `MatchTripPrologEngine` (`backend/prolog_engine.py`). Seguindo o modelo de entrada/saída de Meidanis (2011, Cap. 6), o próprio Prolog carrega sua base por `ensure_loaded(kb_matchtrip)` e serializa a resposta completa em JSON usando apenas predicados nativos (`write/1`, `atom_codes/2` e `put_code/1`), sem bibliotecas externas.

### 2.2. Base de conhecimento

A base `prolog/kb_matchtrip.pl` foi consolidada integralmente a partir das planilhas versionadas em `MAIS DADOS/`:

- **380 partidas (`brasileirao_2026_380_jogos.csv`)**: convertidas em fatos `partida/10` (`p001` a `p380`) cobrindo as 38 rodadas, **14 cidades-sede** nas cinco regiões do Brasil (Belém, Salvador, Brasília, Rio de Janeiro, São Paulo, Santos, Belo Horizonte, Barueri, Bragança Paulista, Campinas, Mirassol, Porto Alegre, Curitiba e Chapecó), **20 clubes** (`clube/4`) e **25 estádios** (`estadio/6`). Durante a normalização dos dados, todas as 5 partidas na **Arena Barueri** (incluindo `p154`, *Palmeiras x Cruzeiro*, originalmente rotulada como São Paulo no CSV) foram padronizadas para a cidade-sede `barueri`, mantendo coerência geográfica com as atrações locais.
- **16 clássicos oficiais (`classico_par/2`)**: fatos declarativos que modelam os 6 clássicos do RJ (*Flamengo x Vasco*, *Fluminense x Flamengo*, *Botafogo x Fluminense*, *Botafogo x Flamengo*, *Botafogo x Vasco*, *Fluminense x Vasco*), 6 de SP (*Palmeiras x Corinthians*, *Palmeiras x São Paulo*, *Corinthians x São Paulo*, *Corinthians x Santos*, *Santos x São Paulo*, *Palmeiras x Santos*) e 4 de MG/RS/PR/BA (*Atlético-MG x Cruzeiro*, *Grêmio x Internacional*, *Athletico-PR x Coritiba*, *Bahia x Vitória*), totalizando exatamente **32 jogos** em turno e returno.
- **155 atrações do CSV (`atracoes_turisticas_brasileirao_2026.csv`)**: armazenadas integralmente em `atracao_csv/13` com cidade-sede, UF, município da atração, indicador `fora_municipio_sede` (`nao` em 145 registros e `sim` em 10 atrações de cidades vizinhas/satélites, como Brumadinho/Inhotim para Belo Horizonte, Santana de Parnaíba e Osasco para Barueri, Atibaia para Bragança Paulista e São José do Rio Preto para Mirassol), categoria, subcategoria, estádio mais próximo, `distancia_min_km`, `tempo_estimado_min`, `preco_entrada_brl` e `bairro_regiao`.
- **199 atrações normalizadas (`atracao/7`) e 37 vínculos de torcida (`atracao_torcida/3`)**: reúnem as 155 atrações do CSV e 44 experiências futebolísticas (tours de estádios neutros/de clube e esquentas de torcida para os 20 clubes). Atrações ausentes de `atracao_torcida/3` são tratadas declarativamente como neutras.

Conforme Meidanis (2011, Caps. 1–2 e 8), todos os identificadores são átomos em minúsculas, variáveis começam com maiúsculas, argumentos não reutilizados usam a variável anônima `_`, entidades compostas são representadas por estruturas (`data(Ano, Mes, Dia)`, `horario(Hora, Min)`, `preferencias/5`, `ctx_torcida/3`, `avaliacao/6`, `dia_roteiro/3`, `atividade/7`, `motivo/2`) e os fatos são agrupados antes das regras.

### 2.3. Classificação de jogos, viabilidade e preço dinâmico

Em vez de confiar apenas em rótulos estáticos, o motor classifica cada uma das 380 partidas declarativamente por meio de regras com **cortes verdes** (Meidanis, 2011, Seções 5.3.1 e 5.4), combinando desigualdade aritmética (`=\=`) e negação por corte-falha (`nao/1`) para preservar a correção lógica tanto na geração quanto na verificação:

```prolog
clube_rival(TimeA, TimeB) :- classico_par(TimeA, TimeB).
clube_rival(TimeA, TimeB) :- classico_par(TimeB, TimeA).

eh_classico(TimeA, TimeB) :- clube_rival(TimeA, TimeB).

classificar_tipo_jogo(1, _, _, abertura) :- !.
classificar_tipo_jogo(38, _, _, final) :- !.
classificar_tipo_jogo(Rodada, Mandante, Visitante, classico) :-
	Rodada =\= 1,
	Rodada =\= 38,
	eh_classico(Mandante, Visitante),
	!.
classificar_tipo_jogo(Rodada, Mandante, Visitante, regular) :-
	Rodada =\= 1,
	Rodada =\= 38,
	nao(eh_classico(Mandante, Visitante)).
```

Essa definição assegura a partição exata da base em 10 jogos de `abertura`, 10 de `final`, 32 de `classico` e 328 de `regular`. A viabilidade de um destino é expressa como uma **conjunção de submetas** (Meidanis, 2011, Seção 1.6), propositalmente **sem corte** para permitir que o *backtracking* enumere todas as combinações viáveis de cidade e partida (Seção 5.1):

```prolog
destino_viavel(Cidade, Orcamento, DataInicio, Dias, TimeFav, ModoTime,
	PartidaId, DiaJogo, Custo) :-
	viavel_duracao(Cidade, Dias),
	viavel_data(Cidade, DataInicio, Dias, PartidaId, DiaJogo),
	viavel_time_favorito(PartidaId, TimeFav, ModoTime),
	custo_viagem(Cidade, Dias, PartidaId, Custo),
	viavel_orcamento(Custo, Orcamento).
```

O filtro `viavel_time_favorito/3` utiliza `time_participa_partida/3` (duas cláusulas separadas, sem `;`) para aceitar o `TimeFavorito` tanto como `mandante` quanto como `visitante`. No modo `obrigatorio`, a partida só é aceita se o clube jogar; no modo `preferencial`, outras partidas viáveis permanecem elegíveis. O cálculo do custo emprega aritmética segura com `is` sobre variáveis já instanciadas à direita (Meidanis, 2011, Cap. 3) e comparadores `=<` e `>=`:

```prolog
custo_viagem(Cidade, Dias, PartidaId, CustoTotal) :-
	cidade(Cidade, _, _, _, Desloc, Diaria, _, _),
	partida(PartidaId, Cidade, _, _, _, _, _, _, _, Base),
	tipo_jogo_partida(PartidaId, TipoJogo),
	adicional_ingresso_tipo(TipoJogo, AdicIng),
	adicional_demanda_viagem(TipoJogo, AdicDem),
	IngressoFinal is Base + AdicIng,
	CustoTotal is Desloc + (Dias * Diaria) + IngressoFinal + AdicDem.
```

Os adicionais de ingresso e de demanda logística (em R\$) são, respectivamente, `180` e `240` para `final` (+R\$ 420), `140` e `160` para `classico` (+R\$ 300), `110` e `130` para `abertura` (+R\$ 240) e `0` para `regular`.

### 2.4. Pontuação e ranking

Cada destino viável recebe uma pontuação composta por seis parcelas somadas recursivamente via **acumulador de cauda** (`somar_lista/2` e `somar_lista_acc/3`, Meidanis, 2011, Seção 4.5): (i) bônus do time favorito (`50` ou `42` pontos no modo `obrigatorio`, e `40` ou `32` no modo `preferencial`, conforme mandante ou visitante); (ii) atratividade do tipo de jogo (`34` final, `28` clássico, `24` abertura, `10` regular); (iii–v) médias inteiras (`media_inteira/2`) das notas de futebol/estádio, turismo e gastronomia ponderadas pelos pesos do usuário (`1` a `5`); e (vi) bônus de economia proporcional à folga orçamentária, limitado entre `0` e `12` por `limitar_valor/4`.

O predicado `ranquear_destinos/5` utiliza `findall/3` (Meidanis, 2011, Cap. 7) para coletar as opções válidas por cidade e aplica ordenação recursiva por inserção sobre listas `[H|T]` (`ordenar_avaliacoes/2` e `inserir_avaliacao/3`, Cap. 4), com desempate determinístico pelo menor custo (`S1 =:= S2, C1 =< C2`).

### 2.5. Roteiro, filtro de torcida/rivalidade e auditorias

O predicado `montar_roteiro/6` constrói a agenda diária de 2 a 4 dias por recursão sobre os dias (`montar_dias/11`, com condição de parada `DiaAtual > Dias`), carregando um acumulador `Usadas` de identificadores já alocados para impedir repetições via `nao(member(Id, Usadas))`. A grade do dia da partida adapta-se ao turno classificado por `classificar_turno_jogo/2` (`manha`, `tarde` ou `noite`), priorizando atrações próximas ao estádio (`atracao_proxima_estadio/3`, que consulta `atracao_csv/13` exigindo `ForaSede = nao` e `DistKm =< 6.0`) e proibindo esforço `alto` antes do jogo (`esforco_pre_jogo_permitido/1` com `\+ Esforco = alto`). Atrações em cidades vizinhas (`fora_municipio_sede = sim`) são classificadas como esforço `alto`, ficando restritas a dias regulares ou posteriores à partida.

Para garantir coerência de torcida, o motor define o contexto `ctx_torcida(TimeRef, Mandante, Visitante)`: quando `TimeFav \= nenhum`, `TimeRef = TimeFav`; quando `TimeFav = nenhum`, `TimeRef = Mandante`. Toda seleção de atração exige `atracao_compativel_torcida/2`:

```prolog
atracao_compativel_torcida(Id,
	ctx_torcida(TimeRef, Mandante, Visitante)) :-
	atracao_torcida(Id, ClubeAtr, _),
	!,
	ClubeAtr == TimeRef,
	nao(clube_rival(TimeRef, ClubeAtr)),
	nao(clube_adversario_oposto(ClubeAtr, TimeRef, Mandante, Visitante)).
atracao_compativel_torcida(Id, _) :-
	nao(atracao_torcida(Id, _, _)).
```

Assim, um torcedor do `TimeA` jamais recebe esquentas, concentrações ou tours ligados a um clube rival ou adversário (`TimeB`), podendo visitar apenas atividades da própria torcida e atrações neutras. Ao final da geração, **quatro auditorias declarativas** verificam o roteiro:

1. `roteiro_respeita_esforco/2`: nenhuma atividade de esforço `alto` antes do jogo no `DiaJogo`;
2. `roteiro_cobre_dias/2`: todos os dias `1..Dias` presentes sem lacunas e com atividades;
3. `roteiro_sem_duplicacoes/1`: ausência de IDs repetidos via `lista_sem_duplicatas/1`;
4. `roteiro_respeita_torcida/3`: todas as atividades do roteiro satisfazem `atracao_compativel_torcida/2`.

### 2.6. Diagnóstico e justificativas

Quando `Ranking = []`, o predicado `diagnosticar_busca/6` evita respostas opacas: no modo `obrigatorio`, `diagnosticar_falha_time_obrigatorio/5` verifica se o clube joga na janela informada e detalha o bloqueio exato (duração insuficiente ou excesso de custo incluindo o acréscimo dinâmico do evento), ou lista até cinco próximas rodadas do clube via `pegar_primeiros_n/3` sem substituí-lo por outro time. Adicionalmente, `diagnosticar_descartados/6` explica cada cidade eliminada (`time_obrigatorio_ausente`, `duracao_insuficiente`, `sem_partida_na_data`, `orcamento_excedido`), enquanto `justificar_escolha/5` e `justificar_rebaixados/2` detalham por que o destino líder venceu e por que os demais viáveis ficaram abaixo.

---

## 3. Metodologia

O desenvolvimento seguiu uma abordagem incremental e aderente às boas práticas de estilo e depuração de Meidanis (2011, Cap. 8): fatos modelados antes das regras, cláusulas do mesmo predicado agrupadas contiguamente, submetas indentadas por `TAB`, ausência total do operador de disjunção `;` (substituído por cláusulas separadas), negação por corte-falha (`nao/1` definido por `Objetivo, !, fail` e `\+`), cortes restritos a escolhas mutuamente exclusivas e verificação de variáveis *singleton* na carga do SWI-Prolog 9.0.4. Durante a depuração das regras de classificação e filtragem de torcida, foram utilizadas inspeções interativas no interpretador (`trace/0` e `spy/1` sobre `classificar_tipo_jogo/4` e `atracao_compativel_torcida/2`), o que permitiu detectar e eliminar um corte vermelho em `classificar_tipo_jogo/4` antes da versão final.

Na integração web, `backend/prolog_engine.py` sanitiza átomos (`^[a-z][a-z0-9_]*$`), valida modos de time (`obrigatorio`, `preferencial`), faixas numéricas (orçamento de R\$ 300 a R\$ 50.000, duração de 2 a 4 dias e pesos de 1 a 5) e invoca o interpretador por linha de comando:

```bash
swipl -q -s prolog/rules_planner.pl \
  -g "executar_planejamento_json(3800, data(2026, 4, 11), 3, flamengo, obrigatorio, 5, 4, 3)" \
  -t halt
```

A validação foi conduzida em duas frentes complementares diretamente no SWI-Prolog e sobre os endpoints ASGI de `server.py`: (i) **auditoria estrutural exaustiva**, verificando contagens declarativas dos 380 jogos, 14 cidades, 20 clubes, 25 estádios e 155 atrações do CSV, além da geração e validação de todos os **380 jogos × 3 perfis de torcida** (`mandante`, `visitante` e `nenhum` = **1.140 roteiros**) nas quatro auditorias lógicas; e (ii) **validação funcional em cinco cenários representativos** cobrindo abertura fora de casa, clássico estadual com filtro de torcida rival, bloqueio rígido por orçamento, normalização da Arena Barueri com atração em cidade vizinha e rodada final.

---

## 4. Resultados e Discussão

A carga completa de `prolog/rules_planner.pl` no SWI-Prolog 9.0.4 ocorreu sem avisos (*zero warnings*), confirmando exatamente 10 jogos de `abertura`, 10 de `final`, 32 de `classico` e 328 de `regular` (380 partidas). Na bateria exaustiva, todos os **1.140 roteiros** foram aprovados simultaneamente em `roteiro_respeita_esforco/2`, `roteiro_cobre_dias/2`, `roteiro_sem_duplicacoes/1` e `roteiro_respeita_torcida/3`. O tempo de resposta via `MatchTripPrologEngine` ficou em ~99 ms para `exportar_catalogo_json/0` (380 jogos) e ~131 ms para consultas completas de planejamento.

A Tabela 1 resume os cinco cenários validados diretamente no motor lógico.

*Tabela 1. Cenários de teste sobre os 380 jogos do Brasileirão 2026 e respostas reais do motor SWI-Prolog.*

| Cenário | Entrada (`Orc`; `Data`; `Dias`; `Time`; `Modo`; `Pesos`) | Resposta do motor SWI-Prolog |
| :--- | :--- | :--- |
| **1. Abertura fora de casa (Remo)** | R\$ 2.200; 27/01/2026; 3 dias; `remo`; `obrigatorio`; `(5,4,4)` | 1 viável: Salvador/BA, *Vitória x Remo* (`p009`, R1, `abertura`), R\$ 1.895, **124 pts**; bloqueia torcida do Vitória; 4/4 auditorias aprovadas |
| **2. Clássico estadual fora (Flamengo)** | R\$ 3.800; 11/04/2026; 3 dias; `flamengo`; `obrigatorio`; `(5,4,3)` | 1 viável: Rio de Janeiro/RJ, *Fluminense x Flamengo* (`p101`, R11, `classico`), R\$ 2.715, **128 pts**; aloca `tor_fla_1` e bloqueia Fluminense/Vasco/Botafogo |
| **3. Bloqueio rígido por orçamento (Flamengo)** | R\$ 1.800; 11/04/2026; 3 dias; `flamengo`; `obrigatorio`; `(5,4,3)` | Ranking vazio (14 descartadas); diagnóstico explica *Fluminense x Flamengo* a R\$ 2.715 (+R\$ 300 de clássico), R\$ 915 acima do orçamento |
| **4. Arena Barueri e cidade vizinha (Palmeiras)** | R\$ 2.200; 15/05/2026; 3 dias; `palmeiras`; `preferencial`; `(5,4,4)` | 8 viáveis; líder Barueri/SP, *Palmeiras x Cruzeiro* (`p154`, R16, `regular`, Arena Barueri), R\$ 1.820, **109 pts** (2º Chapecó, 75 pts); pré-jogo a 1,2 km + Santana de Parnaíba (`fora_municipio_sede = sim`) no Dia 3 |
| **5. Rodada final fora de casa (Corinthians)** | R\$ 3.500; 01/12/2026; 3 dias; `corinthians`; `obrigatorio`; `(5,4,4)` | 1 viável: Belém/PA, *Remo x Corinthians* (`p380`, R38, `final`), R\$ 1.980, **144 pts**; bloqueia `tor_rem_1` (esquenta do Remo); 4/4 auditorias aprovadas |

No **Cenário 1**, o motor comprova a elegibilidade do time favorito como visitante: o custo de R\$ 1.895 decorre de `620` (deslocamento) + `3 × 310` (diárias) + `215` (ingresso base de R\$ 105 + R\$ 110 de abertura) + `130` (demanda), e a pontuação `124` soma `42 + 24 + 20 + 18 + 18 + 2`. Mesmo jogando no Barradão, `atracao_compativel_torcida/2` impede a inclusão de `tor_vit_1` e `est_barradao_vit`, compondo o roteiro com o tour neutro `est_fonte_nova` e atrações históricas e gastronômicas de Salvador (`atr_067` a `atr_073`).

Nos **Cenários 2 e 3**, o clássico *Fluminense x Flamengo* (`p101`, Maracanã) ilustra simultaneamente a precificação dinâmica e o bloqueio rígido: o custo total de R\$ 2.715 (`820 + 3 × 480 + 295 + 160`, contendo +R\$ 300 de clássico) é aprovado com orçamento de R\$ 3.800 — alocando `tor_fla_1` (*Concentração Rubro-Negra*) no pré-jogo e excluindo qualquer atividade ligada a Fluminense, Vasco ou Botafogo — e bloqueado com orçamento de R\$ 1.800, devolvendo `Ranking = []` e explicitando o excesso de R\$ 915 sem substituir o clube.

No **Cenário 4**, a normalização da Arena Barueri em `barueri` permite que `p154` (*Palmeiras x Cruzeiro*) lidere entre 8 destinos viáveis (R\$ 1.820; `40 + 10 + 20 + 16 + 20 + 3 = 109 pts`, superando Chapecó com 75 pts). O roteiro evidencia a sinergia entre as regras espaciais e de esforço: no pré-jogo entram atrações vizinhas ao estádio (`atr_132` a 1,8 km, `atr_133` a 1,2 km e `tor_pal_bar`), enquanto a atração de município satélite `atr_136` (*Centro Histórico de Santana de Parnaíba*, `fora_municipio_sede = sim`, esforço `alto`) é alocada exclusivamente no Dia 3, após a partida. Por fim, o **Cenário 5** confirma o comportamento na 38ª rodada (+R\$ 420 de acréscimo de final em `p380`, total R\$ 1.980 e 144 pts), bloqueando `tor_rem_1` para o torcedor corintiano em Belém.

Entre as **limitações** do modelo atual destacam-se: (i) calendário, custos de deslocamento, diárias e ingressos base são estáticos, não consultando APIs tarifárias em tempo real; (ii) a logística de transporte interno entre aeroporto, hotel, estádio e cidades vizinhas não é modelada em detalhes; e (iii) o peso do bônus de time favorito no modo `preferencial` (`40`/`32` pontos) tende a dominar o ranking quando há jogo do clube, escolha de modelagem que pode ser recalibrada alterando apenas fatos ou constantes declarativas.

---

## 5. Conclusão

A evolução do *MatchTrip* demonstrou que o SWI-Prolog sustenta com clareza, desempenho e transparência todo o núcleo decisório de um planejador de viagens sobre uma base completa de 380 partidas e 199 atrações. A modelagem declarativa permitiu incorporar a classificação automática dos 16 clássicos estaduais, a normalização da Arena Barueri, o suporte a atrações em municípios vizinhos e o filtro rigoroso de torcida e rivalidade sem transferir lógica para Python ou JavaScript. A validação exaustiva dos 1.140 roteiros nas quatro auditorias declarativas, somada à explicação explícita de bloqueios e descartes, reforça a adequação do paradigma lógico a sistemas de recomendação auditáveis. O código-fonte completo, as planilhas e o guia de execução local estão disponíveis em [https://github.com/caiohenckes/LOGICA-PLANEJAMENTO-INTELIGENTE-](https://github.com/caiohenckes/LOGICA-PLANEJAMENTO-INTELIGENTE-).

---

## Referências

Meidanis, J. (2011). *MC336 – Paradigmas de programação: Prolog*. Notas de aula, Instituto de Computação, Universidade Estadual de Campinas (UNICAMP).
