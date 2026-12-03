% ======================================================================
% MatchTrip (Football Trip Planner) - Base de Conhecimento (MVP v1)
% Dados locais de demonstracao em estilo declarativo (MC336 / Clocksin)
% ======================================================================

% cidade(Id, Nome, UF, CustoDesloc, CustoDiaria, DuracaoMin, Perfil).
cidade(recife, 'Recife', 'PE', 580, 280, 2,
	'Futebol apaixonado, centro historico e gastronomia pernambucana').
cidade(rio_de_janeiro, 'Rio de Janeiro', 'RJ', 820, 490, 3,
	'Templo do futebol no Maracana, praias iconicas e vida cultural').
cidade(sao_paulo, 'Sao Paulo', 'SP', 680, 440, 2,
	'Grandes classicos, museu do futebol e polo gastronomico').
cidade(belo_horizonte, 'Belo Horizonte', 'MG', 490, 290, 2,
	'Tradicao no Mineirao, culinaria mineira e circuitos culturais').
cidade(porto_alegre, 'Porto Alegre', 'RS', 760, 340, 3,
	'Rivalidade historica, orla do Guaiba e tradicao gaucha').
cidade(salvador, 'Salvador', 'BA', 620, 310, 3,
	'Caldeirao na Fonte Nova, historia afro-brasileira e culinaria baiana').
cidade(curitiba, 'Curitiba', 'PR', 420, 260, 2,
	'Custo acessivel, arena moderna, parques urbanos e gastronomia').
cidade(fortaleza, 'Fortaleza', 'CE', 640, 270, 3,
	'Festa nas arquibancadas do Castelao, litoral e culinaria nordestina').

% clube(Id, Nome, Cidade, EstadioPrincipal).
clube(sport, 'Sport', recife, ilha_do_retiro).
clube(nautico, 'Nautico', recife, ilha_do_retiro).
clube(santa_cruz, 'Santa Cruz', recife, ilha_do_retiro).
clube(flamengo, 'Flamengo', rio_de_janeiro, maracana).
clube(fluminense, 'Fluminense', rio_de_janeiro, maracana).
clube(botafogo, 'Botafogo', rio_de_janeiro, maracana).
clube(vasco, 'Vasco', rio_de_janeiro, maracana).
clube(palmeiras, 'Palmeiras', sao_paulo, allianz_parque).
clube(corinthians, 'Corinthians', sao_paulo, allianz_parque).
clube(sao_paulo_fc, 'Sao Paulo', sao_paulo, morumbis).
clube(cruzeiro, 'Cruzeiro', belo_horizonte, mineirao).
clube(atletico_mg, 'Atletico-MG', belo_horizonte, arena_mrv).
clube(gremio, 'Gremio', porto_alegre, arena_do_gremio).
clube(internacional, 'Internacional', porto_alegre, beira_rio).
clube(bahia, 'Bahia', salvador, fonte_nova).
clube(vitoria, 'Vitoria', salvador, fonte_nova).
clube(athletico_pr, 'Athletico-PR', curitiba, ligga_arena).
clube(coritiba, 'Coritiba', curitiba, ligga_arena).
clube(fortaleza_ec, 'Fortaleza', fortaleza, castelao).
clube(ceara, 'Ceara', fortaleza, castelao).

% estadio(Id, Nome, Cidade, Regiao, Capacidade, NotaExperiencia).
estadio(ilha_do_retiro, 'Ilha do Retiro', recife, zona_oeste, 32000, 8).
estadio(maracana, 'Maracana', rio_de_janeiro, zona_norte, 78000, 10).
estadio(morumbis, 'MorumBIS', sao_paulo, zona_sul, 66000, 9).
estadio(allianz_parque, 'Allianz Parque', sao_paulo, zona_oeste, 43000, 9).
estadio(mineirao, 'Mineirao', belo_horizonte, pampulha, 61000, 9).
estadio(arena_mrv, 'Arena MRV', belo_horizonte, regiao_oeste, 46000, 8).
estadio(arena_do_gremio, 'Arena do Gremio', porto_alegre, zona_norte, 55000, 9).
estadio(beira_rio, 'Beira-Rio', porto_alegre, zona_sul, 50000, 9).
estadio(fonte_nova, 'Arena Fonte Nova', salvador, centro, 47000, 9).
estadio(ligga_arena, 'Ligga Arena', curitiba, agua_verde, 42000, 8).
estadio(castelao, 'Arena Castelao', fortaleza, passare, 63000, 8).

