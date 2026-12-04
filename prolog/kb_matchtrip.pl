% ======================================================================
% MatchTrip (Football Trip Planner) - Base de Conhecimento Completa
% Campeonato Brasileiro Serie A 2026: 380 jogos + 155 atracoes CSV
% 14 cidades-sede nas 5 regioes, 20 clubes, 25 estadios, 16 classicos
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
	'Historia viva na Vila Belmiro, orla ajardinada e Museu Pele').
cidade(belo_horizonte, 'Belo Horizonte', 'MG', sudeste, 490, 290, 2,
	'Tradicao no Mineirao e Arena MRV, culinaria mineira e circuitos').
cidade(barueri, 'Barueri', 'SP', sudeste, 640, 350, 2,
	'Jogos na Arena Barueri, polo Alphaville, parques e gastronomia').
cidade(braganca_paulista, 'Braganca Paulista', 'SP', sudeste, 540, 270, 2,
	'Clima de interior no Cicero S. Marques, lago do Taboao e linguica artesanal').
cidade(campinas, 'Campinas', 'SP', sudeste, 550, 290, 2,
	'Tradicao no Brinco de Ouro, Parque Taquaral e polo gastronomico no Cambui').
cidade(mirassol, 'Mirassol', 'SP', sudeste, 530, 230, 2,
	'Atmosfera intimista no Maiao, natureza e turismo rural paulista').
cidade(porto_alegre, 'Porto Alegre', 'RS', sul, 740, 340, 3,
	'Rivalidade Gre-Nal, orla do Guaiba e gastronomia gaucha').
cidade(curitiba, 'Curitiba', 'PR', sul, 420, 260, 2,
	'Custo acessivel, arenas modernas, parques urbanos e gastronomia').
cidade(chapeco, 'Chapeco', 'SC', sul, 460, 220, 2,
	'Atmosfera acolhedora na Arena Conda e roteiro economico no Oeste').

% clube(Id, Nome, Cidade, EstadioPrincipal).
clube(remo, 'Remo', belem, mangueirao).
clube(bahia, 'Bahia', salvador, arena_fonte_nova).
clube(vitoria, 'Vitoria', salvador, barradao).
clube(flamengo, 'Flamengo', rio_de_janeiro, maracana).
clube(fluminense, 'Fluminense', rio_de_janeiro, maracana).
clube(botafogo, 'Botafogo', rio_de_janeiro, nilton_santos).
clube(vasco, 'Vasco da Gama', rio_de_janeiro, sao_januario).
clube(palmeiras, 'Palmeiras', sao_paulo, allianz_parque).
clube(corinthians, 'Corinthians', sao_paulo, neo_quimica_arena).
clube(sao_paulo_fc, 'Sao Paulo', sao_paulo, morumbis).
clube(rb_bragantino, 'Red Bull Bragantino', braganca_paulista, cicero_s_marques).
clube(mirassol, 'Mirassol', mirassol, jose_m_c_maia).
clube(santos, 'Santos', santos, vila_belmiro).
clube(cruzeiro, 'Cruzeiro', belo_horizonte, mineirao).
clube(atletico_mg, 'Atletico-MG', belo_horizonte, arena_mrv).
clube(gremio, 'Gremio', porto_alegre, arena_do_gremio).
clube(internacional, 'Internacional', porto_alegre, beira_rio).
clube(athletico_pr, 'Athletico-PR', curitiba, arena_da_baixada).
clube(coritiba, 'Coritiba', curitiba, couto_pereira).
clube(chapecoense, 'Chapecoense', chapeco, arena_conda).

% classico_par(TimeA, TimeB).
% 16 classicos oficiais do Brasileirao Serie A 2026 (simetricos via regras).
classico_par(flamengo, vasco).
classico_par(fluminense, flamengo).
classico_par(botafogo, fluminense).
classico_par(botafogo, flamengo).
classico_par(botafogo, vasco).
classico_par(fluminense, vasco).
classico_par(palmeiras, corinthians).
classico_par(palmeiras, sao_paulo_fc).
classico_par(corinthians, sao_paulo_fc).
classico_par(corinthians, santos).
classico_par(santos, sao_paulo_fc).
classico_par(palmeiras, santos).
classico_par(atletico_mg, cruzeiro).
classico_par(gremio, internacional).
classico_par(athletico_pr, coritiba).
classico_par(bahia, vitoria).

% estadio(Id, Nome, Cidade, Regiao, Capacidade, NotaExperiencia).
estadio(allianz_parque, 'Allianz Parque', sao_paulo, zona_oeste, 43713, 9).
estadio(arena_barueri, 'Arena Barueri', barueri, jardim_belval, 31452, 8).
estadio(arena_conda, 'Arena Conda', chapeco, centro, 20089, 8).
estadio(arena_da_baixada, 'Arena da Baixada', curitiba, agua_verde, 42372, 9).
estadio(arena_do_gremio, 'Arena do Gremio', porto_alegre, humaita, 55662, 9).
estadio(arena_fonte_nova, 'Arena Fonte Nova', salvador, centro, 47907, 9).
estadio(arena_mrv, 'Arena MRV', belo_horizonte, california, 44892, 9).
estadio(baenao, 'Baenao', belem, marco, 13792, 8).
estadio(barradao, 'Barradao', salvador, canabrava, 30793, 8).
estadio(beira_rio, 'Beira-Rio', porto_alegre, praia_de_belas, 50842, 9).
estadio(brinco_de_ouro, 'Brinco de Ouro', campinas, jardim_proenca, 29130, 8).
estadio(caninde, 'Caninde', sao_paulo, caninde, 21004, 8).
estadio(cicero_s_marques, 'Cicero S. Marques', braganca_paulista, jardim_nova_braganca, 17724, 8).
estadio(couto_pereira, 'Couto Pereira', curitiba, alto_da_gloria, 40502, 8).
estadio(jose_m_c_maia, 'Jose M. C. Maia (Maiao)', mirassol, centro, 15000, 8).
estadio(mane_garrincha, 'Arena BRB Mane Garrincha', brasilia, eixo_monumental, 72788, 9).
estadio(mangueirao, 'Mangueirao', belem, bengui, 53645, 9).
estadio(maracana, 'Maracana', rio_de_janeiro, maracana, 78838, 10).
estadio(mineirao, 'Mineirao', belo_horizonte, pampulha, 61927, 9).
estadio(morumbis, 'Morumbis', sao_paulo, morumbi, 66795, 9).
estadio(neo_quimica_arena, 'Neo Quimica Arena', sao_paulo, itaquera, 49205, 9).
estadio(nilton_santos, 'Estadio Nilton Santos', rio_de_janeiro, engenho_de_dentro, 44661, 9).
estadio(nubank_parque, 'Nubank Parque', sao_paulo, zona_oeste, 43713, 9).
estadio(sao_januario, 'Sao Januario', rio_de_janeiro, vasco_da_gama, 21880, 9).
estadio(vila_belmiro, 'Vila Belmiro', santos, vila_belmiro, 16068, 9).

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

% partida(Id, Cidade, Estadio, Mandante, Visitante, data(Ano, Mes, Dia),
%         horario(Hora, Min), Rodada, TipoJogo, CustoIngressoBase).
% Nota: o motor rules_planner.pl reclassifica TipoJogo declarativamente
% via classificar_tipo_jogo/4 a partir de Rodada e classico_par/2.
partida(p001, rio_de_janeiro, maracana, fluminense, gremio,
	data(2026, 1, 28), horario(19, 30), 1, abertura, 155).
partida(p002, rio_de_janeiro, nilton_santos, botafogo, cruzeiro,
	data(2026, 1, 29), horario(21, 30), 1, abertura, 130).
partida(p003, sao_paulo, morumbis, sao_paulo_fc, flamengo,
	data(2026, 1, 28), horario(21, 30), 1, abertura, 145).
partida(p004, santos, vila_belmiro, corinthians, bahia,
	data(2026, 1, 28), horario(20, 0), 1, abertura, 125).
partida(p005, mirassol, jose_m_c_maia, mirassol, vasco,
	data(2026, 1, 29), horario(20, 0), 1, abertura, 95).
partida(p006, belo_horizonte, arena_mrv, atletico_mg, palmeiras,
	data(2026, 1, 28), horario(19, 0), 1, abertura, 125).
partida(p007, porto_alegre, beira_rio, internacional, athletico_pr,
	data(2026, 1, 28), horario(19, 0), 1, abertura, 130).
partida(p008, curitiba, couto_pereira, coritiba, rb_bragantino,
	data(2026, 1, 28), horario(19, 0), 1, abertura, 110).
partida(p009, salvador, barradao, vitoria, remo,
	data(2026, 1, 28), horario(19, 0), 1, abertura, 105).
partida(p010, chapeco, arena_conda, chapecoense, santos,
	data(2026, 1, 28), horario(20, 0), 1, abertura, 90).
partida(p011, rio_de_janeiro, maracana, flamengo, internacional,
	data(2026, 2, 4), horario(19, 0), 2, regular, 155).
partida(p012, rio_de_janeiro, sao_januario, vasco, chapecoense,
	data(2026, 2, 5), horario(20, 0), 2, regular, 125).
partida(p013, santos, vila_belmiro, santos, sao_paulo_fc,
	data(2026, 2, 4), horario(20, 0), 2, classico, 125).
partida(p014, barueri, arena_barueri, palmeiras, vitoria,
	data(2026, 2, 4), horario(21, 30), 2, regular, 130).
partida(p015, braganca_paulista, cicero_s_marques, rb_bragantino, atletico_mg,
	data(2026, 2, 4), horario(19, 0), 2, regular, 105).
partida(p016, belo_horizonte, mineirao, cruzeiro, coritiba,
	data(2026, 2, 5), horario(21, 30), 2, regular, 130).
partida(p017, porto_alegre, arena_do_gremio, gremio, botafogo,
	data(2026, 2, 4), horario(21, 30), 2, regular, 130).
partida(p018, curitiba, arena_da_baixada, athletico_pr, corinthians,
	data(2026, 2, 19), horario(19, 30), 2, regular, 115).
partida(p019, salvador, arena_fonte_nova, bahia, fluminense,
	data(2026, 2, 5), horario(19, 0), 2, regular, 120).
partida(p020, belem, mangueirao, remo, mirassol,
	data(2026, 2, 4), horario(20, 0), 2, regular, 100).
partida(p021, rio_de_janeiro, maracana, fluminense, botafogo,
	data(2026, 2, 12), horario(19, 30), 3, classico, 155).
partida(p022, rio_de_janeiro, sao_januario, vasco, bahia,
	data(2026, 2, 11), horario(21, 30), 3, regular, 125).
partida(p023, sao_paulo, morumbis, sao_paulo_fc, gremio,
	data(2026, 2, 11), horario(21, 30), 3, regular, 145).
partida(p024, sao_paulo, neo_quimica_arena, corinthians, rb_bragantino,
	data(2026, 2, 12), horario(20, 0), 3, regular, 150).
partida(p025, mirassol, jose_m_c_maia, mirassol, cruzeiro,
	data(2026, 2, 11), horario(19, 0), 3, regular, 95).
partida(p026, belo_horizonte, arena_mrv, atletico_mg, remo,
	data(2026, 2, 11), horario(20, 0), 3, regular, 125).
partida(p027, porto_alegre, beira_rio, internacional, palmeiras,
	data(2026, 2, 12), horario(21, 30), 3, regular, 130).
partida(p028, curitiba, arena_da_baixada, athletico_pr, santos,
	data(2026, 2, 12), horario(19, 0), 3, regular, 115).
partida(p029, salvador, barradao, vitoria, flamengo,
	data(2026, 2, 10), horario(21, 30), 3, regular, 105).
partida(p030, chapeco, arena_conda, chapecoense, coritiba,
	data(2026, 2, 11), horario(19, 0), 3, regular, 90).
partida(p031, rio_de_janeiro, maracana, flamengo, mirassol,
	data(2026, 9, 2), horario(19, 30), 4, regular, 155).
partida(p032, rio_de_janeiro, nilton_santos, botafogo, vitoria,
	data(2026, 7, 23), horario(19, 30), 4, regular, 130).
partida(p033, santos, vila_belmiro, santos, vasco,
	data(2026, 2, 26), horario(19, 0), 4, regular, 125).
partida(p034, barueri, arena_barueri, palmeiras, fluminense,
	data(2026, 2, 25), horario(21, 30), 4, regular, 130).
partida(p035, braganca_paulista, cicero_s_marques, rb_bragantino, athletico_pr,
	data(2026, 2, 25), horario(19, 0), 4, regular, 105).
partida(p036, belo_horizonte, mineirao, cruzeiro, corinthians,
	data(2026, 2, 25), horario(20, 0), 4, regular, 130).
partida(p037, porto_alegre, arena_do_gremio, gremio, atletico_mg,
	data(2026, 2, 25), horario(21, 30), 4, regular, 130).
partida(p038, curitiba, couto_pereira, coritiba, sao_paulo_fc,
	data(2026, 2, 25), horario(19, 30), 4, regular, 110).
partida(p039, salvador, arena_fonte_nova, bahia, chapecoense,
	data(2026, 7, 17), horario(19, 30), 4, regular, 120).
partida(p040, belem, mangueirao, remo, internacional,
	data(2026, 2, 25), horario(19, 0), 4, regular, 100).
partida(p041, rio_de_janeiro, maracana, flamengo, cruzeiro,
	data(2026, 3, 11), horario(21, 30), 5, regular, 155).
partida(p042, rio_de_janeiro, sao_januario, vasco, palmeiras,
	data(2026, 3, 12), horario(19, 30), 5, regular, 125).
partida(p043, sao_paulo, caninde, sao_paulo_fc, chapecoense,
	data(2026, 3, 12), horario(20, 0), 5, regular, 115).
partida(p044, sao_paulo, neo_quimica_arena, corinthians, coritiba,
	data(2026, 3, 11), horario(21, 30), 5, regular, 150).
partida(p045, mirassol, jose_m_c_maia, mirassol, santos,
	data(2026, 3, 10), horario(21, 30), 5, regular, 95).
partida(p046, belo_horizonte, arena_mrv, atletico_mg, internacional,
	data(2026, 3, 11), horario(19, 0), 5, regular, 125).
partida(p047, porto_alegre, arena_do_gremio, gremio, rb_bragantino,
	data(2026, 3, 12), horario(21, 30), 5, regular, 130).
partida(p048, curitiba, arena_da_baixada, athletico_pr, botafogo,
	data(2026, 3, 29), horario(19, 30), 5, regular, 115).
partida(p049, salvador, arena_fonte_nova, bahia, vitoria,
	data(2026, 3, 11), horario(20, 0), 5, classico, 120).
partida(p050, belem, mangueirao, remo, fluminense,
	data(2026, 3, 12), horario(19, 0), 5, regular, 100).
partida(p051, rio_de_janeiro, maracana, fluminense, athletico_pr,
	data(2026, 3, 15), horario(16, 0), 6, regular, 155).
partida(p052, rio_de_janeiro, nilton_santos, botafogo, flamengo,
	data(2026, 3, 14), horario(20, 30), 6, classico, 130).
partida(p053, santos, vila_belmiro, santos, corinthians,
	data(2026, 3, 15), horario(16, 0), 6, classico, 125).
partida(p054, sao_paulo, allianz_parque, palmeiras, mirassol,
	data(2026, 3, 15), horario(18, 30), 6, regular, 150).
partida(p055, braganca_paulista, cicero_s_marques, rb_bragantino, sao_paulo_fc,
	data(2026, 3, 15), horario(20, 30), 6, regular, 105).
partida(p056, belo_horizonte, mineirao, cruzeiro, vasco,
	data(2026, 3, 15), horario(20, 30), 6, regular, 130).
partida(p057, porto_alegre, beira_rio, internacional, bahia,
	data(2026, 3, 15), horario(16, 0), 6, regular, 130).
partida(p058, curitiba, couto_pereira, coritiba, remo,
	data(2026, 3, 15), horario(18, 30), 6, regular, 110).
partida(p059, salvador, barradao, vitoria, atletico_mg,
	data(2026, 3, 14), horario(18, 30), 6, regular, 105).
partida(p060, chapeco, arena_conda, chapecoense, gremio,
	data(2026, 3, 16), horario(20, 0), 6, regular, 90).
partida(p061, rio_de_janeiro, maracana, flamengo, remo,
	data(2026, 3, 19), horario(20, 0), 7, regular, 155).
partida(p062, rio_de_janeiro, maracana, vasco, fluminense,
	data(2026, 3, 18), horario(21, 30), 7, classico, 155).
partida(p063, santos, vila_belmiro, santos, internacional,
	data(2026, 3, 18), horario(21, 30), 7, regular, 125).
partida(p064, sao_paulo, allianz_parque, palmeiras, botafogo,
	data(2026, 3, 18), horario(19, 0), 7, regular, 150).
partida(p065, mirassol, jose_m_c_maia, mirassol, coritiba,
	data(2026, 3, 18), horario(20, 0), 7, regular, 95).
partida(p066, belo_horizonte, arena_mrv, atletico_mg, sao_paulo_fc,
	data(2026, 3, 18), horario(20, 0), 7, regular, 125).
partida(p067, porto_alegre, arena_do_gremio, gremio, vitoria,
	data(2026, 3, 19), horario(19, 0), 7, regular, 130).
