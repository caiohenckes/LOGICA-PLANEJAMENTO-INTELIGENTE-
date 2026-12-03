% ======================================================================
% MatchTrip (Football Trip Planner) - Base de Conhecimento
% Campeonato Brasileiro Serie A 2026 (5 regioes do Brasil)
% Estilo declarativo baseado na apostila MC336 / Clocksin & Mellish
% ======================================================================

% nome_regiao(RegiaoId, Rotulo).
nome_regiao(norte, 'Norte').
nome_regiao(nordeste, 'Nordeste').
nome_regiao(centro_oeste, 'Centro-Oeste').
nome_regiao(sudeste, 'Sudeste').
nome_regiao(sul, 'Sul').

% cidade(Id, Nome, UF, Regiao, CustoDesloc, CustoDiaria, DuracaoMin, Perfil).
cidade(belem, 'Belem', 'PA', norte, 680, 260, 2,
	'Caldeirao no Mangueirao, cultura amazonica e culinaria paraense').
cidade(salvador, 'Salvador', 'BA', nordeste, 620, 310, 3,
	'Festa na Fonte Nova e Barradao, centro historico e culinaria baiana').
cidade(brasilia, 'Brasilia', 'DF', centro_oeste, 590, 320, 2,
	'Grandes jogos na Arena Mane Garrincha, arquitetura e parques urbanos').
cidade(rio_de_janeiro, 'Rio de Janeiro', 'RJ', sudeste, 820, 480, 3,
	'Templo do futebol no Maracana, praias iconicas e vida cultural').
cidade(sao_paulo, 'Sao Paulo', 'SP', sudeste, 680, 430, 2,
	'Grandes classicos, Museu do Futebol e polo gastronomico nacional').
cidade(santos, 'Santos', 'SP', sudeste, 560, 320, 2,
	'Historia viva na Vila Belmiro, orla ajardinada e museu do cafe').
cidade(belo_horizonte, 'Belo Horizonte', 'MG', sudeste, 490, 290, 2,
	'Tradicao no Mineirao e Arena MRV, culinaria mineira e circuitos').
cidade(porto_alegre, 'Porto Alegre', 'RS', sul, 740, 340, 3,
	'Rivalidade Gre-Nal, orla do Guaiba e gastronomia gaucha').
cidade(curitiba, 'Curitiba', 'PR', sul, 420, 260, 2,
	'Custo acessivel, arenas modernas, parques urbanos e gastronomia').
cidade(chapeco, 'Chapeco', 'SC', sul, 460, 220, 2,
	'Atmosfera acolhedora na Arena Conda e roteiro economico no Oeste').

% clube(Id, Nome, Cidade, EstadioPrincipal).
% 20 clubes participantes do Campeonato Brasileiro Serie A 2026
clube(remo, 'Remo', belem, mangueirao).
clube(bahia, 'Bahia', salvador, fonte_nova).
clube(vitoria, 'Vitoria', salvador, barradao).
clube(flamengo, 'Flamengo', rio_de_janeiro, maracana).
clube(fluminense, 'Fluminense', rio_de_janeiro, maracana).
clube(botafogo, 'Botafogo', rio_de_janeiro, nilton_santos).
clube(vasco, 'Vasco', rio_de_janeiro, sao_januario).
clube(palmeiras, 'Palmeiras', sao_paulo, allianz_parque).
clube(corinthians, 'Corinthians', sao_paulo, neo_quimica_arena).
clube(sao_paulo_fc, 'Sao Paulo', sao_paulo, morumbis).
clube(rb_bragantino, 'RB Bragantino', sao_paulo, allianz_parque).
clube(mirassol, 'Mirassol', sao_paulo, morumbis).
clube(santos, 'Santos', santos, vila_belmiro).
clube(cruzeiro, 'Cruzeiro', belo_horizonte, mineirao).
clube(atletico_mg, 'Atletico-MG', belo_horizonte, arena_mrv).
clube(gremio, 'Gremio', porto_alegre, arena_do_gremio).
clube(internacional, 'Internacional', porto_alegre, beira_rio).
clube(athletico_pr, 'Athletico-PR', curitiba, ligga_arena).
clube(coritiba, 'Coritiba', curitiba, couto_pereira).
clube(chapecoense, 'Chapecoense', chapeco, arena_conda).