% custo_ingresso(Importancia, ValorReais).
custo_ingresso(classico_nacional, 260).
custo_ingresso(classico_regional, 180).
custo_ingresso(decisiva, 140).
custo_ingresso(regular, 110).

% pontos_importancia(Importancia, Pontos).
pontos_importancia(classico_nacional, 28).
pontos_importancia(classico_regional, 22).
pontos_importancia(decisiva, 16).
pontos_importancia(regular, 10).

% nome_importancia(Importancia, Rotulo).
nome_importancia(classico_nacional, 'Classico nacional').
nome_importancia(classico_regional, 'Classico regional').
nome_importancia(decisiva, 'Partida decisiva').
nome_importancia(regular, 'Rodada regular').

% partida(Id, Cidade, data(Ano, Mes, Dia), Mandante, Visitante,
%         horario(Hora, Min), Estadio, Importancia).
% Rodada 1: 16 e 17 de maio de 2026 (Curitiba sem jogo nesta janela)
partida(p01, recife, data(2026, 5, 16), sport, nautico,
	horario(16, 30), ilha_do_retiro, classico_regional).
partida(p02, rio_de_janeiro, data(2026, 5, 16), flamengo, fluminense,
	horario(18, 30), maracana, classico_nacional).
partida(p03, sao_paulo, data(2026, 5, 16), sao_paulo_fc, palmeiras,
	horario(19, 0), morumbis, classico_nacional).
partida(p04, belo_horizonte, data(2026, 5, 17), cruzeiro, atletico_mg,
	horario(16, 0), mineirao, classico_regional).
partida(p05, salvador, data(2026, 5, 16), bahia, vitoria,
	horario(16, 0), fonte_nova, classico_regional).
partida(p06, fortaleza, data(2026, 5, 16), fortaleza_ec, flamengo,
	horario(18, 0), castelao, decisiva).
partida(p07, porto_alegre, data(2026, 5, 17), internacional, botafogo,
	horario(18, 30), beira_rio, decisiva).

% Rodada 2: 23 e 24 de maio de 2026
partida(p08, curitiba, data(2026, 5, 23), athletico_pr, coritiba,
	horario(16, 0), ligga_arena, classico_regional).
partida(p09, porto_alegre, data(2026, 5, 23), gremio, internacional,
	horario(18, 30), arena_do_gremio, classico_nacional).
partida(p10, sao_paulo, data(2026, 5, 24), palmeiras, corinthians,
	horario(16, 0), allianz_parque, classico_nacional).
partida(p11, recife, data(2026, 5, 24), sport, bahia,
	horario(17, 0), ilha_do_retiro, decisiva).
partida(p12, belo_horizonte, data(2026, 5, 23), atletico_mg, vasco,
	horario(19, 0), arena_mrv, regular).

% Rodada 3: 30 e 31 de maio de 2026
partida(p13, fortaleza, data(2026, 5, 30), fortaleza_ec, ceara,
	horario(16, 30), castelao, classico_regional).
partida(p14, rio_de_janeiro, data(2026, 5, 31), botafogo, flamengo,
	horario(16, 0), maracana, classico_nacional).
partida(p15, salvador, data(2026, 5, 30), bahia, sao_paulo_fc,
	horario(18, 30), fonte_nova, decisiva).
partida(p16, curitiba, data(2026, 5, 31), athletico_pr, cruzeiro,
	horario(16, 0), ligga_arena, regular).

% atracao(Id, Cidade, Nome, Categoria, Esforco, Regiao, Nota).
% Categorias: estadio, futebol, turismo, gastronomia.
% Esforco: baixo, medio, alto.

% Recife
atracao(a_rec_1, recife, 'Tour Guiado na Ilha do Retiro e Sala de Trofeus',
	estadio, baixo, zona_oeste, 9).