partida(p068, curitiba, arena_da_baixada, athletico_pr, cruzeiro,
	data(2026, 3, 18), horario(19, 30), 7, regular, 115).
partida(p069, salvador, arena_fonte_nova, bahia, rb_bragantino,
	data(2026, 3, 18), horario(19, 0), 7, regular, 120).
partida(p070, chapeco, arena_conda, chapecoense, corinthians,
	data(2026, 3, 19), horario(21, 30), 7, regular, 90).
partida(p071, rio_de_janeiro, maracana, fluminense, atletico_mg,
	data(2026, 3, 21), horario(18, 30), 8, regular, 155).
partida(p072, rio_de_janeiro, sao_januario, vasco, gremio,
	data(2026, 3, 22), horario(16, 0), 8, regular, 125).
partida(p073, sao_paulo, morumbis, sao_paulo_fc, palmeiras,
	data(2026, 3, 21), horario(21, 0), 8, classico, 145).
partida(p074, sao_paulo, neo_quimica_arena, corinthians, flamengo,
	data(2026, 3, 22), horario(20, 30), 8, regular, 150).
partida(p075, braganca_paulista, cicero_s_marques, rb_bragantino, botafogo,
	data(2026, 3, 21), horario(16, 0), 8, regular, 105).
partida(p076, belo_horizonte, mineirao, cruzeiro, santos,
	data(2026, 3, 22), horario(16, 0), 8, regular, 130).
partida(p077, porto_alegre, beira_rio, internacional, chapecoense,
	data(2026, 3, 22), horario(18, 30), 8, regular, 130).
partida(p078, curitiba, arena_da_baixada, athletico_pr, coritiba,
	data(2026, 3, 22), horario(16, 0), 8, classico, 115).
partida(p079, salvador, barradao, vitoria, mirassol,
	data(2026, 3, 22), horario(18, 30), 8, regular, 105).
partida(p080, belem, mangueirao, remo, bahia,
	data(2026, 3, 22), horario(16, 0), 8, regular, 100).
partida(p081, rio_de_janeiro, maracana, fluminense, corinthians,
	data(2026, 4, 1), horario(21, 30), 9, regular, 155).
partida(p082, rio_de_janeiro, nilton_santos, botafogo, mirassol,
	data(2026, 4, 1), horario(19, 30), 9, regular, 130).
partida(p083, santos, vila_belmiro, santos, remo,
	data(2026, 4, 2), horario(19, 0), 9, regular, 125).
partida(p084, barueri, arena_barueri, palmeiras, gremio,
	data(2026, 4, 2), horario(21, 30), 9, regular, 130).
partida(p085, braganca_paulista, cicero_s_marques, rb_bragantino, flamengo,
	data(2026, 4, 2), horario(21, 30), 9, regular, 105).
partida(p086, belo_horizonte, mineirao, cruzeiro, vitoria,
	data(2026, 4, 1), horario(20, 0), 9, regular, 130).
partida(p087, porto_alegre, beira_rio, internacional, sao_paulo_fc,
	data(2026, 4, 1), horario(19, 30), 9, regular, 130).
partida(p088, curitiba, couto_pereira, coritiba, vasco,
	data(2026, 4, 1), horario(20, 30), 9, regular, 110).
partida(p089, salvador, arena_fonte_nova, bahia, athletico_pr,
	data(2026, 4, 1), horario(20, 0), 9, regular, 120).
partida(p090, chapeco, arena_conda, chapecoense, atletico_mg,
	data(2026, 4, 2), horario(19, 0), 9, regular, 90).
partida(p091, rio_de_janeiro, maracana, flamengo, santos,
	data(2026, 4, 5), horario(17, 30), 10, regular, 155).
partida(p092, rio_de_janeiro, sao_januario, vasco, botafogo,
	data(2026, 4, 4), horario(21, 0), 10, classico, 125).
partida(p093, sao_paulo, morumbis, sao_paulo_fc, cruzeiro,
	data(2026, 4, 4), horario(18, 30), 10, regular, 145).
partida(p094, sao_paulo, neo_quimica_arena, corinthians, internacional,
	data(2026, 4, 5), horario(19, 30), 10, regular, 150).
partida(p095, mirassol, jose_m_c_maia, mirassol, rb_bragantino,
	data(2026, 4, 5), horario(20, 0), 10, regular, 95).
partida(p096, belo_horizonte, arena_mrv, atletico_mg, athletico_pr,
	data(2026, 4, 5), horario(17, 30), 10, regular, 125).
partida(p097, porto_alegre, arena_do_gremio, gremio, remo,
	data(2026, 4, 5), horario(20, 30), 10, regular, 130).
partida(p098, curitiba, couto_pereira, coritiba, fluminense,
	data(2026, 4, 4), horario(20, 30), 10, regular, 110).
partida(p099, salvador, arena_fonte_nova, bahia, palmeiras,
	data(2026, 4, 5), horario(19, 30), 10, regular, 120).
partida(p100, chapeco, arena_conda, chapecoense, vitoria,
	data(2026, 4, 5), horario(16, 0), 10, regular, 90).
partida(p101, rio_de_janeiro, maracana, fluminense, flamengo,
	data(2026, 4, 12), horario(18, 0), 11, classico, 155).
partida(p102, rio_de_janeiro, nilton_santos, botafogo, coritiba,
	data(2026, 4, 12), horario(16, 0), 11, regular, 130).
partida(p103, santos, vila_belmiro, santos, atletico_mg,
	data(2026, 4, 11), horario(20, 0), 11, regular, 125).
partida(p104, sao_paulo, neo_quimica_arena, corinthians, palmeiras,
	data(2026, 4, 12), horario(18, 30), 11, classico, 150).
partida(p105, mirassol, jose_m_c_maia, mirassol, bahia,
	data(2026, 4, 11), horario(18, 30), 11, regular, 95).
partida(p106, belo_horizonte, mineirao, cruzeiro, rb_bragantino,
	data(2026, 4, 12), horario(18, 30), 11, regular, 130).
partida(p107, porto_alegre, beira_rio, internacional, gremio,
	data(2026, 4, 11), horario(20, 30), 11, classico, 130).
partida(p108, curitiba, arena_da_baixada, athletico_pr, chapecoense,
	data(2026, 4, 12), horario(11, 0), 11, regular, 115).
partida(p109, salvador, barradao, vitoria, sao_paulo_fc,
	data(2026, 4, 11), horario(16, 30), 11, regular, 105).
partida(p110, belem, mangueirao, remo, vasco,
	data(2026, 4, 11), horario(16, 30), 11, regular, 100).
partida(p111, rio_de_janeiro, maracana, flamengo, bahia,
	data(2026, 4, 19), horario(19, 30), 12, regular, 155).
partida(p112, rio_de_janeiro, sao_januario, vasco, sao_paulo_fc,
	data(2026, 4, 18), horario(18, 30), 12, regular, 125).
partida(p113, santos, vila_belmiro, santos, fluminense,
	data(2026, 4, 19), horario(16, 0), 12, regular, 125).
partida(p114, sao_paulo, allianz_parque, palmeiras, athletico_pr,
	data(2026, 4, 19), horario(18, 30), 12, regular, 150).
partida(p115, braganca_paulista, cicero_s_marques, rb_bragantino, remo,
	data(2026, 4, 19), horario(18, 30), 12, regular, 105).
partida(p116, belo_horizonte, mineirao, cruzeiro, gremio,
	data(2026, 4, 18), horario(20, 30), 12, regular, 130).
partida(p117, porto_alegre, beira_rio, internacional, mirassol,
	data(2026, 4, 19), horario(11, 0), 12, regular, 130).
partida(p118, curitiba, couto_pereira, coritiba, atletico_mg,
	data(2026, 4, 19), horario(16, 0), 12, regular, 110).
partida(p119, salvador, barradao, vitoria, corinthians,
	data(2026, 4, 18), horario(20, 0), 12, regular, 105).
partida(p120, chapeco, arena_conda, chapecoense, botafogo,
	data(2026, 4, 18), horario(18, 30), 12, regular, 90).
partida(p121, rio_de_janeiro, maracana, fluminense, chapecoense,
	data(2026, 4, 26), horario(20, 30), 13, regular, 155).
partida(p122, brasilia, mane_garrincha, botafogo, internacional,
	data(2026, 4, 25), horario(18, 30), 13, regular, 135).
partida(p123, campinas, brinco_de_ouro, sao_paulo_fc, mirassol,
	data(2026, 4, 25), horario(21, 0), 13, regular, 110).
partida(p124, sao_paulo, neo_quimica_arena, corinthians, vasco,
	data(2026, 4, 26), horario(16, 0), 13, regular, 150).
partida(p125, braganca_paulista, cicero_s_marques, rb_bragantino, palmeiras,
	data(2026, 4, 26), horario(18, 30), 13, regular, 105).
partida(p126, belo_horizonte, arena_mrv, atletico_mg, flamengo,
	data(2026, 4, 26), horario(20, 30), 13, regular, 125).
partida(p127, porto_alegre, arena_do_gremio, gremio, coritiba,
	data(2026, 4, 26), horario(16, 0), 13, regular, 130).
partida(p128, curitiba, arena_da_baixada, athletico_pr, vitoria,
	data(2026, 4, 26), horario(18, 30), 13, regular, 115).
partida(p129, salvador, arena_fonte_nova, bahia, santos,
	data(2026, 4, 25), horario(18, 30), 13, regular, 120).
partida(p130, belem, baenao, remo, cruzeiro,
	data(2026, 4, 25), horario(18, 30), 13, regular, 95).
partida(p131, rio_de_janeiro, maracana, flamengo, vasco,
	data(2026, 5, 3), horario(16, 0), 14, classico, 155).
partida(p132, rio_de_janeiro, nilton_santos, botafogo, remo,
	data(2026, 5, 2), horario(16, 0), 14, regular, 130).
partida(p133, braganca_paulista, cicero_s_marques, sao_paulo_fc, bahia,
	data(2026, 5, 3), horario(16, 0), 14, regular, 105).
partida(p134, sao_paulo, allianz_parque, palmeiras, santos,
	data(2026, 5, 2), horario(18, 30), 14, classico, 150).
partida(p135, mirassol, jose_m_c_maia, mirassol, corinthians,
	data(2026, 5, 3), horario(20, 30), 14, regular, 95).
partida(p136, belo_horizonte, mineirao, cruzeiro, atletico_mg,
	data(2026, 5, 2), horario(21, 0), 14, classico, 130).
partida(p137, porto_alegre, beira_rio, internacional, fluminense,
	data(2026, 5, 3), horario(18, 30), 14, regular, 130).
partida(p138, curitiba, arena_da_baixada, athletico_pr, gremio,
	data(2026, 5, 2), horario(20, 30), 14, regular, 115).
partida(p139, salvador, barradao, vitoria, coritiba,
	data(2026, 5, 2), horario(18, 30), 14, regular, 105).
partida(p140, chapeco, arena_conda, chapecoense, rb_bragantino,
	data(2026, 5, 3), horario(18, 30), 14, regular, 90).
partida(p141, rio_de_janeiro, maracana, fluminense, vitoria,
	data(2026, 5, 9), horario(18, 0), 15, regular, 155).
partida(p142, rio_de_janeiro, sao_januario, vasco, athletico_pr,
	data(2026, 5, 10), horario(20, 30), 15, regular, 125).
partida(p143, santos, vila_belmiro, santos, rb_bragantino,
	data(2026, 5, 10), horario(18, 30), 15, regular, 125).
partida(p144, sao_paulo, neo_quimica_arena, corinthians, sao_paulo_fc,
	data(2026, 5, 10), horario(18, 30), 15, classico, 150).
partida(p145, mirassol, jose_m_c_maia, mirassol, chapecoense,
	data(2026, 5, 10), horario(18, 30), 15, regular, 95).
partida(p146, belo_horizonte, arena_mrv, atletico_mg, botafogo,
	data(2026, 5, 10), horario(16, 0), 15, regular, 125).
partida(p147, porto_alegre, arena_do_gremio, gremio, flamengo,
	data(2026, 5, 10), horario(19, 30), 15, regular, 130).
partida(p148, curitiba, couto_pereira, coritiba, internacional,
	data(2026, 5, 9), horario(16, 0), 15, regular, 110).
partida(p149, salvador, arena_fonte_nova, bahia, cruzeiro,
	data(2026, 5, 9), horario(21, 0), 15, regular, 120).
partida(p150, belem, mangueirao, remo, palmeiras,
	data(2026, 5, 10), horario(16, 0), 15, regular, 100).
partida(p151, rio_de_janeiro, maracana, fluminense, sao_paulo_fc,
	data(2026, 5, 16), horario(19, 0), 16, regular, 155).
partida(p152, rio_de_janeiro, nilton_santos, botafogo, corinthians,
	data(2026, 5, 17), horario(16, 0), 16, regular, 130).
partida(p153, sao_paulo, neo_quimica_arena, santos, coritiba,
	data(2026, 5, 17), horario(11, 0), 16, regular, 150).
partida(p154, sao_paulo, arena_barueri, palmeiras, cruzeiro,
	data(2026, 5, 16), horario(21, 0), 16, regular, 130).
partida(p155, braganca_paulista, cicero_s_marques, rb_bragantino, vitoria,
	data(2026, 5, 17), horario(18, 30), 16, regular, 105).
partida(p156, belo_horizonte, arena_mrv, atletico_mg, mirassol,
	data(2026, 5, 16), horario(18, 30), 16, regular, 125).
partida(p157, porto_alegre, beira_rio, internacional, vasco,
	data(2026, 5, 16), horario(18, 30), 16, regular, 130).
partida(p158, curitiba, arena_da_baixada, athletico_pr, flamengo,
	data(2026, 5, 17), horario(19, 30), 16, regular, 115).
partida(p159, salvador, arena_fonte_nova, bahia, gremio,
	data(2026, 5, 17), horario(16, 0), 16, regular, 120).
partida(p160, chapeco, arena_conda, chapecoense, remo,
	data(2026, 5, 17), horario(18, 30), 16, regular, 90).
partida(p161, rio_de_janeiro, maracana, flamengo, palmeiras,
	data(2026, 5, 23), horario(21, 0), 17, regular, 155).
partida(p162, rio_de_janeiro, sao_januario, vasco, rb_bragantino,
	data(2026, 5, 24), horario(20, 30), 17, regular, 125).
partida(p163, sao_paulo, morumbis, sao_paulo_fc, botafogo,
	data(2026, 5, 23), horario(17, 0), 17, regular, 145).
partida(p164, sao_paulo, neo_quimica_arena, corinthians, atletico_mg,
	data(2026, 5, 24), horario(18, 30), 17, regular, 150).
partida(p165, mirassol, jose_m_c_maia, mirassol, fluminense,
	data(2026, 5, 23), horario(19, 0), 17, regular, 95).
partida(p166, belo_horizonte, mineirao, cruzeiro, chapecoense,
	data(2026, 5, 24), horario(16, 0), 17, regular, 130).
partida(p167, porto_alegre, arena_do_gremio, gremio, santos,
	data(2026, 5, 23), horario(19, 0), 17, regular, 130).
partida(p168, curitiba, couto_pereira, coritiba, bahia,
	data(2026, 5, 25), horario(20, 0), 17, regular, 110).
partida(p169, salvador, barradao, vitoria, internacional,
	data(2026, 5, 23), horario(17, 0), 17, regular, 105).
partida(p170, belem, mangueirao, remo, athletico_pr,
	data(2026, 5, 24), horario(16, 0), 17, regular, 100).
partida(p171, rio_de_janeiro, maracana, flamengo, coritiba,
	data(2026, 5, 30), horario(16, 0), 18, regular, 155).
partida(p172, rio_de_janeiro, sao_januario, vasco, atletico_mg,
	data(2026, 5, 31), horario(16, 0), 18, regular, 125).
partida(p173, santos, vila_belmiro, santos, vitoria,
	data(2026, 5, 30), horario(20, 0), 18, regular, 125).
partida(p174, sao_paulo, allianz_parque, palmeiras, chapecoense,
	data(2026, 5, 31), horario(16, 0), 18, regular, 150).
partida(p175, braganca_paulista, cicero_s_marques, rb_bragantino, internacional,
	data(2026, 5, 31), horario(11, 0), 18, regular, 105).
partida(p176, belo_horizonte, mineirao, cruzeiro, fluminense,
	data(2026, 5, 31), horario(20, 30), 18, regular, 130).
partida(p177, porto_alegre, arena_do_gremio, gremio, corinthians,
	data(2026, 5, 30), horario(17, 30), 18, regular, 130).
partida(p178, curitiba, arena_da_baixada, athletico_pr, mirassol,
	data(2026, 5, 30), horario(16, 0), 18, regular, 115).
partida(p179, salvador, arena_fonte_nova, bahia, botafogo,
	data(2026, 5, 30), horario(17, 30), 18, regular, 120).
partida(p180, belem, mangueirao, remo, sao_paulo_fc,
	data(2026, 5, 31), horario(20, 30), 18, regular, 100).
partida(p181, rio_de_janeiro, maracana, fluminense, rb_bragantino,
	data(2026, 7, 17), horario(20, 0), 19, regular, 155).