% estadio(Id, Nome, Cidade, Regiao, Capacidade, NotaExperiencia).
estadio(mangueirao, 'Mangueirao', belem, bengui, 53000, 9).
estadio(fonte_nova, 'Arena Fonte Nova', salvador, centro, 47000, 9).
estadio(barradao, 'Barradao', salvador, canabrava, 30000, 8).
estadio(arena_mane_garrincha, 'Arena BRB Mane Garrincha', brasilia,
	eixo_monumental, 72000, 9).
estadio(maracana, 'Maracana', rio_de_janeiro, zona_norte, 78000, 10).
estadio(nilton_santos, 'Estadio Nilton Santos', rio_de_janeiro,
	zona_norte, 44000, 9).
estadio(sao_januario, 'Sao Januario', rio_de_janeiro, zona_norte,
	22000, 9).
estadio(allianz_parque, 'Allianz Parque', sao_paulo, zona_oeste,
	43000, 9).
estadio(morumbis, 'MorumBIS', sao_paulo, zona_sul, 66000, 9).
estadio(neo_quimica_arena, 'Neo Quimica Arena', sao_paulo, zona_leste,
	48000, 9).
estadio(vila_belmiro, 'Vila Belmiro', santos, vila_belmiro, 16000, 9).
estadio(mineirao, 'Mineirao', belo_horizonte, pampulha, 61000, 9).
estadio(arena_mrv, 'Arena MRV', belo_horizonte, regiao_oeste, 46000, 8).
estadio(arena_do_gremio, 'Arena do Gremio', porto_alegre, zona_norte,
	55000, 9).
estadio(beira_rio, 'Beira-Rio', porto_alegre, zona_sul, 50000, 9).
estadio(ligga_arena, 'Ligga Arena', curitiba, agua_verde, 42000, 8).
estadio(couto_pereira, 'Couto Pereira', curitiba, alto_da_gloria,
	40000, 8).
estadio(arena_conda, 'Arena Conda', chapeco, centro, 20000, 8).

% Regras de peso simbolico e precificacao dinamica por TipoJogo
% adicional_ingresso_tipo(TipoJogo, AcrescimoReais).
adicional_ingresso_tipo(final, 180).
adicional_ingresso_tipo(classico, 140).
adicional_ingresso_tipo(abertura, 110).
adicional_ingresso_tipo(regular, 0).

% adicional_demanda_viagem(TipoJogo, AcrescimoLogisticoReais).
adicional_demanda_viagem(final, 240).
adicional_demanda_viagem(classico, 160).
adicional_demanda_viagem(abertura, 130).
adicional_demanda_viagem(regular, 0).

% pontos_tipo_jogo(TipoJogo, PontosAtratividade).
pontos_tipo_jogo(final, 34).
pontos_tipo_jogo(classico, 28).
pontos_tipo_jogo(abertura, 24).
pontos_tipo_jogo(regular, 10).

% nome_tipo_jogo(TipoJogo, Rotulo).
nome_tipo_jogo(abertura, 'Abertura (1a rodada)').
nome_tipo_jogo(classico, 'Classico').
nome_tipo_jogo(final, 'Encerramento / Final (38a rodada)').
nome_tipo_jogo(regular, 'Rodada regular').

% partida(Id, Cidade, Estadio, Mandante, Visitante, Data, Horario,
%         Rodada, TipoJogo, CustoIngressoBase).

% --- Rodada 1: Abertura do Brasileirao Serie A 2026 (28 e 29/01/2026) ---
partida(p01, rio_de_janeiro, maracana, flamengo, corinthians,
	data(2026, 1, 28), horario(21, 30), 1, abertura, 150).