atracao(a_rec_2, recife, 'Esquenta de Torcedores na Praca da Ilha',
	futebol, baixo, zona_oeste, 8).
atracao(a_rec_3, recife, 'Recife Antigo e Marco Zero',
	turismo, medio, centro, 9).
atracao(a_rec_4, recife, 'Ladeiras Historicas de Olinda',
	turismo, alto, olinda, 9).
atracao(a_rec_5, recife, 'Mercado de Sao Jose e Comida Regional',
	gastronomia, baixo, centro, 9).
atracao(a_rec_6, recife, 'Jantar de Frutos do Mar em Boa Viagem',
	gastronomia, medio, zona_sul, 8).
atracao(a_rec_7, recife, 'Instituto Ricardo Brennand',
	turismo, medio, zona_oeste, 9).

% Rio de Janeiro
atracao(a_rio_1, rio_de_janeiro, 'Tour Oficial do Maracana e Bastidores',
	estadio, baixo, zona_norte, 10).
atracao(a_rio_2, rio_de_janeiro, 'Bar dos Torcedores no Entorno do Maracana',
	futebol, baixo, zona_norte, 9).
atracao(a_rio_3, rio_de_janeiro, 'Orla de Copacabana e Ipanema',
	turismo, medio, zona_sul, 10).
atracao(a_rio_4, rio_de_janeiro, 'Trilha do Morro da Urca e Pao de Acucar',
	turismo, alto, zona_sul, 10).
atracao(a_rio_5, rio_de_janeiro, 'Botequins Tradicionais da Tijuca',
	gastronomia, baixo, zona_norte, 9).
atracao(a_rio_6, rio_de_janeiro, 'Feira de Sao Cristovao e Culinaria Tipica',
	gastronomia, medio, zona_norte, 8).
atracao(a_rio_7, rio_de_janeiro, 'Cristo Redentor via Trem do Corcovado',
	turismo, medio, zona_sul, 10).

% Sao Paulo
atracao(a_sp_1, sao_paulo, 'Museu do Futebol no Pacaembu',
	futebol, baixo, centro, 10).
atracao(a_sp_2, sao_paulo, 'Tour de Arena no Allianz Parque e MorumBIS',
	estadio, medio, zona_oeste, 9).
atracao(a_sp_3, sao_paulo, 'Avenida Paulista e MASP',
	turismo, medio, centro, 9).
atracao(a_sp_4, sao_paulo, 'Caminhada Longa no Parque Ibirapuera e Museus',
	turismo, alto, zona_sul, 9).
atracao(a_sp_5, sao_paulo, 'Mercado Municipal e Sanduiche de Mortadela',
	gastronomia, baixo, centro, 9).
atracao(a_sp_6, sao_paulo, 'Roteiro de Cantinas Italianas no Bixiga',
	gastronomia, medio, centro, 10).
atracao(a_sp_7, sao_paulo, 'Bairro da Liberdade e Feira Cultural',
	turismo, medio, centro, 8).

% Belo Horizonte
atracao(a_bh_1, belo_horizonte, 'Museu Brasileiro do Futebol no Mineirao',
	estadio, baixo, pampulha, 9).
atracao(a_bh_2, belo_horizonte, 'Pre-jogo na Esplanada do Mineirao',
	futebol, baixo, pampulha, 9).
atracao(a_bh_3, belo_horizonte, 'Conjunto Moderno da Pampulha',
	turismo, medio, pampulha, 9).
atracao(a_bh_4, belo_horizonte, 'Trilha e Mirante da Serra do Curral',
	turismo, alto, zona_sul, 8).
atracao(a_bh_5, belo_horizonte, 'Mercado Central de Belo Horizonte',
	gastronomia, baixo, centro, 10).
atracao(a_bh_6, belo_horizonte, 'Circuito de Botequins e Comida Mineira na Savassi',
	gastronomia, medio, zona_sul, 10).
atracao(a_bh_7, belo_horizonte, 'Circuito Cultural Praca da Liberdade',
	turismo, baixo, centro, 9).