partida(p182, rio_de_janeiro, nilton_santos, botafogo, santos,
	data(2026, 7, 16), horario(19, 30), 19, regular, 130).
partida(p183, braganca_paulista, cicero_s_marques, sao_paulo_fc, athletico_pr,
	data(2026, 7, 22), horario(21, 30), 19, regular, 105).
partida(p184, sao_paulo, neo_quimica_arena, corinthians, remo,
	data(2026, 7, 23), horario(19, 30), 19, regular, 150).
partida(p185, mirassol, jose_m_c_maia, mirassol, gremio,
	data(2026, 7, 17), horario(20, 0), 19, regular, 95).
partida(p186, belo_horizonte, arena_mrv, atletico_mg, bahia,
	data(2026, 7, 21), horario(19, 30), 19, regular, 125).
partida(p187, porto_alegre, beira_rio, internacional, cruzeiro,
	data(2026, 7, 22), horario(21, 30), 19, regular, 130).
partida(p188, curitiba, couto_pereira, coritiba, palmeiras,
	data(2026, 7, 22), horario(19, 30), 19, regular, 110).
partida(p189, salvador, barradao, vitoria, vasco,
	data(2026, 7, 16), horario(19, 30), 19, regular, 105).
partida(p190, chapeco, arena_conda, chapecoense, flamengo,
	data(2026, 7, 22), horario(21, 30), 19, regular, 90).
partida(p191, rio_de_janeiro, maracana, flamengo, sao_paulo_fc,
	data(2026, 7, 26), horario(18, 30), 20, regular, 155).
partida(p192, rio_de_janeiro, sao_januario, vasco, mirassol,
	data(2026, 7, 25), horario(20, 30), 20, regular, 125).
partida(p193, santos, vila_belmiro, santos, chapecoense,
	data(2026, 7, 25), horario(18, 30), 20, regular, 125).
partida(p194, sao_paulo, nubank_parque, palmeiras, atletico_mg,
	data(2026, 7, 26), horario(19, 30), 20, regular, 150).
partida(p195, braganca_paulista, cicero_s_marques, rb_bragantino, coritiba,
	data(2026, 7, 26), horario(18, 30), 20, regular, 105).
partida(p196, belo_horizonte, mineirao, cruzeiro, botafogo,
	data(2026, 7, 26), horario(16, 0), 20, regular, 130).
partida(p197, porto_alegre, arena_do_gremio, gremio, fluminense,
	data(2026, 7, 26), horario(18, 30), 20, regular, 130).
partida(p198, curitiba, arena_da_baixada, athletico_pr, internacional,
	data(2026, 7, 25), horario(18, 30), 20, regular, 115).
partida(p199, salvador, arena_fonte_nova, bahia, corinthians,
	data(2026, 7, 26), horario(16, 0), 20, regular, 120).
partida(p200, belem, mangueirao, remo, vitoria,
	data(2026, 7, 26), horario(19, 30), 20, regular, 100).
partida(p201, rio_de_janeiro, maracana, fluminense, bahia,
	data(2026, 7, 29), horario(21, 30), 21, regular, 155).
partida(p202, rio_de_janeiro, nilton_santos, botafogo, gremio,
	data(2026, 9, 16), horario(19, 30), 21, regular, 130).
partida(p203, sao_paulo, morumbis, sao_paulo_fc, santos,
	data(2026, 10, 2), horario(20, 0), 21, classico, 145).
partida(p204, sao_paulo, neo_quimica_arena, corinthians, athletico_pr,
	data(2026, 7, 30), horario(19, 30), 21, regular, 150).
partida(p205, mirassol, jose_m_c_maia, mirassol, remo,
	data(2026, 7, 29), horario(19, 30), 21, regular, 95).
partida(p206, belo_horizonte, arena_mrv, atletico_mg, rb_bragantino,
	data(2026, 10, 3), horario(18, 30), 21, regular, 125).
partida(p207, porto_alegre, beira_rio, internacional, flamengo,
	data(2026, 7, 29), horario(19, 30), 21, regular, 130).
partida(p208, curitiba, couto_pereira, coritiba, cruzeiro,
	data(2026, 7, 30), horario(21, 30), 21, regular, 110).
partida(p209, salvador, barradao, vitoria, palmeiras,
	data(2026, 7, 29), horario(21, 30), 21, regular, 105).
partida(p210, chapeco, arena_conda, chapecoense, vasco,
	data(2026, 11, 14), horario(20, 30), 21, regular, 90).
partida(p211, rio_de_janeiro, maracana, flamengo, vitoria,
	data(2026, 8, 9), horario(19, 30), 22, regular, 155).
partida(p212, rio_de_janeiro, nilton_santos, botafogo, fluminense,
	data(2026, 8, 8), horario(21, 0), 22, classico, 130).
partida(p213, santos, vila_belmiro, santos, athletico_pr,
	data(2026, 8, 9), horario(18, 30), 22, regular, 125).
partida(p214, sao_paulo, nubank_parque, palmeiras, internacional,
	data(2026, 8, 9), horario(16, 0), 22, regular, 150).
partida(p215, braganca_paulista, cicero_s_marques, rb_bragantino, corinthians,
	data(2026, 8, 9), horario(18, 30), 22, regular, 105).
partida(p216, belo_horizonte, mineirao, cruzeiro, mirassol,
	data(2026, 8, 9), horario(11, 0), 22, regular, 130).
partida(p217, porto_alegre, arena_do_gremio, gremio, sao_paulo_fc,
	data(2026, 8, 8), horario(16, 0), 22, regular, 130).
partida(p218, curitiba, couto_pereira, coritiba, chapecoense,
	data(2026, 8, 8), horario(20, 30), 22, regular, 110).
partida(p219, salvador, arena_fonte_nova, bahia, vasco,
	data(2026, 8, 9), horario(16, 0), 22, regular, 120).
partida(p220, belem, mangueirao, remo, atletico_mg,
	data(2026, 8, 8), horario(18, 30), 22, regular, 100).
partida(p221, rio_de_janeiro, maracana, fluminense, palmeiras,
	data(2026, 8, 15), horario(16, 30), 23, regular, 155).
partida(p222, rio_de_janeiro, sao_januario, vasco, santos,
	data(2026, 8, 16), horario(16, 0), 23, regular, 125).
partida(p223, sao_paulo, morumbis, sao_paulo_fc, coritiba,
	data(2026, 8, 15), horario(21, 0), 23, regular, 145).
partida(p224, sao_paulo, neo_quimica_arena, corinthians, cruzeiro,
	data(2026, 8, 16), horario(19, 30), 23, regular, 150).
partida(p225, mirassol, jose_m_c_maia, mirassol, flamengo,
	data(2026, 8, 16), horario(18, 30), 23, regular, 95).
partida(p226, belo_horizonte, arena_mrv, atletico_mg, gremio,
	data(2026, 8, 16), horario(16, 0), 23, regular, 125).
partida(p227, porto_alegre, beira_rio, internacional, remo,
	data(2026, 8, 17), horario(20, 0), 23, regular, 130).
partida(p228, curitiba, arena_da_baixada, athletico_pr, rb_bragantino,
	data(2026, 8, 15), horario(18, 30), 23, regular, 115).
partida(p229, salvador, barradao, vitoria, botafogo,
	data(2026, 8, 16), horario(18, 30), 23, regular, 105).
partida(p230, chapeco, arena_conda, chapecoense, bahia,
	data(2026, 8, 16), horario(11, 0), 23, regular, 90).
partida(p231, rio_de_janeiro, maracana, fluminense, remo,
	data(2026, 8, 22), horario(16, 0), 24, regular, 155).
partida(p232, rio_de_janeiro, nilton_santos, botafogo, athletico_pr,
	data(2026, 8, 24), horario(20, 0), 24, regular, 130).
partida(p233, santos, vila_belmiro, santos, mirassol,
	data(2026, 8, 23), horario(18, 30), 24, regular, 125).
partida(p234, sao_paulo, nubank_parque, palmeiras, vasco,
	data(2026, 8, 23), horario(16, 0), 24, regular, 150).
partida(p235, braganca_paulista, cicero_s_marques, rb_bragantino, gremio,
	data(2026, 8, 23), horario(16, 0), 24, regular, 105).
partida(p236, belo_horizonte, mineirao, cruzeiro, flamengo,
	data(2026, 8, 22), horario(20, 30), 24, regular, 130).
partida(p237, porto_alegre, beira_rio, internacional, atletico_mg,
	data(2026, 8, 22), horario(18, 30), 24, regular, 130).
partida(p238, curitiba, couto_pereira, coritiba, corinthians,
	data(2026, 8, 23), horario(19, 30), 24, regular, 110).
partida(p239, salvador, barradao, vitoria, bahia,
	data(2026, 8, 23), horario(16, 0), 24, classico, 105).
partida(p240, chapeco, arena_conda, chapecoense, sao_paulo_fc,
	data(2026, 8, 23), horario(18, 30), 24, regular, 90).
partida(p241, rio_de_janeiro, maracana, flamengo, botafogo,
	data(2026, 8, 30), horario(16, 0), 25, classico, 155).
partida(p242, rio_de_janeiro, sao_januario, vasco, cruzeiro,
	data(2026, 8, 29), horario(21, 20), 25, regular, 125).
partida(p243, sao_paulo, morumbis, sao_paulo_fc, rb_bragantino,
	data(2026, 8, 29), horario(20, 0), 25, regular, 145).
partida(p244, sao_paulo, neo_quimica_arena, corinthians, santos,
	data(2026, 8, 30), horario(16, 0), 25, classico, 150).
partida(p245, mirassol, jose_m_c_maia, mirassol, palmeiras,
	data(2026, 8, 30), horario(18, 30), 25, regular, 95).
partida(p246, belo_horizonte, arena_mrv, atletico_mg, vitoria,
	data(2026, 8, 29), horario(18, 30), 25, regular, 125).
partida(p247, porto_alegre, arena_do_gremio, gremio, chapecoense,
	data(2026, 8, 30), horario(18, 30), 25, regular, 130).
partida(p248, curitiba, arena_da_baixada, athletico_pr, fluminense,
	data(2026, 8, 30), horario(11, 0), 25, regular, 115).
partida(p249, salvador, arena_fonte_nova, bahia, internacional,
	data(2026, 8, 30), horario(19, 30), 25, regular, 120).
partida(p250, belem, mangueirao, remo, coritiba,
	data(2026, 8, 31), horario(20, 0), 25, regular, 100).
partida(p251, rio_de_janeiro, maracana, fluminense, vasco,
	data(2026, 9, 5), horario(21, 0), 26, classico, 155).
partida(p252, rio_de_janeiro, nilton_santos, botafogo, palmeiras,
	data(2026, 9, 6), horario(18, 30), 26, regular, 130).
partida(p253, sao_paulo, morumbis, sao_paulo_fc, atletico_mg,
	data(2026, 9, 5), horario(18, 30), 26, regular, 145).
partida(p254, sao_paulo, neo_quimica_arena, corinthians, chapecoense,
	data(2026, 9, 6), horario(19, 30), 26, regular, 150).
partida(p255, braganca_paulista, cicero_s_marques, rb_bragantino, bahia,
	data(2026, 9, 5), horario(16, 0), 26, regular, 105).
partida(p256, belo_horizonte, mineirao, cruzeiro, athletico_pr,
	data(2026, 9, 6), horario(16, 0), 26, regular, 130).
partida(p257, porto_alegre, beira_rio, internacional, santos,
	data(2026, 9, 6), horario(16, 0), 26, regular, 130).
partida(p258, curitiba, couto_pereira, coritiba, mirassol,
	data(2026, 9, 6), horario(11, 0), 26, regular, 110).
partida(p259, salvador, barradao, vitoria, gremio,
	data(2026, 9, 7), horario(20, 0), 26, regular, 105).
partida(p260, belem, mangueirao, remo, flamengo,
	data(2026, 9, 6), horario(16, 0), 26, regular, 100).
partida(p261, rio_de_janeiro, maracana, flamengo, corinthians,
	data(2026, 9, 13), horario(17, 30), 27, regular, 155).
partida(p262, rio_de_janeiro, nilton_santos, botafogo, rb_bragantino,
	data(2026, 9, 12), horario(20, 30), 27, regular, 130).
partida(p263, santos, vila_belmiro, santos, cruzeiro,
	data(2026, 9, 12), horario(21, 0), 27, regular, 125).
partida(p264, sao_paulo, nubank_parque, palmeiras, sao_paulo_fc,
	data(2026, 9, 12), horario(18, 30), 27, classico, 150).
partida(p265, mirassol, jose_m_c_maia, mirassol, vitoria,
	data(2026, 9, 13), horario(16, 0), 27, regular, 95).
partida(p266, belo_horizonte, arena_mrv, atletico_mg, fluminense,
	data(2026, 9, 12), horario(16, 0), 27, regular, 125).
partida(p267, porto_alegre, arena_do_gremio, gremio, vasco,
	data(2026, 9, 12), horario(16, 0), 27, regular, 130).
partida(p268, curitiba, couto_pereira, coritiba, athletico_pr,
	data(2026, 9, 11), horario(21, 0), 27, classico, 110).
partida(p269, salvador, arena_fonte_nova, bahia, remo,
	data(2026, 9, 14), horario(20, 0), 27, regular, 120).
partida(p270, chapeco, arena_conda, chapecoense, internacional,
	data(2026, 9, 12), horario(17, 0), 27, regular, 90).
partida(p271, rio_de_janeiro, maracana, flamengo, rb_bragantino,
	data(2026, 9, 20), horario(18, 30), 28, regular, 155).
partida(p272, rio_de_janeiro, sao_januario, vasco, coritiba,
	data(2026, 9, 19), horario(20, 30), 28, regular, 125).
partida(p273, sao_paulo, morumbis, sao_paulo_fc, internacional,
	data(2026, 9, 19), horario(21, 0), 28, regular, 145).
partida(p274, sao_paulo, neo_quimica_arena, corinthians, fluminense,
	data(2026, 9, 20), horario(16, 0), 28, regular, 150).
partida(p275, mirassol, jose_m_c_maia, mirassol, botafogo,
	data(2026, 9, 19), horario(17, 0), 28, regular, 95).
partida(p276, belo_horizonte, arena_mrv, atletico_mg, chapecoense,
	data(2026, 9, 19), horario(16, 0), 28, regular, 125).
partida(p277, porto_alegre, arena_do_gremio, gremio, palmeiras,
	data(2026, 9, 20), horario(11, 0), 28, regular, 130).
partida(p278, curitiba, arena_da_baixada, athletico_pr, bahia,
	data(2026, 9, 20), horario(19, 30), 28, regular, 115).
partida(p279, salvador, barradao, vitoria, cruzeiro,
	data(2026, 9, 20), horario(16, 0), 28, regular, 105).
partida(p280, belem, mangueirao, remo, santos,
	data(2026, 9, 19), horario(18, 30), 28, regular, 100).
partida(p281, rio_de_janeiro, maracana, fluminense, coritiba,
	data(2026, 10, 8), horario(21, 30), 29, regular, 155).
partida(p282, rio_de_janeiro, nilton_santos, botafogo, vasco,
	data(2026, 10, 7), horario(20, 30), 29, classico, 130).
partida(p283, santos, vila_belmiro, santos, flamengo,
	data(2026, 10, 8), horario(19, 30), 29, regular, 125).
partida(p284, sao_paulo, nubank_parque, palmeiras, bahia,
	data(2026, 10, 8), horario(21, 30), 29, regular, 150).
partida(p285, braganca_paulista, cicero_s_marques, rb_bragantino, mirassol,
	data(2026, 10, 7), horario(19, 30), 29, regular, 105).
partida(p286, belo_horizonte, mineirao, cruzeiro, sao_paulo_fc,
	data(2026, 10, 7), horario(21, 30), 29, regular, 130).
partida(p287, porto_alegre, beira_rio, internacional, corinthians,
	data(2026, 10, 7), horario(19, 30), 29, regular, 130).
partida(p288, curitiba, arena_da_baixada, athletico_pr, atletico_mg,
	data(2026, 10, 8), horario(20, 0), 29, regular, 115).
partida(p289, salvador, barradao, vitoria, chapecoense,
	data(2026, 10, 7), horario(20, 0), 29, regular, 105).
partida(p290, belem, mangueirao, remo, gremio,
	data(2026, 10, 7), horario(19, 30), 29, regular, 100).
partida(p291, rio_de_janeiro, maracana, flamengo, fluminense,
	data(2026, 10, 11), horario(17, 30), 30, classico, 155).
partida(p292, rio_de_janeiro, sao_januario, vasco, remo,
	data(2026, 10, 10), horario(18, 0), 30, regular, 125).
partida(p293, sao_paulo, morumbis, sao_paulo_fc, vitoria,
	data(2026, 10, 10), horario(21, 0), 30, regular, 145).
partida(p294, sao_paulo, nubank_parque, palmeiras, corinthians,
	data(2026, 10, 11), horario(17, 30), 30, classico, 150).
partida(p295, braganca_paulista, cicero_s_marques, rb_bragantino, cruzeiro,
	data(2026, 10, 12), horario(21, 0), 30, regular, 105).
partida(p296, belo_horizonte, arena_mrv, atletico_mg, santos,
	data(2026, 10, 11), horario(16, 0), 30, regular, 125).