partida(p02, sao_paulo, allianz_parque, palmeiras, atletico_mg,
	data(2026, 1, 28), horario(19, 30), 1, abertura, 140).
partida(p03, belem, mangueirao, remo, internacional,
	data(2026, 1, 28), horario(20, 0), 1, abertura, 100).
partida(p04, salvador, fonte_nova, bahia, cruzeiro,
	data(2026, 1, 29), horario(19, 0), 1, abertura, 115).
partida(p05, curitiba, ligga_arena, athletico_pr, botafogo,
	data(2026, 1, 29), horario(20, 0), 1, abertura, 105).
partida(p06, porto_alegre, arena_do_gremio, gremio, santos,
	data(2026, 1, 29), horario(21, 0), 1, abertura, 120).
partida(p07, brasilia, arena_mane_garrincha, vasco, sao_paulo_fc,
	data(2026, 1, 29), horario(19, 30), 1, abertura, 130).
partida(p08, chapeco, arena_conda, chapecoense, vitoria,
	data(2026, 1, 28), horario(19, 0), 1, abertura, 90).

% --- Rodada 14: Classicos Regionais e Nacionais (16 e 17/05/2026) ---
% Curitiba sem jogo mandante nesta janela (evidencia conflito de data)
partida(p09, rio_de_janeiro, maracana, flamengo, fluminense,
	data(2026, 5, 16), horario(18, 30), 14, classico, 160).
partida(p10, sao_paulo, morumbis, sao_paulo_fc, palmeiras,
	data(2026, 5, 16), horario(19, 0), 14, classico, 150).
partida(p11, belo_horizonte, mineirao, cruzeiro, atletico_mg,
	data(2026, 5, 17), horario(16, 0), 14, classico, 135).
partida(p12, salvador, fonte_nova, bahia, vitoria,
	data(2026, 5, 16), horario(16, 0), 14, classico, 120).
partida(p13, porto_alegre, beira_rio, internacional, gremio,
	data(2026, 5, 17), horario(18, 30), 14, classico, 145).
partida(p14, santos, vila_belmiro, santos, corinthians,
	data(2026, 5, 17), horario(11, 0), 14, classico, 130).
partida(p15, brasilia, arena_mane_garrincha, botafogo, vasco,
	data(2026, 5, 16), horario(16, 30), 14, classico, 135).
partida(p16, belem, mangueirao, remo, chapecoense,
	data(2026, 5, 17), horario(16, 0), 14, regular, 95).

% --- Rodada 23: Intermediaria e Classicos (22 e 23/08/2026) ---
partida(p17, curitiba, ligga_arena, athletico_pr, coritiba,
	data(2026, 8, 22), horario(16, 0), 23, classico, 115).
partida(p18, sao_paulo, neo_quimica_arena, corinthians, palmeiras,
	data(2026, 8, 23), horario(16, 0), 23, classico, 155).
partida(p19, belo_horizonte, arena_mrv, atletico_mg, vasco,
	data(2026, 8, 22), horario(19, 0), 23, regular, 110).
partida(p20, salvador, barradao, vitoria, rb_bragantino,
	data(2026, 8, 23), horario(11, 0), 23, regular, 95).
partida(p21, belem, mangueirao, remo, flamengo,
	data(2026, 8, 22), horario(18, 30), 23, regular, 120).
partida(p22, rio_de_janeiro, nilton_santos, botafogo, gremio,
	data(2026, 8, 23), horario(18, 30), 23, regular, 125).
partida(p23, chapeco, arena_conda, chapecoense, mirassol,
	data(2026, 8, 22), horario(16, 0), 23, regular, 85).
partida(p24, brasilia, arena_mane_garrincha, fluminense, cruzeiro,
	data(2026, 8, 23), horario(16, 0), 23, regular, 115).