% Porto Alegre
atracao(a_poa_1, porto_alegre, 'Tour no Beira-Rio e Museu do Inter',
	estadio, baixo, zona_sul, 9).
atracao(a_poa_2, porto_alegre, 'Tour na Arena do Gremio e Memorial',
	futebol, medio, zona_norte, 9).
atracao(a_poa_3, porto_alegre, 'Por do Sol na Orla do Guaiba',
	turismo, baixo, centro, 9).
atracao(a_poa_4, porto_alegre, 'Caminhada Extensa pelos Parques Redencao e Moinhos',
	turismo, alto, centro, 8).
atracao(a_poa_5, porto_alegre, 'Churrascaria Tradicional Gaucha',
	gastronomia, baixo, zona_sul, 10).
atracao(a_poa_6, porto_alegre, 'Mercado Publico e Cafes do Centro Historico',
	gastronomia, medio, centro, 9).
atracao(a_poa_7, porto_alegre, 'Fundacao Ibere Camargo',
	turismo, baixo, zona_sul, 8).

% Salvador
atracao(a_ssa_1, salvador, 'Tour Arena Fonte Nova e Memorial do Futebol',
	estadio, baixo, centro, 9).
atracao(a_ssa_2, salvador, 'Concentracao Musical de Torcedores no Dique do Tororo',
	futebol, baixo, centro, 9).
atracao(a_ssa_3, salvador, 'Pelourinho e Elevador Lacerda',
	turismo, medio, centro, 10).
atracao(a_ssa_4, salvador, 'Circuito a Pe Forte de Santo Antonio e Barra',
	turismo, alto, barra, 9).
atracao(a_ssa_5, salvador, 'Rota do Acaraje no Rio Vermelho',
	gastronomia, baixo, rio_vermelho, 10).
atracao(a_ssa_6, salvador, 'Moqueca Baiana no Porto da Barra',
	gastronomia, medio, barra, 10).
atracao(a_ssa_7, salvador, 'Mercado Modelo e Baia de Todos-os-Santos',
	turismo, baixo, centro, 9).

% Curitiba
atracao(a_cwb_1, curitiba, 'Tour da Ligga Arena e Sala de Imprensa',
	estadio, baixo, agua_verde, 9).
atracao(a_cwb_2, curitiba, 'Encontro de Torcedores na Praca Afonso Botelho',
	futebol, baixo, agua_verde, 8).
atracao(a_cwb_3, curitiba, 'Jardim Botanico e Museu Oscar Niemeyer',
	turismo, medio, centro, 9).
atracao(a_cwb_4, curitiba, 'Roteiro Completo Parque Barigui e Tangua',
	turismo, alto, zona_norte, 8).
atracao(a_cwb_5, curitiba, 'Gastronomia Italiana em Santa Felicidade',
	gastronomia, baixo, santa_felicidade, 9).
atracao(a_cwb_6, curitiba, 'Mercado Municipal e Cafes Especiais',
	gastronomia, medio, centro, 8).
atracao(a_cwb_7, curitiba, 'Largo da Ordem e Centro Historico',
	turismo, baixo, centro, 8).

% Fortaleza
atracao(a_for_1, fortaleza, 'Tour na Arena Castelao e Acesso ao Gramado',
	estadio, baixo, passare, 8).
atracao(a_for_2, fortaleza, 'Esquenta de Arquibancada no Entorno do Castelao',
	futebol, baixo, passare, 9).
atracao(a_for_3, fortaleza, 'Beira-Mar e Centro Dragao do Mar',
	turismo, medio, meireles, 9).
atracao(a_for_4, fortaleza, 'Bate-volta Intenso as Dunas do Cumbuco',
	turismo, alto, litoral_oeste, 9).
atracao(a_for_5, fortaleza, 'Mercado dos Peixes na Praia do Mucuripe',
	gastronomia, baixo, meireles, 9).
atracao(a_for_6, fortaleza, 'Jantar de Carne de Sol e Baiao de Dois',
	gastronomia, medio, aldeota, 9).
atracao(a_for_7, fortaleza, 'Praia de Iracema e Ponte dos Ingleses',
	turismo, baixo, iracema, 8).