partida(p297, porto_alegre, arena_do_gremio, gremio, internacional,
	data(2026, 10, 11), horario(17, 30), 30, classico, 130).
partida(p298, curitiba, couto_pereira, coritiba, botafogo,
	data(2026, 10, 12), horario(16, 0), 30, regular, 110).
partida(p299, salvador, arena_fonte_nova, bahia, mirassol,
	data(2026, 10, 11), horario(19, 30), 30, regular, 120).
partida(p300, chapeco, arena_conda, chapecoense, athletico_pr,
	data(2026, 10, 12), horario(19, 30), 30, regular, 90).
partida(p301, rio_de_janeiro, maracana, fluminense, santos,
	data(2026, 10, 18), horario(16, 0), 31, regular, 155).
partida(p302, rio_de_janeiro, nilton_santos, botafogo, chapecoense,
	data(2026, 10, 17), horario(18, 0), 31, regular, 130).
partida(p303, sao_paulo, morumbis, sao_paulo_fc, vasco,
	data(2026, 10, 17), horario(21, 0), 31, regular, 145).
partida(p304, sao_paulo, neo_quimica_arena, corinthians, vitoria,
	data(2026, 10, 19), horario(20, 0), 31, regular, 150).
partida(p305, mirassol, jose_m_c_maia, mirassol, internacional,
	data(2026, 10, 16), horario(20, 0), 31, regular, 95).
partida(p306, belo_horizonte, arena_mrv, atletico_mg, coritiba,
	data(2026, 10, 17), horario(18, 30), 31, regular, 125).
partida(p307, porto_alegre, arena_do_gremio, gremio, cruzeiro,
	data(2026, 10, 18), horario(16, 0), 31, regular, 130).
partida(p308, curitiba, arena_da_baixada, athletico_pr, palmeiras,
	data(2026, 10, 17), horario(19, 30), 31, regular, 115).
partida(p309, salvador, arena_fonte_nova, bahia, flamengo,
	data(2026, 10, 18), horario(18, 30), 31, regular, 120).
partida(p310, belem, mangueirao, remo, rb_bragantino,
	data(2026, 10, 18), horario(19, 30), 31, regular, 100).
partida(p311, rio_de_janeiro, maracana, flamengo, atletico_mg,
	data(2026, 10, 26), horario(20, 0), 32, regular, 155).
partida(p312, rio_de_janeiro, sao_januario, vasco, corinthians,
	data(2026, 10, 24), horario(18, 30), 32, regular, 125).
partida(p313, santos, vila_belmiro, santos, bahia,
	data(2026, 10, 24), horario(21, 0), 32, regular, 125).
partida(p314, barueri, arena_barueri, palmeiras, rb_bragantino,
	data(2026, 10, 24), horario(18, 30), 32, regular, 130).
partida(p315, mirassol, jose_m_c_maia, mirassol, sao_paulo_fc,
	data(2026, 10, 24), horario(16, 30), 32, regular, 95).
partida(p316, belo_horizonte, mineirao, cruzeiro, remo,
	data(2026, 10, 23), horario(20, 0), 32, regular, 130).
partida(p317, porto_alegre, beira_rio, internacional, botafogo,
	data(2026, 10, 24), horario(16, 30), 32, regular, 130).
partida(p318, curitiba, couto_pereira, coritiba, gremio,
	data(2026, 10, 26), horario(19, 30), 32, regular, 110).
partida(p319, salvador, barradao, vitoria, athletico_pr,
	data(2026, 10, 24), horario(16, 30), 32, regular, 105).
partida(p320, chapeco, arena_conda, chapecoense, fluminense,
	data(2026, 10, 24), horario(19, 30), 32, regular, 90).
partida(p321, rio_de_janeiro, maracana, fluminense, internacional,
	data(2026, 10, 28), horario(19, 30), 33, regular, 155).
partida(p322, rio_de_janeiro, nilton_santos, vasco, flamengo,
	data(2026, 10, 29), horario(20, 0), 33, classico, 130).
partida(p323, santos, vila_belmiro, santos, palmeiras,
	data(2026, 10, 28), horario(19, 30), 33, classico, 125).
partida(p324, sao_paulo, neo_quimica_arena, corinthians, mirassol,
	data(2026, 10, 30), horario(20, 0), 33, regular, 150).
partida(p325, braganca_paulista, cicero_s_marques, rb_bragantino, chapecoense,
	data(2026, 10, 28), horario(19, 30), 33, regular, 105).
partida(p326, belo_horizonte, arena_mrv, atletico_mg, cruzeiro,
	data(2026, 10, 29), horario(19, 30), 33, classico, 125).
partida(p327, porto_alegre, arena_do_gremio, gremio, athletico_pr,
	data(2026, 10, 29), horario(21, 30), 33, regular, 130).
partida(p328, curitiba, couto_pereira, coritiba, vitoria,
	data(2026, 10, 31), horario(16, 0), 33, regular, 110).
partida(p329, salvador, arena_fonte_nova, bahia, sao_paulo_fc,
	data(2026, 10, 28), horario(21, 30), 33, regular, 120).
partida(p330, belem, mangueirao, remo, botafogo,
	data(2026, 10, 28), horario(21, 30), 33, regular, 100).
partida(p331, rio_de_janeiro, maracana, flamengo, gremio,
	data(2026, 11, 4), horario(19, 30), 34, regular, 155).
partida(p332, rio_de_janeiro, nilton_santos, botafogo, atletico_mg,
	data(2026, 11, 4), horario(21, 30), 34, regular, 130).
partida(p333, santos, vila_belmiro, sao_paulo_fc, corinthians,
	data(2026, 11, 4), horario(21, 30), 34, classico, 125).
partida(p334, sao_paulo, nubank_parque, palmeiras, remo,
	data(2026, 11, 5), horario(19, 30), 34, regular, 150).
partida(p335, braganca_paulista, cicero_s_marques, rb_bragantino, santos,
	data(2026, 11, 2), horario(20, 0), 34, regular, 105).
partida(p336, belo_horizonte, mineirao, cruzeiro, bahia,
	data(2026, 11, 5), horario(21, 30), 34, regular, 130).
partida(p337, porto_alegre, beira_rio, internacional, coritiba,
	data(2026, 11, 3), horario(21, 30), 34, regular, 130).
partida(p338, curitiba, arena_da_baixada, athletico_pr, vasco,
	data(2026, 11, 4), horario(19, 30), 34, regular, 115).
partida(p339, salvador, barradao, vitoria, fluminense,
	data(2026, 11, 6), horario(20, 0), 34, regular, 105).
partida(p340, chapeco, arena_conda, chapecoense, mirassol,
	data(2026, 11, 3), horario(19, 30), 34, regular, 90).
partida(p341, rio_de_janeiro, maracana, flamengo, athletico_pr,
	data(2026, 11, 18), horario(20, 30), 35, regular, 155).
partida(p342, rio_de_janeiro, sao_januario, vasco, internacional,
	data(2026, 11, 19), horario(19, 30), 35, regular, 125).
partida(p343, sao_paulo, morumbis, sao_paulo_fc, fluminense,
	data(2026, 11, 19), horario(21, 30), 35, regular, 145).
partida(p344, sao_paulo, neo_quimica_arena, corinthians, botafogo,
	data(2026, 11, 18), horario(21, 30), 35, regular, 150).
partida(p345, mirassol, jose_m_c_maia, mirassol, atletico_mg,
	data(2026, 11, 14), horario(18, 30), 35, regular, 95).
partida(p346, belo_horizonte, mineirao, cruzeiro, palmeiras,
	data(2026, 11, 18), horario(20, 30), 35, regular, 130).
partida(p347, porto_alegre, arena_do_gremio, gremio, bahia,
	data(2026, 11, 18), horario(21, 30), 35, regular, 130).
partida(p348, curitiba, couto_pereira, coritiba, santos,
	data(2026, 11, 18), horario(19, 30), 35, regular, 110).
partida(p349, salvador, barradao, vitoria, rb_bragantino,
	data(2026, 11, 19), horario(19, 30), 35, regular, 105).
partida(p350, belem, mangueirao, remo, chapecoense,
	data(2026, 11, 18), horario(20, 0), 35, regular, 100).
partida(p351, rio_de_janeiro, maracana, fluminense, mirassol,
	data(2026, 11, 22), horario(18, 30), 36, regular, 155).
partida(p352, rio_de_janeiro, nilton_santos, botafogo, sao_paulo_fc,
	data(2026, 11, 23), horario(20, 0), 36, regular, 130).
partida(p353, sao_paulo, morumbis, santos, gremio,
	data(2026, 11, 23), horario(21, 0), 36, regular, 145).
partida(p354, sao_paulo, nubank_parque, palmeiras, flamengo,
	data(2026, 11, 21), horario(16, 30), 36, regular, 150).
partida(p355, braganca_paulista, cicero_s_marques, rb_bragantino, vasco,
	data(2026, 11, 22), horario(19, 30), 36, regular, 105).
partida(p356, belo_horizonte, arena_mrv, atletico_mg, corinthians,
	data(2026, 11, 25), horario(20, 0), 36, regular, 125).
partida(p357, porto_alegre, beira_rio, internacional, vitoria,
	data(2026, 11, 23), horario(19, 30), 36, regular, 130).
partida(p358, curitiba, arena_da_baixada, athletico_pr, remo,
	data(2026, 11, 22), horario(16, 0), 36, regular, 115).
partida(p359, salvador, arena_fonte_nova, bahia, coritiba,
	data(2026, 11, 21), horario(17, 30), 36, regular, 120).
partida(p360, chapeco, arena_conda, chapecoense, cruzeiro,
	data(2026, 11, 21), horario(21, 0), 36, regular, 90).
partida(p361, rio_de_janeiro, maracana, fluminense, cruzeiro,
	data(2026, 11, 27), horario(20, 0), 37, regular, 155).
partida(p362, rio_de_janeiro, nilton_santos, botafogo, bahia,
	data(2026, 11, 28), horario(21, 0), 37, regular, 130).
partida(p363, sao_paulo, morumbis, sao_paulo_fc, remo,
	data(2026, 11, 26), horario(20, 0), 37, regular, 145).
partida(p364, sao_paulo, neo_quimica_arena, corinthians, gremio,
	data(2026, 11, 29), horario(18, 30), 37, regular, 150).
partida(p365, mirassol, jose_m_c_maia, mirassol, athletico_pr,
	data(2026, 11, 29), horario(18, 30), 37, regular, 95).
partida(p366, belo_horizonte, arena_mrv, atletico_mg, vasco,
	data(2026, 11, 29), horario(19, 30), 37, regular, 125).
partida(p367, porto_alegre, beira_rio, internacional, rb_bragantino,
	data(2026, 11, 29), horario(18, 30), 37, regular, 130).
partida(p368, curitiba, couto_pereira, coritiba, flamengo,
	data(2026, 11, 29), horario(16, 0), 37, regular, 110).
partida(p369, salvador, barradao, vitoria, santos,
	data(2026, 11, 29), horario(16, 0), 37, regular, 105).
partida(p370, chapeco, arena_conda, chapecoense, palmeiras,
	data(2026, 11, 24), horario(18, 0), 37, regular, 90).
partida(p371, rio_de_janeiro, maracana, flamengo, chapecoense,
	data(2026, 12, 2), horario(21, 30), 38, final, 155).
partida(p372, rio_de_janeiro, sao_januario, vasco, vitoria,
	data(2026, 12, 2), horario(21, 30), 38, final, 125).
partida(p373, santos, vila_belmiro, santos, botafogo,
	data(2026, 12, 2), horario(21, 30), 38, final, 125).
partida(p374, sao_paulo, nubank_parque, palmeiras, coritiba,
	data(2026, 12, 2), horario(21, 30), 38, final, 150).
partida(p375, braganca_paulista, cicero_s_marques, rb_bragantino, fluminense,
	data(2026, 12, 2), horario(21, 30), 38, final, 105).
partida(p376, belo_horizonte, mineirao, cruzeiro, internacional,
	data(2026, 12, 2), horario(21, 30), 38, final, 130).
partida(p377, porto_alegre, arena_do_gremio, gremio, mirassol,
	data(2026, 12, 2), horario(21, 30), 38, final, 130).
partida(p378, curitiba, arena_da_baixada, athletico_pr, sao_paulo_fc,
	data(2026, 12, 2), horario(21, 30), 38, final, 115).
partida(p379, salvador, arena_fonte_nova, bahia, atletico_mg,
	data(2026, 12, 2), horario(21, 30), 38, final, 120).
partida(p380, belem, mangueirao, remo, corinthians,
	data(2026, 12, 2), horario(21, 30), 38, final, 100).

% atracao_csv(Id, CidadeSede, UF, Municipio, ForaSede, Nome, CategoriaOrig,
%             Subcategoria, EstadioProximo, DistMinKm, TempoMin,
%             PrecoEntradaBrl, BairroRegiao).
atracao_csv(atr_001, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Cristo Redentor (Corcovado)', 'Pontos Turísticos', 'Monumento / Mirante',
	maracana, 8.5, 180, 122.50, 'Cosme Velho / Alto da Boa Vista').
atracao_csv(atr_002, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Bondinho Pão de Açúcar', 'Pontos Turísticos', 'Mirante / Cartão-Postal',
	maracana, 11.2, 150, 185.00, 'Urca').
atracao_csv(atr_003, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Museu do Amanhã', 'Cultura', 'Museu / Arquitetura',
	sao_januario, 5.8, 120, 30.00, 'Porto Maravilha / Centro').
atracao_csv(atr_004, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'AquaRio (Aquário Marinho do Rio)', 'Experiências', 'Aquário / Lazer',
	sao_januario, 4.6, 120, 150.00, 'Porto Maravilha').
atracao_csv(atr_005, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Real Gabinete Português de Leitura', 'Cultura', 'Arquitetura / Biblioteca Histórica',
	maracana, 6.0, 60, 0.00, 'Centro').
atracao_csv(atr_006, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Theatro Municipal do Rio de Janeiro', 'Cultura', 'Teatro / Arquitetura',
	maracana, 6.8, 90, 20.00, 'Cinelândia / Centro').
atracao_csv(atr_007, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Escadaria Selarón & Arcos da Lapa', 'Experiências', 'Vida Noturna / Cartão-Postal',
	maracana, 7.1, 90, 0.00, 'Lapa / Santa Teresa').
atracao_csv(atr_008, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Parque das Ruínas & Bairro de Santa Teresa', 'Cultura', 'Centro Cultural / Mirante',
	maracana, 7.6, 120, 0.00, 'Santa Teresa').
atracao_csv(atr_009, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Jardim Botânico do Rio de Janeiro', 'Natureza', 'Jardim / Parque',
	maracana, 11.5, 150, 73.00, 'Jardim Botânico').
atracao_csv(atr_010, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Parque Lage', 'Natureza', 'Parque / Arquitetura',
	maracana, 10.8, 90, 0.00, 'Jardim Botânico').
atracao_csv(atr_011, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Praia de Ipanema & Pedra do Arpoador', 'Natureza', 'Praia / Mirante',
	maracana, 13.8, 180, 0.00, 'Ipanema / Arpoador').
atracao_csv(atr_012, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Feira de São Cristóvão (Centro Luiz Gonzaga)', 'Gastronomia', 'Feira / Comida Típica / Vida Noturna',
	sao_januario, 1.6, 150, 10.00, 'São Cristóvão').
atracao_csv(atr_013, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Bar da Portuguesa', 'Gastronomia', 'Bar Tradicional / Petiscos',
	sao_januario, 7.8, 120, 0.00, 'Ramos').
atracao_csv(atr_014, rio_de_janeiro, 'RJ', 'Rio de Janeiro', nao,
	'Confeitaria Colombo', 'Gastronomia', 'Café Histórico / Arquitetura',
	maracana, 6.5, 90, 0.00, 'Centro').
atracao_csv(atr_015, sao_paulo, 'SP', 'São Paulo', nao,
	'Parque Ibirapuera', 'Natureza', 'Parque / Cartão-Postal',
	morumbis, 8.4, 180, 0.00, 'Ibirapuera / Vila Mariana').
atracao_csv(atr_016, sao_paulo, 'SP', 'São Paulo', nao,
	'MASP (Museu de Arte de São Paulo)', 'Cultura', 'Museu / Arquitetura',
	allianz_parque, 5.6, 120, 70.00, 'Avenida Paulista').
atracao_csv(atr_017, sao_paulo, 'SP', 'São Paulo', nao,
	'Japan House & Instituto Moreira Salles (IMS)', 'Cultura', 'Centro Cultural',
	allianz_parque, 6.4, 120, 0.00, 'Avenida Paulista').
atracao_csv(atr_018, sao_paulo, 'SP', 'São Paulo', nao,
	'Pinacoteca de São Paulo', 'Cultura', 'Museu / História',
	caninde, 2.8, 120, 30.00, 'Luz / Centro Histórico').
atracao_csv(atr_019, sao_paulo, 'SP', 'São Paulo', nao,
	'Museu da Língua Portuguesa', 'Cultura', 'Museu Interativo / Arquitetura',
	caninde, 2.9, 120, 24.00, 'Luz / Centro Histórico').