% --- Rodada 38: Encerramento / Final do Brasileirao 2026 (02/12/2026) ---
partida(p25, rio_de_janeiro, maracana, flamengo, palmeiras,
	data(2026, 12, 2), horario(21, 30), 38, final, 170).
partida(p26, belo_horizonte, mineirao, cruzeiro, botafogo,
	data(2026, 12, 2), horario(21, 30), 38, final, 140).
partida(p27, porto_alegre, beira_rio, internacional, sao_paulo_fc,
	data(2026, 12, 2), horario(21, 30), 38, final, 135).
partida(p28, salvador, fonte_nova, bahia, fluminense,
	data(2026, 12, 2), horario(21, 30), 38, final, 130).
partida(p29, curitiba, couto_pereira, coritiba, atletico_mg,
	data(2026, 12, 2), horario(21, 30), 38, final, 115).
partida(p30, sao_paulo, neo_quimica_arena, corinthians, gremio,
	data(2026, 12, 2), horario(21, 30), 38, final, 150).
partida(p31, belem, mangueirao, remo, vasco,
	data(2026, 12, 2), horario(21, 30), 38, final, 110).
partida(p32, santos, vila_belmiro, santos, athletico_pr,
	data(2026, 12, 2), horario(21, 30), 38, final, 125).
partida(p33, brasilia, arena_mane_garrincha, vitoria, chapecoense,
	data(2026, 12, 2), horario(21, 30), 38, final, 110).

% atracao(Id, Cidade, Nome, Categoria, Esforco, Regiao, Nota).
% Categorias: estadio, futebol, turismo, gastronomia.
% Esforco: baixo, medio, alto.

% --- Belem (Norte) ---
atracao(a_bel_1, belem, 'Tour Guiado no Novo Mangueirao e Gramado',
	estadio, baixo, bengui, 9).
atracao(a_bel_2, belem, 'Esquenta Fenomeno Azul na Augusto Montenegro',
	futebol, baixo, bengui, 9).
atracao(a_bel_3, belem, 'Mercado Ver-o-Peso e Feira do Acai',
	gastronomia, baixo, cidade_velha, 10).
atracao(a_bel_4, belem, 'Estacao das Docas e Culinaria Amazonica',
	gastronomia, baixo, campina, 10).
atracao(a_bel_5, belem, 'Forte do Presepio e Complexo Feliz Lusitania',
	turismo, medio, cidade_velha, 9).
atracao(a_bel_6, belem, 'Mangal das Garcas e Mirante do Rio Guama',
	turismo, baixo, cidade_velha, 9).
atracao(a_bel_7, belem, 'Trilha Ecologica no Parque Estadual do Utinga',
	turismo, alto, curio_utinga, 9).
atracao(a_bel_8, belem, 'Degustacao de Tacaca e Manicoba na Praca Batista Campos',
	gastronomia, medio, batista_campos, 9).
atracao(a_bel_9, belem, 'Museu Paraense Emilio Goeldi e Bosque',
	turismo, medio, sao_braz, 9).

% --- Salvador (Nordeste) ---
atracao(a_ssa_1, salvador, 'Tour Arena Fonte Nova e Memorial do Futebol',
	estadio, baixo, centro, 9).
atracao(a_ssa_2, salvador, 'Concentracao de Torcedores no Dique do Tororo',
	futebol, baixo, centro, 9).
atracao(a_ssa_3, salvador, 'Tour no Barradao e Memorial Rubro-Negro',
	estadio, baixo, canabrava, 8).
atracao(a_ssa_4, salvador, 'Esquenta de Arquibancada no Entorno do Barradao',
	futebol, baixo, canabrava, 8).
atracao(a_ssa_5, salvador, 'Pelourinho e Elevador Lacerda',
	turismo, medio, centro, 10).
atracao(a_ssa_6, salvador, 'Circuito a Pe Forte de Santo Antonio e Barra',
	turismo, alto, barra, 9).