atracao_csv(atr_020, sao_paulo, 'SP', 'São Paulo', nao,
	'Mercado Municipal de São Paulo (Mercadão)', 'Gastronomia', 'Mercado / Comida Típica',
	caninde, 3.4, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_021, sao_paulo, 'SP', 'São Paulo', nao,
	'Farol Santander (Edifício Altino Arantes)', 'Pontos Turísticos', 'Mirante / Centro Cultural',
	caninde, 4.2, 90, 40.00, 'Centro Histórico').
atracao_csv(atr_022, sao_paulo, 'SP', 'São Paulo', nao,
	'Bairro da Liberdade & Feirinha da Liberdade', 'Experiências', 'Bairro Temático / Gastronomia / Feira',
	caninde, 5.5, 150, 0.00, 'Liberdade').
atracao_csv(atr_023, sao_paulo, 'SP', 'São Paulo', nao,
	'Beco do Batman & Vila Madalena', 'Experiências', 'Arte Urbana / Vida Noturna',
	allianz_parque, 4.5, 120, 0.00, 'Vila Madalena').
atracao_csv(atr_024, sao_paulo, 'SP', 'São Paulo', nao,
	'Museu do Futebol (Estádio do Pacaembu)', 'Cultura', 'Museu Temático',
	allianz_parque, 3.2, 120, 24.00, 'Pacaembu').
atracao_csv(atr_025, sao_paulo, 'SP', 'São Paulo', nao,
	'Pizzaria Speranza (Bixiga)', 'Gastronomia', 'Pizzaria Tradicional',
	caninde, 6.9, 120, 0.00, 'Bixiga / Bela Vista').
atracao_csv(atr_026, sao_paulo, 'SP', 'São Paulo', nao,
	'Bar do Luiz Fernandes', 'Gastronomia', 'Bar Tradicional / Petiscos',
	caninde, 6.2, 120, 0.00, 'Mandaqui / Santana').
atracao_csv(atr_027, sao_paulo, 'SP', 'São Paulo', nao,
	'Parque Villa-Lobos & Roda Rico', 'Natureza', 'Parque / Mirante',
	morumbis, 6.5, 150, 0.00, 'Alto de Pinheiros').
atracao_csv(atr_028, sao_paulo, 'SP', 'São Paulo', nao,
	'Parque do Carmo', 'Natureza', 'Parque',
	neo_quimica_arena, 4.2, 120, 0.00, 'Itaquera').
atracao_csv(atr_029, sao_paulo, 'SP', 'São Paulo', nao,
	'A Casa do Porco Bar', 'Gastronomia', 'Restaurante Tradicional / Contemporâneo',
	caninde, 4.9, 120, 0.00, 'República / Centro').
atracao_csv(atr_030, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Conjunto Moderno da Pampulha (Igreja São Francisco de Assis)', 'Pontos Turísticos', 'Arquitetura / Cartão-Postal',
	mineirao, 2.4, 120, 0.00, 'Pampulha').
atracao_csv(atr_031, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Museu de Arte da Pampulha (MAP) & Casa Kubitschek', 'Cultura', 'Museu / Arquitetura',
	mineirao, 3.8, 120, 0.00, 'Pampulha').
atracao_csv(atr_032, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Mercado Central de Belo Horizonte', 'Gastronomia', 'Mercado / Comida Típica',
	mineirao, 9.8, 150, 0.00, 'Centro').
atracao_csv(atr_033, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Circuito Liberdade (CCBB BH & Memorial Minas Gerais Vale)', 'Cultura', 'Centro Cultural / Museus',
	mineirao, 11.5, 180, 0.00, 'Savassi / Funcionários').
atracao_csv(atr_034, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Praça do Papa & Mirante do Mangabeiras', 'Pontos Turísticos', 'Mirante / Cartão-Postal',
	mineirao, 15.0, 90, 0.00, 'Mangabeiras').
atracao_csv(atr_035, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Parque Municipal Américo Renné Giannetti', 'Natureza', 'Parque',
	mineirao, 10.4, 90, 0.00, 'Centro').
atracao_csv(atr_036, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Parque das Mangabeiras Maurício Campos', 'Natureza', 'Parque / Trilhas',
	mineirao, 15.8, 150, 0.00, 'Mangabeiras').
atracao_csv(atr_037, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Bairro Santa Tereza & Bar do Orlando', 'Experiências', 'Bairro Boêmio / Vida Noturna',
	mineirao, 11.8, 150, 0.00, 'Santa Tereza').
atracao_csv(atr_038, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Xapuri Restaurante', 'Gastronomia', 'Comida Típica Mineira',
	mineirao, 5.5, 120, 0.00, 'Pampulha').
atracao_csv(atr_039, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Mercado Novo', 'Gastronomia', 'Mercado Criativo / Bares / Vida Noturna',
	mineirao, 9.9, 150, 0.00, 'Centro').
atracao_csv(atr_040, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Feira Hippie da Afonso Pena', 'Experiências', 'Feira / Artesanato',
	mineirao, 10.5, 120, 0.00, 'Centro').
atracao_csv(atr_041, belo_horizonte, 'MG', 'Belo Horizonte', nao,
	'Museu de Artes e Ofícios (MAO)', 'Cultura', 'Museu / História',
	mineirao, 10.2, 90, 0.00, 'Centro').
atracao_csv(atr_042, belo_horizonte, 'MG', 'Brumadinho', sim,
	'Instituto Inhotim (Cidade Vizinha - Brumadinho)', 'Cultura', 'Museu a Céu Aberto / Jardim Botânico',
	arena_mrv, 52.0, 360, 50.00, 'Brumadinho (Região Metropolitana)').
atracao_csv(atr_043, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Orla do Guaíba & Usina do Gasômetro', 'Pontos Turísticos', 'Cartão-Postal / Mirante',
	beira_rio, 4.2, 120, 0.00, 'Centro Histórico').
atracao_csv(atr_044, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Fundação Iberê Camargo', 'Cultura', 'Museu / Arquitetura',
	beira_rio, 1.8, 90, 0.00, 'Cristal').
atracao_csv(atr_045, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Parque Farroupilha (Redenção)', 'Natureza', 'Parque',
	beira_rio, 5.8, 120, 0.00, 'Farroupilha / Bom Fim').
atracao_csv(atr_046, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Casa de Cultura Mario Quintana', 'Cultura', 'Centro Cultural / História',
	beira_rio, 5.0, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_047, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Mercado Público de Porto Alegre', 'Gastronomia', 'Mercado / Comida Típica',
	beira_rio, 5.5, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_048, porto_alegre, 'RS', 'Porto Alegre', nao,
	'MARGS (Museu de Arte do Rio Grande do Sul)', 'Cultura', 'Museu / Arquitetura',
	beira_rio, 5.3, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_049, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Parque Moinhos de Vento (Parcão)', 'Natureza', 'Parque',
	beira_rio, 7.9, 90, 0.00, 'Moinhos de Vento').
atracao_csv(atr_050, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Churrascaria Barranco', 'Gastronomia', 'Churrascaria Tradicional',
	beira_rio, 8.2, 120, 0.00, 'Petrópolis').
atracao_csv(atr_051, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Bairro Cidade Baixa (Rua da República / Lima e Silva)', 'Experiências', 'Vida Noturna / Bares',
	beira_rio, 4.9, 150, 0.00, 'Cidade Baixa').
atracao_csv(atr_052, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Catedral Metropolitana & Praça da Matriz', 'Pontos Turísticos', 'Monumento / Arquitetura',
	beira_rio, 5.2, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_053, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Jardim Botânico de Porto Alegre', 'Natureza', 'Jardim / Natureza',
	beira_rio, 8.8, 90, 10.00, 'Jardim Botânico').
atracao_csv(atr_054, porto_alegre, 'RS', 'Porto Alegre', nao,
	'Chalé da Praça XV', 'Gastronomia', 'Restaurante Histórico / Bar',
	beira_rio, 5.4, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_055, curitiba, 'PR', 'Curitiba', nao,
	'Jardim Botânico de Curitiba', 'Pontos Turísticos', 'Cartão-Postal / Jardim',
	couto_pereira, 4.2, 90, 0.00, 'Jardim Botânico').
atracao_csv(atr_056, curitiba, 'PR', 'Curitiba', nao,
	'Museu Oscar Niemeyer (Museu do Olho)', 'Cultura', 'Museu / Arquitetura',
	couto_pereira, 2.1, 120, 36.00, 'Centro Cívico').
atracao_csv(atr_057, curitiba, 'PR', 'Curitiba', nao,
	'Ópera de Arame & Pedreira Paulo Leminski', 'Pontos Turísticos', 'Teatro / Arquitetura',
	couto_pereira, 5.8, 90, 15.00, 'Abranches').
atracao_csv(atr_058, curitiba, 'PR', 'Curitiba', nao,
	'Parque Tanguá', 'Natureza', 'Parque / Mirante',
	couto_pereira, 6.7, 90, 0.00, 'Taboão').
atracao_csv(atr_059, curitiba, 'PR', 'Curitiba', nao,
	'Parque Barigui', 'Natureza', 'Parque',
	arena_da_baixada, 5.4, 120, 0.00, 'Bigorrilho / Santo Inácio').
atracao_csv(atr_060, curitiba, 'PR', 'Curitiba', nao,
	'Largo da Ordem & Feirinha do Largo', 'Experiências', 'Centro Histórico / Feira',
	couto_pereira, 2.3, 120, 0.00, 'Centro Histórico / São Francisco').
atracao_csv(atr_061, curitiba, 'PR', 'Curitiba', nao,
	'Mercado Municipal de Curitiba', 'Gastronomia', 'Mercado / Comida Típica',
	couto_pereira, 2.4, 90, 0.00, 'Centro').
atracao_csv(atr_062, curitiba, 'PR', 'Curitiba', nao,
	'Restaurante Madalosso (Santa Felicidade)', 'Gastronomia', 'Restaurante Tradicional Italiano',
	arena_da_baixada, 8.6, 120, 0.00, 'Santa Felicidade').
atracao_csv(atr_063, curitiba, 'PR', 'Curitiba', nao,
	'Bar do Alemão (Largo da Ordem)', 'Gastronomia', 'Bar Tradicional',
	couto_pereira, 2.4, 120, 0.00, 'Centro Histórico').
atracao_csv(atr_064, curitiba, 'PR', 'Curitiba', nao,
	'Rua XV de Novembro (Rua das Flores)', 'Pontos Turísticos', 'Calçadão / Arquitetura',
	couto_pereira, 2.1, 60, 0.00, 'Centro').
atracao_csv(atr_065, curitiba, 'PR', 'Curitiba', nao,
	'Torre Panorâmica de Curitiba', 'Pontos Turísticos', 'Mirante',
	arena_da_baixada, 4.1, 60, 10.00, 'Mercês').
atracao_csv(atr_066, curitiba, 'PR', 'Curitiba', nao,
	'Bosque Alemão', 'Natureza', 'Parque / Cultura',
	couto_pereira, 4.9, 90, 0.00, 'Vista Alegre').
atracao_csv(atr_067, salvador, 'BA', 'Salvador', nao,
	'Pelourinho & Centro Histórico', 'Cultura', 'Arquitetura / História / Cartão-Postal',
	arena_fonte_nova, 1.6, 180, 0.00, 'Pelourinho / Centro Histórico').
atracao_csv(atr_068, salvador, 'BA', 'Salvador', nao,
	'Elevador Lacerda & Mercado Modelo', 'Pontos Turísticos', 'Monumento / Mercado / Mirante',
	arena_fonte_nova, 2.3, 120, 0.15, 'Comércio / Cidade Baixa').
atracao_csv(atr_069, salvador, 'BA', 'Salvador', nao,
	'Farol da Barra (Forte de Santo Antônio da Barra) & Praia do Porto da Barra', 'Pontos Turísticos', 'Cartão-Postal / Praia / Museu',
	arena_fonte_nova, 6.2, 150, 15.00, 'Barra').
atracao_csv(atr_070, salvador, 'BA', 'Salvador', nao,
	'Igreja e Convento de São Francisco', 'Cultura', 'Arquitetura Barroca / História',
	arena_fonte_nova, 1.5, 60, 10.00, 'Pelourinho').
atracao_csv(atr_071, salvador, 'BA', 'Salvador', nao,
	'Basílica Santuário Senhor do Bonfim', 'Cultura', 'Monumentos / Cultura Religiosa',
	arena_fonte_nova, 8.4, 90, 0.00, 'Cidade Baixa / Bonfim').
atracao_csv(atr_072, salvador, 'BA', 'Salvador', nao,
	'Dique do Tororó', 'Pontos Turísticos', 'Monumento / Parque',
	arena_fonte_nova, 0.4, 60, 0.00, 'Tororó / Nazaré').
atracao_csv(atr_073, salvador, 'BA', 'Salvador', nao,
	'Acarajé da Dinha & Bairro do Rio Vermelho', 'Gastronomia', 'Comida Típica / Vida Noturna',
	arena_fonte_nova, 6.8, 150, 0.00, 'Rio Vermelho').
atracao_csv(atr_074, salvador, 'BA', 'Salvador', nao,
	'Casa do Rio Vermelho (Memorial Jorge Amado e Zélia Gattai)', 'Cultura', 'Museu / Literatura',
	arena_fonte_nova, 7.1, 90, 20.00, 'Rio Vermelho').
atracao_csv(atr_075, salvador, 'BA', 'Salvador', nao,
	'MAM Bahia (Museu de Arte Moderna da Bahia) & Solar do Unhão', 'Cultura', 'Museu / Mirante',
	arena_fonte_nova, 3.5, 90, 0.00, 'Comércio / Av. Contorno').
atracao_csv(atr_076, salvador, 'BA', 'Salvador', nao,
	'Restaurante Casa de Tereza', 'Gastronomia', 'Restaurante Típico Baiano',
	arena_fonte_nova, 6.9, 120, 0.00, 'Rio Vermelho').
atracao_csv(atr_077, salvador, 'BA', 'Salvador', nao,
	'Praia de Itapuã & Lagoa do Abaeté', 'Natureza', 'Praia / Parque',
	barradao, 12.5, 150, 0.00, 'Itapuã').
atracao_csv(atr_078, salvador, 'BA', 'Salvador', nao,
	'Feira de São Joaquim', 'Experiências', 'Feira / Mercado Popular',
	arena_fonte_nova, 4.8, 90, 0.00, 'Calçada / Água de Meninos').
atracao_csv(atr_079, salvador, 'BA', 'Salvador', nao,
	'Sorveteria da Ribeira', 'Gastronomia', 'Sorveteria Histórica / Comida Típica',
	arena_fonte_nova, 9.8, 60, 0.00, 'Ribeira').
atracao_csv(atr_080, belem, 'PA', 'Belém', nao,
	'Mercado Ver-o-Peso', 'Pontos Turísticos', 'Mercado / Cartão-Postal / Gastronomia',
	baenao, 4.2, 150, 0.00, 'Cidade Velha / Campina').
atracao_csv(atr_081, belem, 'PA', 'Belém', nao,
	'Estação das Docas', 'Gastronomia', 'Complexo Gastronômico / Cultura / Mirante',
	baenao, 4.0, 150, 0.00, 'Campina').
atracao_csv(atr_082, belem, 'PA', 'Belém', nao,
	'Mangal das Garças', 'Natureza', 'Parque Ecológico / Mirante',
	baenao, 5.3, 120, 0.00, 'Cidade Velha').
atracao_csv(atr_083, belem, 'PA', 'Belém', nao,
	'Forte do Presépio & Complexo Feliz Lusitânia', 'Cultura', 'Monumento Histórico / Museu',
	baenao, 4.8, 120, 4.00, 'Cidade Velha').
atracao_csv(atr_084, belem, 'PA', 'Belém', nao,
	'Theatro da Paz', 'Cultura', 'Teatro / Arquitetura',
	baenao, 3.2, 60, 10.00, 'Praça da República / Campina').
atracao_csv(atr_085, belem, 'PA', 'Belém', nao,
	'Basílica Santuário de Nossa Senhora de Nazaré', 'Cultura', 'Arquitetura / Cultura Religiosa',
	baenao, 1.6, 60, 0.00, 'Nazaré').
atracao_csv(atr_086, belem, 'PA', 'Belém', nao,
	'Parque Estadual do Utinga Camillo Vianna', 'Natureza', 'Parque / Trilhas',
	baenao, 4.5, 150, 0.00, 'Curió-Utinga').
atracao_csv(atr_087, belem, 'PA', 'Belém', nao,
	'Ilha do Combu (Travessia de Barco)', 'Experiências', 'Gastronomia Ribeirinha / Natureza',
	baenao, 5.5, 240, 20.00, 'Condor / Ilha do Combu').
atracao_csv(atr_088, belem, 'PA', 'Belém', nao,
	'Museu Paraense Emílio Goeldi (Parque Zoobotânico)', 'Cultura', 'Museu / Parque Zoobotânico',
	baenao, 1.2, 90, 3.00, 'São Brás / Nazaré').
atracao_csv(atr_089, belem, 'PA', 'Belém', nao,
	'Restaurante Remanso do Bosque', 'Gastronomia', 'Restaurante Regional Amazônico',
	baenao, 2.8, 120, 0.00, 'Marco').