atracao(a_ssa_7, salvador, 'Rota do Acaraje no Rio Vermelho',
	gastronomia, baixo, rio_vermelho, 10).
atracao(a_ssa_8, salvador, 'Moqueca Baiana no Porto da Barra',
	gastronomia, medio, barra, 10).
atracao(a_ssa_9, salvador, 'Mercado Modelo e Baia de Todos-os-Santos',
	turismo, baixo, centro, 9).

% --- Brasilia (Centro-Oeste) ---
atracao(a_bsb_1, brasilia, 'Tour Oficial na Arena BRB Mane Garrincha',
	estadio, baixo, eixo_monumental, 9).
atracao(a_bsb_2, brasilia, 'Pre-jogo e Fan Fest no Eixo Monumental',
	futebol, baixo, eixo_monumental, 8).
atracao(a_bsb_3, brasilia, 'Praca dos Tres Poderes e Catedral Metropolitana',
	turismo, medio, eixo_monumental, 10).
atracao(a_bsb_4, brasilia, 'Pontao do Lago Sul e Por do Sol',
	turismo, baixo, lago_sul, 9).
atracao(a_bsb_5, brasilia, 'Caminhada Longa no Parque Nacional de Brasilia',
	turismo, alto, zona_norte, 8).
atracao(a_bsb_6, brasilia, 'Circuito Gastronomico na Asa Sul',
	gastronomia, baixo, asa_sul, 9).
atracao(a_bsb_7, brasilia, 'Culinaria do Cerrado e Pequi na Vila Planalto',
	gastronomia, medio, vila_planalto, 9).
atracao(a_bsb_8, brasilia, 'Torre de TV e Feira de Artesanato',
	turismo, baixo, eixo_monumental, 8).
atracao(a_bsb_9, brasilia, 'Jantar de Carnes e Cafes Especiais na Asa Norte',
	gastronomia, baixo, asa_norte, 9).

% --- Rio de Janeiro (Sudeste) ---
atracao(a_rio_1, rio_de_janeiro, 'Tour Oficial do Maracana e Bastidores',
	estadio, baixo, zona_norte, 10).
atracao(a_rio_2, rio_de_janeiro, 'Bar dos Torcedores no Entorno do Maracana',
	futebol, baixo, zona_norte, 9).
atracao(a_rio_3, rio_de_janeiro, 'Visita Historica a Sao Januario e Nilton Santos',
	estadio, medio, zona_norte, 9).
atracao(a_rio_4, rio_de_janeiro, 'Orla de Copacabana e Ipanema',
	turismo, medio, zona_sul, 10).
atracao(a_rio_5, rio_de_janeiro, 'Trilha do Morro da Urca e Pao de Acucar',
	turismo, alto, zona_sul, 10).
atracao(a_rio_6, rio_de_janeiro, 'Botequins Tradicionais da Tijuca',
	gastronomia, baixo, zona_norte, 9).
atracao(a_rio_7, rio_de_janeiro, 'Feira de Sao Cristovao e Culinaria Tipica',
	gastronomia, medio, zona_norte, 8).
atracao(a_rio_8, rio_de_janeiro, 'Cristo Redentor via Trem do Corcovado',
	turismo, medio, zona_sul, 10).
atracao(a_rio_9, rio_de_janeiro, 'Jantar Boemio em Santa Teresa e Lapa',
	gastronomia, baixo, centro, 9).

% --- Sao Paulo (Sudeste) ---
atracao(a_sp_1, sao_paulo, 'Tour Guiado no Allianz Parque e Sala de Trofeus',
	estadio, baixo, zona_oeste, 9).
atracao(a_sp_2, sao_paulo, 'Tour Oficial no MorumBIS e Memorial Tricolor',
	estadio, baixo, zona_sul, 9).
atracao(a_sp_3, sao_paulo, 'Tour na Neo Quimica Arena em Itaquera',
	estadio, baixo, zona_leste, 9).
atracao(a_sp_4, sao_paulo, 'Esquenta da Fiel no Entorno de Itaquera',
	futebol, baixo, zona_leste, 9).
atracao(a_sp_5, sao_paulo, 'Museu do Futebol no Pacaembu',
	futebol, baixo, centro, 10).
atracao(a_sp_6, sao_paulo, 'Avenida Paulista e MASP',
	turismo, medio, centro, 9).
atracao(a_sp_7, sao_paulo, 'Caminhada Longa no Parque Ibirapuera e Museus',
	turismo, alto, zona_sul, 9).
atracao(a_sp_8, sao_paulo, 'Mercado Municipal e Sanduiche de Mortadela',
	gastronomia, baixo, centro, 9).
atracao(a_sp_9, sao_paulo, 'Roteiro de Cantinas Italianas no Bixiga',
	gastronomia, medio, centro, 10).
atracao(a_sp_10, sao_paulo, 'Bairro da Liberdade e Feira Cultural',
	turismo, baixo, centro, 8).

% --- Santos (Sudeste) ---
atracao(a_san_1, santos, 'Memorial das Conquistas na Vila Belmiro',
	estadio, baixo, vila_belmiro, 10).
atracao(a_san_2, santos, 'Pre-jogo Tradicional nos Bares da Vila Belmiro',
	futebol, baixo, vila_belmiro, 9).
atracao(a_san_3, santos, 'Museu Pele e Centro Historico de Santos',
	futebol, baixo, centro, 10).
atracao(a_san_4, santos, 'Orla da Praia do Gonzaga e Jardins da Orla',
	turismo, baixo, gonzaga, 9).
atracao(a_san_5, santos, 'Bonde Turistico e Museu do Cafe',
	turismo, baixo, centro, 9).
atracao(a_san_6, santos, 'Subida a Pe ao Monte Serrat e Mirante',
	turismo, alto, centro, 8).
atracao(a_san_7, santos, 'Almocos de Frutos do Mar na Ponta da Praia',
	gastronomia, baixo, ponta_da_praia, 9).
atracao(a_san_8, santos, 'Cafes Historicos e Pastelaria no Gonzaga',
	gastronomia, baixo, gonzaga, 9).
atracao(a_san_9, santos, 'Aquario Municipal e Caminhada no Quebra-Mar',
	turismo, medio, jose_menino, 8).

% --- Belo Horizonte (Sudeste) ---
atracao(a_bh_1, belo_horizonte, 'Museu Brasileiro do Futebol no Mineirao',
	estadio, baixo, pampulha, 9).
atracao(a_bh_2, belo_horizonte, 'Pre-jogo na Esplanada do Mineirao',
	futebol, baixo, pampulha, 9).
atracao(a_bh_3, belo_horizonte, 'Tour Tecnologico na Arena MRV',
	estadio, baixo, regiao_oeste, 9).
atracao(a_bh_4, belo_horizonte, 'Esquenta de Torcedores no Entorno da Arena MRV',
	futebol, baixo, regiao_oeste, 8).
atracao(a_bh_5, belo_horizonte, 'Conjunto Moderno da Pampulha',
	turismo, medio, pampulha, 9).
atracao(a_bh_6, belo_horizonte, 'Trilha e Mirante da Serra do Curral',
	turismo, alto, zona_sul, 8).
atracao(a_bh_7, belo_horizonte, 'Mercado Central de Belo Horizonte',
	gastronomia, baixo, centro, 10).
atracao(a_bh_8, belo_horizonte, 'Circuito de Botequins e Comida Mineira na Savassi',
	gastronomia, medio, zona_sul, 10).
atracao(a_bh_9, belo_horizonte, 'Circuito Cultural Praca da Liberdade',
	turismo, baixo, centro, 9).

% --- Porto Alegre (Sul) ---
atracao(a_poa_1, porto_alegre, 'Tour no Beira-Rio e Museu do Inter',
	estadio, baixo, zona_sul, 9).