atracao_csv(atr_090, belem, 'PA', 'Belém', nao,
	'Sorveteria Cairu', 'Gastronomia', 'Sorveteria Tradicional',
	baenao, 1.8, 45, 0.00, 'Nazaré / Campina').
atracao_csv(atr_091, belem, 'PA', 'Belém', nao,
	'Bosque Rodrigues Alves - Jardim Botânico da Amazônia', 'Natureza', 'Jardim / Floresta Urbana',
	baenao, 2.5, 90, 2.00, 'Marco').
atracao_csv(atr_092, brasilia, 'DF', 'Brasília', nao,
	'Congresso Nacional & Praça dos Três Poderes', 'Pontos Turísticos', 'Arquitetura / Monumento / Cartão-Postal',
	mane_garrincha, 6.8, 120, 0.00, 'Eixo Monumental Leste').
atracao_csv(atr_093, brasilia, 'DF', 'Brasília', nao,
	'Catedral Metropolitana Nossa Senhora Aparecida', 'Cultura', 'Arquitetura / Monumento',
	mane_garrincha, 5.2, 60, 0.00, 'Esplanada dos Ministérios').
atracao_csv(atr_094, brasilia, 'DF', 'Brasília', nao,
	'Museu Nacional da República & Biblioteca Nacional', 'Cultura', 'Museu / Arquitetura',
	mane_garrincha, 4.8, 90, 0.00, 'Esplanada dos Ministérios').
atracao_csv(atr_095, brasilia, 'DF', 'Brasília', nao,
	'Torre de TV de Brasília & Feira da Torre', 'Pontos Turísticos', 'Mirante / Feira',
	mane_garrincha, 1.6, 120, 0.00, 'Eixo Monumental Central').
atracao_csv(atr_096, brasilia, 'DF', 'Brasília', nao,
	'Memorial JK', 'Cultura', 'Museu / História',
	mane_garrincha, 2.4, 90, 10.00, 'Eixo Monumental Oeste').
atracao_csv(atr_097, brasilia, 'DF', 'Brasília', nao,
	'Pontão do Lago Sul', 'Gastronomia', 'Orla / Restaurantes / Vida Noturna',
	mane_garrincha, 10.5, 150, 0.00, 'Lago Sul').
atracao_csv(atr_098, brasilia, 'DF', 'Brasília', nao,
	'Ponte Juscelino Kubitschek (Ponte JK)', 'Pontos Turísticos', 'Arquitetura / Cartão-Postal',
	mane_garrincha, 11.8, 45, 0.00, 'Lago Sul').
atracao_csv(atr_099, brasilia, 'DF', 'Brasília', nao,
	'Parque da Cidade Dona Sarah Kubitschek', 'Natureza', 'Parque',
	mane_garrincha, 1.5, 120, 0.00, 'Asa Sul').
atracao_csv(atr_100, brasilia, 'DF', 'Brasília', nao,
	'Santuário Dom Bosco', 'Cultura', 'Arquitetura / Vitrais',
	mane_garrincha, 4.2, 45, 0.00, 'Asa Sul').
atracao_csv(atr_101, brasilia, 'DF', 'Brasília', nao,
	'CCBB Brasília (Centro Cultural Banco do Brasil)', 'Cultura', 'Centro Cultural',
	mane_garrincha, 10.2, 120, 0.00, 'Setor de Clubes Sul').
atracao_csv(atr_102, brasilia, 'DF', 'Brasília', nao,
	'Superquadra Modelo 308 Sul & Igrejinha Nossa Senhora de Fátima', 'Experiências', 'Urbanismo / Arquitetura',
	mane_garrincha, 6.4, 60, 0.00, 'Asa Sul').
atracao_csv(atr_103, brasilia, 'DF', 'Brasília', nao,
	'Beirute Bar (109 Sul)', 'Gastronomia', 'Bar Tradicional',
	mane_garrincha, 6.5, 120, 0.00, 'Asa Sul').
atracao_csv(atr_104, santos, 'SP', 'Santos', nao,
	'Museu Pelé & Centro Histórico de Santos', 'Cultura', 'Museu / História',
	vila_belmiro, 3.4, 120, 18.00, 'Valongo / Centro Histórico').
atracao_csv(atr_105, santos, 'SP', 'Santos', nao,
	'Museu do Café (Bolsa Oficial de Café)', 'Cultura', 'Museu / Arquitetura / Cafeteria',
	vila_belmiro, 3.8, 90, 16.00, 'Centro Histórico').
atracao_csv(atr_106, santos, 'SP', 'Santos', nao,
	'Passeio de Bonde Turístico pelo Centro Histórico', 'Experiências', 'Passeio Histórico',
	vila_belmiro, 3.7, 45, 7.00, 'Centro Histórico').
atracao_csv(atr_107, santos, 'SP', 'Santos', nao,
	'Jardins da Orla de Santos (Praia do Gonzaga / Boqueirão)', 'Pontos Turísticos', 'Cartão-Postal / Praia / Jardim',
	vila_belmiro, 2.6, 120, 0.00, 'Gonzaga / Boqueirão').
atracao_csv(atr_108, santos, 'SP', 'Santos', nao,
	'Monte Serrat (Funicular & Mirante)', 'Pontos Turísticos', 'Mirante / Monumento',
	vila_belmiro, 3.2, 90, 60.00, 'Centro / Monte Serrat').
atracao_csv(atr_109, santos, 'SP', 'Santos', nao,
	'Aquário Municipal de Santos', 'Natureza', 'Aquário / Lazer',
	vila_belmiro, 5.8, 90, 10.00, 'Ponta da Praia').
atracao_csv(atr_110, santos, 'SP', 'Santos', nao,
	'Parque Roberto Mário Santini (Emissário Submarino)', 'Pontos Turísticos', 'Parque / Mirante / Arte',
	vila_belmiro, 2.4, 60, 0.00, 'José Menino').
atracao_csv(atr_111, santos, 'SP', 'Santos', nao,
	'Orquidário Municipal de Santos', 'Natureza', 'Parque / Jardim',
	vila_belmiro, 1.8, 90, 10.00, 'José Menino').
atracao_csv(atr_112, santos, 'SP', 'Santos', nao,
	'Bar do Toninho', 'Gastronomia', 'Bar Tradicional / Frutos do Mar',
	vila_belmiro, 3.9, 90, 0.00, 'Embaré').
atracao_csv(atr_113, santos, 'SP', 'Santos', nao,
	'Restaurante Café Carioca', 'Gastronomia', 'Restaurante Histórico',
	vila_belmiro, 3.7, 90, 0.00, 'Centro Histórico').
atracao_csv(atr_114, campinas, 'SP', 'Campinas', nao,
	'Parque Portugal (Lagoa do Taquaral)', 'Natureza', 'Parque / Cartão-Postal',
	brinco_de_ouro, 4.8, 150, 0.00, 'Taquaral').
atracao_csv(atr_115, campinas, 'SP', 'Campinas', nao,
	'Bosque dos Jequitibás', 'Natureza', 'Parque / Reserva Florestal',
	brinco_de_ouro, 1.6, 90, 0.00, 'Bosque / Cambuí').
atracao_csv(atr_116, campinas, 'SP', 'Campinas', nao,
	'Torre do Castelo', 'Pontos Turísticos', 'Mirante / Monumento',
	brinco_de_ouro, 5.5, 60, 0.00, 'Jardim Chapadão').
atracao_csv(atr_117, campinas, 'SP', 'Campinas', nao,
	'Passeio de Maria Fumaça (Viação Férrea Campinas-Jaguariúna)', 'Experiências', 'Trem Histórico / Turismo Rural',
	brinco_de_ouro, 9.2, 210, 140.00, 'Jardim Madalena / Anhumas').
atracao_csv(atr_118, campinas, 'SP', 'Campinas', nao,
	'Estação Cultura Prefeito Antônio da Costa Santos', 'Cultura', 'Centro Cultural / Arquitetura',
	brinco_de_ouro, 3.4, 60, 0.00, 'Centro').
atracao_csv(atr_119, campinas, 'SP', 'Campinas', nao,
	'Catedral Metropolitana de Campinas', 'Cultura', 'Arquitetura / História',
	brinco_de_ouro, 2.9, 45, 0.00, 'Centro').
atracao_csv(atr_120, campinas, 'SP', 'Campinas', nao,
	'Mercado Municipal de Campinas (Mercadão)', 'Gastronomia', 'Mercado / Comida Típica',
	brinco_de_ouro, 3.1, 60, 0.00, 'Centro').
atracao_csv(atr_121, campinas, 'SP', 'Campinas', nao,
	'Bairro Cambuí (Gastronomia & Vida Noturna)', 'Gastronomia', 'Bairro Gastronômico / Bares',
	brinco_de_ouro, 2.3, 150, 0.00, 'Cambuí').
atracao_csv(atr_122, campinas, 'SP', 'Campinas', nao,
	'Observatório Municipal de Campinas Jean Nicolini', 'Experiências', 'Astronomia / Mirante',
	brinco_de_ouro, 22.5, 120, 10.00, 'Joaquim Egídio').
atracao_csv(atr_123, campinas, 'SP', 'Campinas', nao,
	'Distrito de Joaquim Egídio & Restaurante Vila Paraíso', 'Gastronomia', 'Turismo Rural / Gastronomia',
	brinco_de_ouro, 14.5, 180, 0.00, 'Joaquim Egídio').
atracao_csv(atr_124, chapeco, 'SC', 'Chapecó', nao,
	'Monumento O Desbravador & Catedral Santo Antônio', 'Pontos Turísticos', 'Monumento / Cartão-Postal / Arquitetura',
	arena_conda, 1.4, 90, 0.00, 'Centro').
atracao_csv(atr_125, chapeco, 'SC', 'Chapecó', nao,
	'Ecoparque Chapecó', 'Natureza', 'Parque',
	arena_conda, 3.1, 90, 0.00, 'Passo dos Fortes').
atracao_csv(atr_126, chapeco, 'SC', 'Chapecó', nao,
	'Parque Belvedere (Colina Verde)', 'Pontos Turísticos', 'Mirante / Parque',
	arena_conda, 3.6, 60, 0.00, 'Colina Verde').
atracao_csv(atr_127, chapeco, 'SC', 'Chapecó', nao,
	'Museu de História e Arte de Chapecó (MHAC) & Galeria Municipal de Arte', 'Cultura', 'Museu / Centro Cultural',
	arena_conda, 1.5, 60, 0.00, 'Centro').
atracao_csv(atr_128, chapeco, 'SC', 'Chapecó', nao,
	'Trilha do Pitoco', 'Natureza', 'Cachoeiras / Trilha',
	arena_conda, 14.5, 180, 30.00, 'Zona Rural').
atracao_csv(atr_129, chapeco, 'SC', 'Chapecó', nao,
	'Rota do Goio-Ên & Mirante da Ferradura (Rio Uruguai)', 'Experiências', 'Mirante / Aventura / Gastronomia',
	arena_conda, 21.0, 180, 0.00, 'Goio-Ên (Divisa SC/RS)').
atracao_csv(atr_130, chapeco, 'SC', 'Chapecó', nao,
	'Cantina Galpão', 'Gastronomia', 'Restaurante Tradicional',
	arena_conda, 1.6, 90, 0.00, 'Centro').
atracao_csv(atr_131, chapeco, 'SC', 'Chapecó', nao,
	'Bellbrück Cervejaria Artesanal', 'Gastronomia', 'Cervejaria / Turismo Rural',
	arena_conda, 8.5, 120, 0.00, 'Colônia Bacia').
atracao_csv(atr_132, barueri, 'SP', 'Barueri', nao,
	'Parque Municipal Dom José', 'Natureza', 'Parque',
	arena_barueri, 1.8, 120, 0.00, 'Vila Porto / Jardim Barueri').
atracao_csv(atr_133, barueri, 'SP', 'Barueri', nao,
	'Museu da Bíblia (MuBi)', 'Cultura', 'Museu Temático',
	arena_barueri, 1.2, 90, 0.00, 'Vila Porto').
atracao_csv(atr_134, barueri, 'SP', 'Barueri', nao,
	'Parque Ecológico do Tietê - Núcleo Tamboré', 'Natureza', 'Parque / Trilhas',
	arena_barueri, 5.6, 120, 0.00, 'Tamboré / Alphaville').
atracao_csv(atr_135, barueri, 'SP', 'Barueri', nao,
	'Centro Comercial Alphaville & Calçadas Gastronômicas', 'Gastronomia', 'Polo Gastronômico / Compras',
	arena_barueri, 4.8, 120, 0.00, 'Alphaville').
atracao_csv(atr_136, barueri, 'SP', 'Santana de Parnaíba', sim,
	'Centro Histórico de Santana de Parnaíba (Cidade Vizinha)', 'Cultura', 'Arquitetura Colonial / História',
	arena_barueri, 10.5, 150, 0.00, 'Santana de Parnaíba (Cidade Satélite)').
atracao_csv(atr_137, barueri, 'SP', 'Santana de Parnaíba', sim,
	'Monumento aos Bandeirantes & Estrada dos Romeiros (Cidade Vizinha)', 'Pontos Turísticos', 'Monumento / Rota Cênica',
	arena_barueri, 11.2, 60, 0.00, 'Santana de Parnaíba (Cidade Satélite)').
atracao_csv(atr_138, barueri, 'SP', 'Osasco', sim,
	'Calçadão de Osasco & Parque Chico Mendes (Cidade Vizinha)', 'Experiências', 'Comércio Popular / Parque',
	arena_barueri, 13.5, 120, 0.00, 'Osasco (Cidade Satélite)').
atracao_csv(atr_139, barueri, 'SP', 'Barueri', nao,
	'La Tambouille / Pirandello Alphaville (Gastronomia)', 'Gastronomia', 'Restaurante Tradicional Italiano',
	arena_barueri, 4.9, 120, 0.00, 'Alphaville').
atracao_csv(atr_140, braganca_paulista, 'SP', 'Bragança Paulista', nao,
	'Lago do Taboão', 'Pontos Turísticos', 'Cartão-Postal / Parque Urbano',
	cicero_s_marques, 2.8, 120, 0.00, 'Taboão').
atracao_csv(atr_141, braganca_paulista, 'SP', 'Bragança Paulista', nao,
	'Mercado Municipal Waldemar de Toledo Funck (Casa da Linguiça)', 'Gastronomia', 'Mercado / Comida Típica',
	cicero_s_marques, 1.6, 90, 0.00, 'Centro').
atracao_csv(atr_142, braganca_paulista, 'SP', 'Bragança Paulista', nao,
	'Parque Luiz Gonzaga da Silva Leme (Jardim Público)', 'Natureza', 'Parque Histórico',
	cicero_s_marques, 1.8, 60, 0.00, 'Centro').
atracao_csv(atr_143, braganca_paulista, 'SP', 'Bragança Paulista', nao,
	'Museu Municipal Oswaldo Russomano & Praça Raul Leme', 'Cultura', 'Museu / Arquitetura',
	cicero_s_marques, 1.5, 60, 0.00, 'Centro').
atracao_csv(atr_144, braganca_paulista, 'SP', 'Bragança Paulista', nao,
	'Bosque das Araucárias & Parque Natural Municipal Petronilla', 'Natureza', 'Reserva Florestal / Trilhas',
	cicero_s_marques, 3.5, 90, 0.00, 'Taboão').
atracao_csv(atr_145, braganca_paulista, 'SP', 'Bragança Paulista', nao,
	'Rosário Linguiçaria / Bar do Rosário', 'Gastronomia', 'Restaurante Típico',
	cicero_s_marques, 1.9, 90, 0.00, 'Centro').
atracao_csv(atr_146, braganca_paulista, 'SP', 'Atibaia', sim,
	'Monumento Natural Estadual da Pedra Grande (Cidade Vizinha - Atibaia)', 'Pontos Turísticos', 'Mirante / Trilhas / Voo Livre',
	cicero_s_marques, 24.5, 180, 0.00, 'Atibaia (Cidade Vizinha)').
atracao_csv(atr_147, braganca_paulista, 'SP', 'Atibaia', sim,
	'Parque Edmundo Zanoni & Teleférico / Lago do Major (Cidade Vizinha - Atibaia)', 'Natureza', 'Parque / Lazer',
	cicero_s_marques, 21.0, 150, 0.00, 'Atibaia (Cidade Vizinha)').
atracao_csv(atr_148, mirassol, 'SP', 'Mirassol', nao,
	'Parque Natural Municipal da Grota de Mirassol', 'Natureza', 'Parque Ecológico / Trilhas',
	jose_m_c_maia, 2.9, 90, 0.00, 'Setor Sul').
atracao_csv(atr_149, mirassol, 'SP', 'Mirassol', nao,
	'Museu Municipal Jezualdo D\'Oliveira', 'Cultura', 'Museu Histórico',
	jose_m_c_maia, 1.3, 60, 0.00, 'Centro').
atracao_csv(atr_150, mirassol, 'SP', 'Mirassol', nao,
	'Praça Dr. Anísio José Moreira & Igreja Matriz de São Pedro', 'Pontos Turísticos', 'Cartão-Postal / Arquitetura',
	jose_m_c_maia, 1.1, 60, 0.00, 'Centro').
atracao_csv(atr_151, mirassol, 'SP', 'Mirassol', nao,
	'Estância Turística Rural / Pesqueiros de Mirassol', 'Gastronomia', 'Turismo Rural / Comida Caipira',
	jose_m_c_maia, 6.5, 150, 0.00, 'Zona Rural de Mirassol').
atracao_csv(atr_152, mirassol, 'SP', 'São José do Rio Preto', sim,
	'Parque da Represa Municipal (Cidade Vizinha - São José do Rio Preto)', 'Pontos Turísticos', 'Cartão-Postal / Parque',
	jose_m_c_maia, 15.5, 120, 0.00, 'São José do Rio Preto (Cidade Vizinha)').
atracao_csv(atr_153, mirassol, 'SP', 'São José do Rio Preto', sim,
	'Mercado Municipal de São José do Rio Preto (Mercadão) (Cidade Vizinha)', 'Gastronomia', 'Mercado / Comida Típica',
	jose_m_c_maia, 14.2, 90, 0.00, 'São José do Rio Preto (Cidade Vizinha)').
atracao_csv(atr_154, mirassol, 'SP', 'São José do Rio Preto', sim,
	'Museu de Arte Primitiva de Assis Chateaubriand (MAP) (Cidade Vizinha)', 'Cultura', 'Museu',
	jose_m_c_maia, 14.0, 60, 0.00, 'São José do Rio Preto (Cidade Vizinha)').
atracao_csv(atr_155, mirassol, 'SP', 'São José do Rio Preto', sim,
	'Zoológico Municipal & Parque Ecológico Danilo Santos de Miranda (Cidade Vizinha)', 'Natureza', 'Parque / Zoológico',
	jose_m_c_maia, 18.0, 120, 0.00, 'São José do Rio Preto (Cidade Vizinha)').

% atracao(Id, Cidade, Nome, Categoria, Esforco, Regiao, Nota).
% Inclui todas as 155 atracoes do CSV + tours de estadio e esquentas de torcida.
atracao(atr_001, rio_de_janeiro, 'Cristo Redentor (Corcovado)',
	turismo, medio, cosme_velho_alto_da_boa_vista, 9).
atracao(atr_002, rio_de_janeiro, 'Bondinho Pão de Açúcar',
	turismo, medio, urca, 9).
atracao(atr_003, rio_de_janeiro, 'Museu do Amanhã',
	turismo, baixo, porto_maravilha_centro, 9).
atracao(atr_004, rio_de_janeiro, 'AquaRio (Aquário Marinho do Rio)',
	turismo, baixo, porto_maravilha, 9).
atracao(atr_005, rio_de_janeiro, 'Real Gabinete Português de Leitura',
	turismo, baixo, centro, 9).
atracao(atr_006, rio_de_janeiro, 'Theatro Municipal do Rio de Janeiro',
	turismo, baixo, cinelandia_centro, 9).
atracao(atr_007, rio_de_janeiro, 'Escadaria Selarón & Arcos da Lapa',
	turismo, baixo, lapa_santa_teresa, 9).
atracao(atr_008, rio_de_janeiro, 'Parque das Ruínas & Bairro de Santa Teresa',
	turismo, baixo, santa_teresa, 9).
atracao(atr_009, rio_de_janeiro, 'Jardim Botânico do Rio de Janeiro',
	turismo, medio, jardim_botanico, 9).
atracao(atr_010, rio_de_janeiro, 'Parque Lage',
	turismo, baixo, jardim_botanico, 9).
atracao(atr_011, rio_de_janeiro, 'Praia de Ipanema & Pedra do Arpoador',
	turismo, medio, ipanema_arpoador, 8).
atracao(atr_012, rio_de_janeiro, 'Feira de São Cristóvão (Centro Luiz Gonzaga)',
	gastronomia, medio, sao_cristovao, 10).
atracao(atr_013, rio_de_janeiro, 'Bar da Portuguesa',
	gastronomia, baixo, ramos, 10).
atracao(atr_014, rio_de_janeiro, 'Confeitaria Colombo',
	gastronomia, baixo, centro, 10).
atracao(atr_015, sao_paulo, 'Parque Ibirapuera',
	turismo, medio, ibirapuera_vila_mariana, 9).
atracao(atr_016, sao_paulo, 'MASP (Museu de Arte de São Paulo)',
	turismo, baixo, avenida_paulista, 9).
atracao(atr_017, sao_paulo, 'Japan House & Instituto Moreira Salles (IMS)',
	turismo, baixo, avenida_paulista, 9).
atracao(atr_018, sao_paulo, 'Pinacoteca de São Paulo',
	turismo, baixo, luz_centro_historico, 9).
atracao(atr_019, sao_paulo, 'Museu da Língua Portuguesa',
	turismo, baixo, luz_centro_historico, 9).
atracao(atr_020, sao_paulo, 'Mercado Municipal de São Paulo (Mercadão)',
	gastronomia, baixo, centro_historico, 10).
atracao(atr_021, sao_paulo, 'Farol Santander (Edifício Altino Arantes)',
	turismo, baixo, centro_historico, 10).
atracao(atr_022, sao_paulo, 'Bairro da Liberdade & Feirinha da Liberdade',
	turismo, medio, liberdade, 9).
atracao(atr_023, sao_paulo, 'Beco do Batman & Vila Madalena',
	turismo, baixo, vila_madalena, 9).
atracao(atr_024, sao_paulo, 'Museu do Futebol (Estádio do Pacaembu)',
	futebol, baixo, pacaembu, 9).
atracao(atr_025, sao_paulo, 'Pizzaria Speranza (Bixiga)',
	gastronomia, baixo, bixiga_bela_vista, 10).
atracao(atr_026, sao_paulo, 'Bar do Luiz Fernandes',
	gastronomia, baixo, mandaqui_santana, 10).
atracao(atr_027, sao_paulo, 'Parque Villa-Lobos & Roda Rico',
	turismo, medio, alto_de_pinheiros, 9).
atracao(atr_028, sao_paulo, 'Parque do Carmo',
	turismo, baixo, itaquera, 9).
atracao(atr_029, sao_paulo, 'A Casa do Porco Bar',
	gastronomia, baixo, republica_centro, 10).
atracao(atr_030, belo_horizonte, 'Conjunto Moderno da Pampulha (Igreja São Francisco de Assis)',
	turismo, baixo, pampulha, 10).
atracao(atr_031, belo_horizonte, 'Museu de Arte da Pampulha (MAP) & Casa Kubitschek',
	turismo, baixo, pampulha, 9).
atracao(atr_032, belo_horizonte, 'Mercado Central de Belo Horizonte',
	gastronomia, medio, centro, 9).
atracao(atr_033, belo_horizonte, 'Circuito Liberdade (CCBB BH & Memorial Minas Gerais Vale)',
	turismo, medio, savassi_funcionarios, 9).
atracao(atr_034, belo_horizonte, 'Praça do Papa & Mirante do Mangabeiras',
	turismo, baixo, mangabeiras, 8).
atracao(atr_035, belo_horizonte, 'Parque Municipal Américo Renné Giannetti',
	turismo, baixo, centro, 9).
atracao(atr_036, belo_horizonte, 'Parque das Mangabeiras Maurício Campos',
	turismo, alto, mangabeiras, 8).
atracao(atr_037, belo_horizonte, 'Bairro Santa Tereza & Bar do Orlando',
	turismo, medio, santa_tereza, 9).
atracao(atr_038, belo_horizonte, 'Xapuri Restaurante',
	gastronomia, baixo, pampulha, 10).
atracao(atr_039, belo_horizonte, 'Mercado Novo',
	gastronomia, medio, centro, 9).
atracao(atr_040, belo_horizonte, 'Feira Hippie da Afonso Pena',
	turismo, baixo, centro, 9).
atracao(atr_041, belo_horizonte, 'Museu de Artes e Ofícios (MAO)',
	turismo, baixo, centro, 9).
atracao(atr_042, belo_horizonte, 'Instituto Inhotim (Cidade Vizinha - Brumadinho)',
	turismo, alto, brumadinho_regiao_metropolitana, 8).
atracao(atr_043, porto_alegre, 'Orla do Guaíba & Usina do Gasômetro',
	turismo, baixo, centro_historico, 10).
atracao(atr_044, porto_alegre, 'Fundação Iberê Camargo',
	turismo, baixo, cristal, 9).
atracao(atr_045, porto_alegre, 'Parque Farroupilha (Redenção)',
	turismo, baixo, farroupilha_bom_fim, 9).
atracao(atr_046, porto_alegre, 'Casa de Cultura Mario Quintana',
	turismo, baixo, centro_historico, 9).
atracao(atr_047, porto_alegre, 'Mercado Público de Porto Alegre',
	gastronomia, baixo, centro_historico, 10).
atracao(atr_048, porto_alegre, 'MARGS (Museu de Arte do Rio Grande do Sul)',
	turismo, baixo, centro_historico, 9).
atracao(atr_049, porto_alegre, 'Parque Moinhos de Vento (Parcão)',
	turismo, baixo, moinhos_de_vento, 9).
atracao(atr_050, porto_alegre, 'Churrascaria Barranco',
	gastronomia, baixo, petropolis, 9).
atracao(atr_051, porto_alegre, 'Bairro Cidade Baixa (Rua da República / Lima e Silva)',
	turismo, medio, cidade_baixa, 9).
atracao(atr_052, porto_alegre, 'Catedral Metropolitana & Praça da Matriz',
	turismo, baixo, centro_historico, 10).
atracao(atr_053, porto_alegre, 'Jardim Botânico de Porto Alegre',
	turismo, baixo, jardim_botanico, 9).
atracao(atr_054, porto_alegre, 'Chalé da Praça XV',
	gastronomia, baixo, centro_historico, 10).
atracao(atr_055, curitiba, 'Jardim Botânico de Curitiba',
	turismo, baixo, jardim_botanico, 10).
atracao(atr_056, curitiba, 'Museu Oscar Niemeyer (Museu do Olho)',
	turismo, baixo, centro_civico, 9).
atracao(atr_057, curitiba, 'Ópera de Arame & Pedreira Paulo Leminski',
	turismo, baixo, abranches, 10).
atracao(atr_058, curitiba, 'Parque Tanguá',
	turismo, baixo, taboao, 9).
atracao(atr_059, curitiba, 'Parque Barigui',
	turismo, baixo, bigorrilho_santo_inacio, 9).
atracao(atr_060, curitiba, 'Largo da Ordem & Feirinha do Largo',
	turismo, baixo, centro_historico_sao_francisco, 9).
atracao(atr_061, curitiba, 'Mercado Municipal de Curitiba',
	gastronomia, baixo, centro, 10).
atracao(atr_062, curitiba, 'Restaurante Madalosso (Santa Felicidade)',
	gastronomia, baixo, santa_felicidade, 9).
atracao(atr_063, curitiba, 'Bar do Alemão (Largo da Ordem)',
	gastronomia, baixo, centro_historico, 10).
atracao(atr_064, curitiba, 'Rua XV de Novembro (Rua das Flores)',
	turismo, baixo, centro, 10).
atracao(atr_065, curitiba, 'Torre Panorâmica de Curitiba',
	turismo, baixo, merces, 10).
atracao(atr_066, curitiba, 'Bosque Alemão',
	turismo, baixo, vista_alegre, 9).
atracao(atr_067, salvador, 'Pelourinho & Centro Histórico',
	turismo, medio, pelourinho_centro_historico, 9).
atracao(atr_068, salvador, 'Elevador Lacerda & Mercado Modelo',
	turismo, baixo, comercio_cidade_baixa, 10).
atracao(atr_069, salvador, 'Farol da Barra (Forte de Santo Antônio da Barra) & Praia do Porto da Barra',
	turismo, medio, barra, 10).
atracao(atr_070, salvador, 'Igreja e Convento de São Francisco',
	turismo, baixo, pelourinho, 9).
atracao(atr_071, salvador, 'Basílica Santuário Senhor do Bonfim',
	turismo, baixo, cidade_baixa_bonfim, 9).
atracao(atr_072, salvador, 'Dique do Tororó',
	turismo, baixo, tororo_nazare, 10).
atracao(atr_073, salvador, 'Acarajé da Dinha & Bairro do Rio Vermelho',
	gastronomia, medio, rio_vermelho, 10).
atracao(atr_074, salvador, 'Casa do Rio Vermelho (Memorial Jorge Amado e Zélia Gattai)',
	turismo, baixo, rio_vermelho, 9).
atracao(atr_075, salvador, 'MAM Bahia (Museu de Arte Moderna da Bahia) & Solar do Unhão',
	turismo, baixo, comercio_av_contorno, 9).
atracao(atr_076, salvador, 'Restaurante Casa de Tereza',
	gastronomia, baixo, rio_vermelho, 10).
atracao(atr_077, salvador, 'Praia de Itapuã & Lagoa do Abaeté',
	turismo, medio, itapua, 8).
atracao(atr_078, salvador, 'Feira de São Joaquim',
	turismo, baixo, calcada_agua_de_meninos, 9).
atracao(atr_079, salvador, 'Sorveteria da Ribeira',
	gastronomia, baixo, ribeira, 9).
atracao(atr_080, belem, 'Mercado Ver-o-Peso',
	turismo, medio, cidade_velha_campina, 10).
atracao(atr_081, belem, 'Estação das Docas',
	gastronomia, medio, campina, 10).
atracao(atr_082, belem, 'Mangal das Garças',
	turismo, baixo, cidade_velha, 9).
atracao(atr_083, belem, 'Forte do Presépio & Complexo Feliz Lusitânia',
	turismo, baixo, cidade_velha, 9).
atracao(atr_084, belem, 'Theatro da Paz',
	turismo, baixo, praca_da_republica_campina, 9).
atracao(atr_085, belem, 'Basílica Santuário de Nossa Senhora de Nazaré',
	turismo, baixo, nazare, 9).
atracao(atr_086, belem, 'Parque Estadual do Utinga Camillo Vianna',
	turismo, alto, curio_utinga, 9).
atracao(atr_087, belem, 'Ilha do Combu (Travessia de Barco)',
	turismo, alto, condor_ilha_do_combu, 9).
atracao(atr_088, belem, 'Museu Paraense Emílio Goeldi (Parque Zoobotânico)',
	turismo, baixo, sao_bras_nazare, 9).
atracao(atr_089, belem, 'Restaurante Remanso do Bosque',
	gastronomia, baixo, marco, 10).
atracao(atr_090, belem, 'Sorveteria Cairu',
	gastronomia, baixo, nazare_campina, 10).
atracao(atr_091, belem, 'Bosque Rodrigues Alves - Jardim Botânico da Amazônia',
	turismo, baixo, marco, 9).
atracao(atr_092, brasilia, 'Congresso Nacional & Praça dos Três Poderes',
	turismo, baixo, eixo_monumental_leste, 10).
atracao(atr_093, brasilia, 'Catedral Metropolitana Nossa Senhora Aparecida',
	turismo, baixo, esplanada_dos_ministerios, 9).
atracao(atr_094, brasilia, 'Museu Nacional da República & Biblioteca Nacional',
	turismo, baixo, esplanada_dos_ministerios, 9).
atracao(atr_095, brasilia, 'Torre de TV de Brasília & Feira da Torre',
	turismo, baixo, eixo_monumental_central, 10).
atracao(atr_096, brasilia, 'Memorial JK',
	turismo, baixo, eixo_monumental_oeste, 9).
atracao(atr_097, brasilia, 'Pontão do Lago Sul',
	gastronomia, medio, lago_sul, 9).
atracao(atr_098, brasilia, 'Ponte Juscelino Kubitschek (Ponte JK)',
	turismo, baixo, lago_sul, 9).
atracao(atr_099, brasilia, 'Parque da Cidade Dona Sarah Kubitschek',
	turismo, baixo, asa_sul, 9).
atracao(atr_100, brasilia, 'Santuário Dom Bosco',
	turismo, baixo, asa_sul, 9).
atracao(atr_101, brasilia, 'CCBB Brasília (Centro Cultural Banco do Brasil)',
	turismo, baixo, setor_de_clubes_sul, 9).
atracao(atr_102, brasilia, 'Superquadra Modelo 308 Sul & Igrejinha Nossa Senhora de Fátima',
	turismo, baixo, asa_sul, 9).
atracao(atr_103, brasilia, 'Beirute Bar (109 Sul)',
	gastronomia, baixo, asa_sul, 10).
atracao(atr_104, santos, 'Museu Pelé & Centro Histórico de Santos',
	futebol, baixo, valongo_centro_historico, 9).
atracao(atr_105, santos, 'Museu do Café (Bolsa Oficial de Café)',
	turismo, baixo, centro_historico, 9).
atracao(atr_106, santos, 'Passeio de Bonde Turístico pelo Centro Histórico',
	turismo, baixo, centro_historico, 9).
atracao(atr_107, santos, 'Jardins da Orla de Santos (Praia do Gonzaga / Boqueirão)',
	turismo, baixo, gonzaga_boqueirao, 10).
atracao(atr_108, santos, 'Monte Serrat (Funicular & Mirante)',
	turismo, baixo, centro_monte_serrat, 10).
atracao(atr_109, santos, 'Aquário Municipal de Santos',
	turismo, baixo, ponta_da_praia, 9).
atracao(atr_110, santos, 'Parque Roberto Mário Santini (Emissário Submarino)',
	turismo, baixo, jose_menino, 10).