atracao(a_poa_2, porto_alegre, 'Pre-jogo na Orla do Beira-Rio',
	futebol, baixo, zona_sul, 9).
atracao(a_poa_3, porto_alegre, 'Tour na Arena do Gremio e Memorial',
	estadio, baixo, zona_norte, 9).
atracao(a_poa_4, porto_alegre, 'Esquenta Tricolor na Esplanada da Arena',
	futebol, baixo, zona_norte, 9).
atracao(a_poa_5, porto_alegre, 'Por do Sol na Orla do Guaiba',
	turismo, baixo, centro, 9).
atracao(a_poa_6, porto_alegre, 'Caminhada Extensa pelos Parques Redencao e Moinhos',
	turismo, alto, centro, 8).
atracao(a_poa_7, porto_alegre, 'Churrascaria Tradicional Gaucha',
	gastronomia, baixo, zona_sul, 10).
atracao(a_poa_8, porto_alegre, 'Mercado Publico e Cafes do Centro Historico',
	gastronomia, medio, centro, 9).
atracao(a_poa_9, porto_alegre, 'Fundacao Ibere Camargo',
	turismo, baixo, zona_sul, 8).

% --- Curitiba (Sul) ---
atracao(a_cwb_1, curitiba, 'Tour da Ligga Arena e Sala de Imprensa',
	estadio, baixo, agua_verde, 9).
atracao(a_cwb_2, curitiba, 'Encontro de Torcedores na Praca Afonso Botelho',
	futebol, baixo, agua_verde, 8).
atracao(a_cwb_3, curitiba, 'Tour no Couto Pereira e Memorial Alviverde',
	estadio, baixo, alto_da_gloria, 8).
atracao(a_cwb_4, curitiba, 'Pre-jogo Tradicional no Alto da Gloria',
	futebol, baixo, alto_da_gloria, 8).
atracao(a_cwb_5, curitiba, 'Jardim Botanico e Museu Oscar Niemeyer',
	turismo, medio, centro, 9).
atracao(a_cwb_6, curitiba, 'Roteiro Completo Parque Barigui e Tangua',
	turismo, alto, zona_norte, 8).
atracao(a_cwb_7, curitiba, 'Gastronomia Italiana em Santa Felicidade',
	gastronomia, baixo, santa_felicidade, 9).
atracao(a_cwb_8, curitiba, 'Mercado Municipal e Cafes Especiais',
	gastronomia, medio, centro, 8).
atracao(a_cwb_9, curitiba, 'Largo da Ordem e Centro Historico',
	turismo, baixo, centro, 8).

% --- Chapeco (Sul) ---
atracao(a_xap_1, chapeco, 'Tour na Arena Conda e Memorial da Chapecoense',
	estadio, baixo, centro, 9).
atracao(a_xap_2, chapeco, 'Esquenta de Torcedores na Avenida Getulio Vargas',
	futebol, baixo, centro, 8).
atracao(a_xap_3, chapeco, 'Ecoparque de Chapeco e Passeio Leve',
	turismo, baixo, passo_dos_fortes, 8).
atracao(a_xap_4, chapeco, 'Catedral Santo Antonio e Praca Coronel Bertaso',
	turismo, baixo, centro, 8).
atracao(a_xap_5, chapeco, 'Trilha e Mirante da Ferradura no Rio Uruguai',
	turismo, alto, zona_sul, 8).
atracao(a_xap_6, chapeco, 'Cafe Colonial Tipico do Oeste Catarinense',
	gastronomia, baixo, centro, 9).
atracao(a_xap_7, chapeco, 'Churrasco e Costela Fogo de Chao',
	gastronomia, baixo, presidente_medici, 9).
atracao(a_xap_8, chapeco, 'Museu de Historia e Arte de Chapeco',
	turismo, baixo, centro, 8).
atracao(a_xap_9, chapeco, 'Rota Gastronomica de Cervejarias Artesanais',
	gastronomia, medio, centro, 8).