atracao(atr_111, santos, 'Orquidário Municipal de Santos',
	turismo, baixo, jose_menino, 9).
atracao(atr_112, santos, 'Bar do Toninho',
	gastronomia, baixo, embare, 10).
atracao(atr_113, santos, 'Restaurante Café Carioca',
	gastronomia, baixo, centro_historico, 10).
atracao(atr_114, campinas, 'Parque Portugal (Lagoa do Taquaral)',
	turismo, medio, taquaral, 9).
atracao(atr_115, campinas, 'Bosque dos Jequitibás',
	turismo, baixo, bosque_cambui, 9).
atracao(atr_116, campinas, 'Torre do Castelo',
	turismo, baixo, jardim_chapadao, 10).
atracao(atr_117, campinas, 'Passeio de Maria Fumaça (Viação Férrea Campinas-Jaguariúna)',
	turismo, medio, jardim_madalena_anhumas, 9).
atracao(atr_118, campinas, 'Estação Cultura Prefeito Antônio da Costa Santos',
	turismo, baixo, centro, 9).
atracao(atr_119, campinas, 'Catedral Metropolitana de Campinas',
	turismo, baixo, centro, 9).
atracao(atr_120, campinas, 'Mercado Municipal de Campinas (Mercadão)',
	gastronomia, baixo, centro, 10).
atracao(atr_121, campinas, 'Bairro Cambuí (Gastronomia & Vida Noturna)',
	gastronomia, medio, cambui, 10).
atracao(atr_122, campinas, 'Observatório Municipal de Campinas Jean Nicolini',
	turismo, baixo, joaquim_egidio, 8).
atracao(atr_123, campinas, 'Distrito de Joaquim Egídio & Restaurante Vila Paraíso',
	gastronomia, medio, joaquim_egidio, 8).
atracao(atr_124, chapeco, 'Monumento O Desbravador & Catedral Santo Antônio',
	turismo, baixo, centro, 10).
atracao(atr_125, chapeco, 'Ecoparque Chapecó',
	turismo, baixo, passo_dos_fortes, 9).
atracao(atr_126, chapeco, 'Parque Belvedere (Colina Verde)',
	turismo, baixo, colina_verde, 10).
atracao(atr_127, chapeco, 'Museu de História e Arte de Chapecó (MHAC) & Galeria Municipal de Arte',
	turismo, baixo, centro, 9).
atracao(atr_128, chapeco, 'Trilha do Pitoco',
	turismo, alto, zona_rural, 8).
atracao(atr_129, chapeco, 'Rota do Goio-Ên & Mirante da Ferradura (Rio Uruguai)',
	turismo, alto, goio_en_divisa_sc_rs, 8).
atracao(atr_130, chapeco, 'Cantina Galpão',
	gastronomia, baixo, centro, 10).
atracao(atr_131, chapeco, 'Bellbrück Cervejaria Artesanal',
	gastronomia, baixo, colonia_bacia, 9).
atracao(atr_132, barueri, 'Parque Municipal Dom José',
	turismo, baixo, vila_porto_jardim_barueri, 9).
atracao(atr_133, barueri, 'Museu da Bíblia (MuBi)',
	turismo, baixo, vila_porto, 9).
atracao(atr_134, barueri, 'Parque Ecológico do Tietê - Núcleo Tamboré',
	turismo, alto, tambore_alphaville, 9).
atracao(atr_135, barueri, 'Centro Comercial Alphaville & Calçadas Gastronômicas',
	gastronomia, baixo, alphaville, 10).
atracao(atr_136, barueri, 'Centro Histórico de Santana de Parnaíba (Cidade Vizinha)',
	turismo, alto, santana_de_parnaiba_cidade_satelite, 9).
atracao(atr_137, barueri, 'Monumento aos Bandeirantes & Estrada dos Romeiros (Cidade Vizinha)',
	turismo, alto, santana_de_parnaiba_cidade_satelite, 9).
atracao(atr_138, barueri, 'Calçadão de Osasco & Parque Chico Mendes (Cidade Vizinha)',
	turismo, alto, osasco_cidade_satelite, 8).
atracao(atr_139, barueri, 'La Tambouille / Pirandello Alphaville (Gastronomia)',
	gastronomia, baixo, alphaville, 10).
atracao(atr_140, braganca_paulista, 'Lago do Taboão',
	turismo, baixo, taboao, 10).
atracao(atr_141, braganca_paulista, 'Mercado Municipal Waldemar de Toledo Funck (Casa da Linguiça)',
	gastronomia, baixo, centro, 10).
atracao(atr_142, braganca_paulista, 'Parque Luiz Gonzaga da Silva Leme (Jardim Público)',
	turismo, baixo, centro, 9).
atracao(atr_143, braganca_paulista, 'Museu Municipal Oswaldo Russomano & Praça Raul Leme',
	turismo, baixo, centro, 9).
atracao(atr_144, braganca_paulista, 'Bosque das Araucárias & Parque Natural Municipal Petronilla',
	turismo, alto, taboao, 9).
atracao(atr_145, braganca_paulista, 'Rosário Linguiçaria / Bar do Rosário',
	gastronomia, baixo, centro, 10).
atracao(atr_146, braganca_paulista, 'Monumento Natural Estadual da Pedra Grande (Cidade Vizinha - Atibaia)',
	turismo, alto, atibaia_cidade_vizinha, 8).
atracao(atr_147, braganca_paulista, 'Parque Edmundo Zanoni & Teleférico / Lago do Major (Cidade Vizinha - Atibaia)',
	turismo, alto, atibaia_cidade_vizinha, 8).
atracao(atr_148, mirassol, 'Parque Natural Municipal da Grota de Mirassol',
	turismo, alto, setor_sul, 9).
atracao(atr_149, mirassol, 'Museu Municipal Jezualdo D\'Oliveira',
	turismo, baixo, centro, 9).
atracao(atr_150, mirassol, 'Praça Dr. Anísio José Moreira & Igreja Matriz de São Pedro',
	turismo, baixo, centro, 10).
atracao(atr_151, mirassol, 'Estância Turística Rural / Pesqueiros de Mirassol',
	gastronomia, medio, zona_rural_de_mirassol, 10).
atracao(atr_152, mirassol, 'Parque da Represa Municipal (Cidade Vizinha - São José do Rio Preto)',
	turismo, alto, sao_jose_do_rio_preto_cidade_vizinha, 8).
atracao(atr_153, mirassol, 'Mercado Municipal de São José do Rio Preto (Mercadão) (Cidade Vizinha)',
	gastronomia, alto, sao_jose_do_rio_preto_cidade_vizinha, 8).
atracao(atr_154, mirassol, 'Museu de Arte Primitiva de Assis Chateaubriand (MAP) (Cidade Vizinha)',
	turismo, alto, sao_jose_do_rio_preto_cidade_vizinha, 8).
atracao(atr_155, mirassol, 'Zoológico Municipal & Parque Ecológico Danilo Santos de Miranda (Cidade Vizinha)',
	turismo, alto, sao_jose_do_rio_preto_cidade_vizinha, 8).
atracao(est_maracana, rio_de_janeiro, 'Tour Oficial do Maracana e Bastidores',
	estadio, baixo, maracana, 10).
atracao(est_mangueirao, belem, 'Tour Guiado no Novo Mangueirao e Gramado',
	estadio, baixo, bengui, 9).
atracao(est_fonte_nova, salvador, 'Tour Arena Fonte Nova e Memorial do Futebol Baiano',
	estadio, baixo, centro, 9).
atracao(est_mane_garrincha, brasilia, 'Tour Oficial na Arena BRB Mane Garrincha',
	estadio, baixo, eixo_monumental, 9).
atracao(est_mineirao, belo_horizonte, 'Museu Brasileiro do Futebol no Mineirao',
	estadio, baixo, pampulha, 9).
atracao(est_arena_barueri, barueri, 'Visita Panoramica a Arena Barueri',
	estadio, baixo, jardim_belval, 8).
atracao(est_brinco_de_ouro, campinas, 'Visita Historica ao Estadio Brinco de Ouro',
	estadio, baixo, jardim_proenca, 8).
atracao(est_barradao_vit, salvador, 'Tour no Barradao e Memorial Rubro-Negro',
	estadio, baixo, canabrava, 8).
atracao(est_nilton_bot, rio_de_janeiro, 'Tour Nilton Santos e Memorial Estrela Solitaria',
	estadio, baixo, engenho_de_dentro, 9).
atracao(est_sao_januario_vas, rio_de_janeiro, 'Tour Historico em Sao Januario e Sala de Trofeus do Vasco',
	estadio, baixo, vasco_da_gama, 9).
atracao(est_allianz_pal, sao_paulo, 'Tour Allianz Parque e Sala de Trofeus do Palmeiras',
	estadio, baixo, zona_oeste, 9).
atracao(est_morumbis_spfc, sao_paulo, 'Tour Morumbis e Memorial Tricolor do Sao Paulo',
	estadio, baixo, morumbi, 9).
atracao(est_itaquera_cor, sao_paulo, 'Tour Casa do Povo na Neo Quimica Arena',
	estadio, baixo, itaquera, 9).
atracao(est_vila_san, santos, 'Memorial das Conquistas na Vila Belmiro',
	estadio, baixo, vila_belmiro, 10).
atracao(est_mrv_cam, belo_horizonte, 'Tour Tecnologico na Arena MRV e Museu do Galo',
	estadio, baixo, california, 9).
atracao(est_gremio_gre, porto_alegre, 'Tour na Arena do Gremio e Museu Hermínio Bittencourt',
	estadio, baixo, humaita, 9).
atracao(est_beira_rio_int, porto_alegre, 'Tour no Beira-Rio e Museu do Internacional',
	estadio, baixo, praia_de_belas, 9).
atracao(est_baixada_cap, curitiba, 'Tour na Arena da Baixada e Sala de Imprensa do Furacao',
	estadio, baixo, agua_verde, 9).
atracao(est_couto_cfc, curitiba, 'Tour no Couto Pereira e Memorial Alviverde do Coritiba',
	estadio, baixo, alto_da_gloria, 8).
atracao(est_conda_cha, chapeco, 'Tour na Arena Conda e Memorial da Chapecoense',
	estadio, baixo, centro, 9).
atracao(est_cicero_rbb, braganca_paulista, 'Tour no Estadio Cicero S. Marques e Casa Red Bull Bragantino',
	estadio, baixo, jardim_nova_braganca, 8).
atracao(est_maiao_mir, mirassol, 'Visita ao Estadio Jose M. C. Maia (Maiao) e Memorial do Leao',
	estadio, baixo, centro, 8).
atracao(tor_fla_1, rio_de_janeiro, 'Concentracao Rubro-Negra e Esquenta da Nacao no Maracana',
	futebol, baixo, maracana, 9).
atracao(tor_flu_1, rio_de_janeiro, 'Concentracao Tricolor das Laranjeiras e Entorno do Maracana',
	futebol, baixo, maracana, 9).
atracao(tor_bot_1, rio_de_janeiro, 'Esquenta Alvinegro da Estrela Solitaria no Engenhao',
	futebol, baixo, engenho_de_dentro, 9).
atracao(tor_bot_bsb, brasilia, 'Concentracao Alvinegra no Eixo Monumental (Mane Garrincha)',
	futebol, baixo, eixo_monumental, 9).
atracao(tor_vas_1, rio_de_janeiro, 'Concentracao Cruzmaltina na Barreira do Vasco',
	futebol, baixo, vasco_da_gama, 9).
atracao(tor_pal_1, sao_paulo, 'Esquenta Alviverde na Rua Palestra Italia',
	futebol, baixo, zona_oeste, 9).
atracao(tor_pal_bar, barueri, 'Concentracao Alviverde no Entorno da Arena Barueri',
	futebol, baixo, jardim_belval, 8).
atracao(tor_cor_1, sao_paulo, 'Esquenta da Fiel Torcida no Entorno de Itaquera',
	futebol, baixo, itaquera, 9).
atracao(tor_spfc_1, sao_paulo, 'Concentracao Tricolor na Praca Roberto Gomes Pedrosa (Morumbis)',
	futebol, baixo, morumbi, 9).
atracao(tor_san_1, santos, 'Esquenta Santista nos Bares Tradicionais da Vila Belmiro',
	futebol, baixo, vila_belmiro, 9).
atracao(tor_cam_1, belo_horizonte, 'Concentracao da Massa Atleticana na Esplanada da Arena MRV',
	futebol, baixo, california, 9).
atracao(tor_cru_1, belo_horizonte, 'Esquenta da Nacao Azul na Esplanada do Mineirao',
	futebol, baixo, pampulha, 9).
atracao(tor_gre_1, porto_alegre, 'Concentracao Tricolor na Esplanada da Arena do Gremio',
	futebol, baixo, humaita, 9).
atracao(tor_int_1, porto_alegre, 'Esquenta Colorado no Caminho do Gol (Beira-Rio)',
	futebol, baixo, praia_de_belas, 9).
atracao(tor_cap_1, curitiba, 'Concentracao do Furacao na Praca Afonso Botelho',
	futebol, baixo, agua_verde, 9).
atracao(tor_cfc_1, curitiba, 'Esquenta Coxa-Branca no Alto da Gloria',
	futebol, baixo, alto_da_gloria, 9).
atracao(tor_bah_1, salvador, 'Concentracao Tricolor do Esquadrao no Dique do Tororo',
	futebol, baixo, centro, 9).
atracao(tor_vit_1, salvador, 'Esquenta Rubro-Negro do Leao no Entorno do Barradao',
	futebol, baixo, canabrava, 9).
atracao(tor_rem_1, belem, 'Esquenta Fenomeno Azul na Avenida Augusto Montenegro',
	futebol, baixo, bengui, 9).
atracao(tor_cha_1, chapeco, 'Concentracao Verdao do Oeste na Avenida Getulio Vargas',
	futebol, baixo, centro, 9).
atracao(tor_rbb_1, braganca_paulista, 'Esquenta Massa Bruta no Entorno do Cicero S. Marques',
	futebol, baixo, jardim_nova_braganca, 8).
atracao(tor_mir_1, mirassol, 'Concentracao da Torcida do Leao no Entorno do Maiao',
	futebol, baixo, centro, 8).

% atracao_torcida(AtracaoId, Clube, TipoVinculo).
% Vincula concentracoes, esquentas e tours de clube ao respectivo clube.
% Atracoes ausentes deste predicado sao neutras (turismo, cultura,
% gastronomia e estadios neutros/multiuso).
atracao_torcida(est_barradao_vit, vitoria, tour_clube).
atracao_torcida(est_nilton_bot, botafogo, tour_clube).
atracao_torcida(est_sao_januario_vas, vasco, tour_clube).
atracao_torcida(est_allianz_pal, palmeiras, tour_clube).
atracao_torcida(est_morumbis_spfc, sao_paulo_fc, tour_clube).
atracao_torcida(est_itaquera_cor, corinthians, tour_clube).
atracao_torcida(est_vila_san, santos, tour_clube).
atracao_torcida(est_mrv_cam, atletico_mg, tour_clube).
atracao_torcida(est_gremio_gre, gremio, tour_clube).
atracao_torcida(est_beira_rio_int, internacional, tour_clube).
atracao_torcida(est_baixada_cap, athletico_pr, tour_clube).
atracao_torcida(est_couto_cfc, coritiba, tour_clube).
atracao_torcida(est_conda_cha, chapecoense, tour_clube).
atracao_torcida(est_cicero_rbb, rb_bragantino, tour_clube).
atracao_torcida(est_maiao_mir, mirassol, tour_clube).
atracao_torcida(tor_fla_1, flamengo, esquenta_torcida).
atracao_torcida(tor_flu_1, fluminense, esquenta_torcida).
atracao_torcida(tor_bot_1, botafogo, esquenta_torcida).
atracao_torcida(tor_bot_bsb, botafogo, esquenta_torcida).
atracao_torcida(tor_vas_1, vasco, esquenta_torcida).
atracao_torcida(tor_pal_1, palmeiras, esquenta_torcida).
atracao_torcida(tor_pal_bar, palmeiras, esquenta_torcida).
atracao_torcida(tor_cor_1, corinthians, esquenta_torcida).
atracao_torcida(tor_spfc_1, sao_paulo_fc, esquenta_torcida).
atracao_torcida(tor_san_1, santos, esquenta_torcida).
atracao_torcida(tor_cam_1, atletico_mg, esquenta_torcida).
atracao_torcida(tor_cru_1, cruzeiro, esquenta_torcida).
atracao_torcida(tor_gre_1, gremio, esquenta_torcida).
atracao_torcida(tor_int_1, internacional, esquenta_torcida).
atracao_torcida(tor_cap_1, athletico_pr, esquenta_torcida).
atracao_torcida(tor_cfc_1, coritiba, esquenta_torcida).
atracao_torcida(tor_bah_1, bahia, esquenta_torcida).
atracao_torcida(tor_vit_1, vitoria, esquenta_torcida).
atracao_torcida(tor_rem_1, remo, esquenta_torcida).
atracao_torcida(tor_cha_1, chapecoense, esquenta_torcida).
atracao_torcida(tor_rbb_1, rb_bragantino, esquenta_torcida).
atracao_torcida(tor_mir_1, mirassol, esquenta_torcida).
