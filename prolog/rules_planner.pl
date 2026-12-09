% ======================================================================
% MatchTrip (Football Trip Planner) - Motor Logico em SWI-Prolog
% Estilo declarativo baseado na apostila MC336 / Clocksin & Mellish:
% - Unificacao, estruturas compostas, aritmetica (is, =<, >=, <, >, =:=)
% - Recursao em listas ([H|T], member, append), acumuladores e findall
% - Negacao por corte-falha (nao/1 e \+) e uso criterioso de corte (!)
% - Clausulas separadas no lugar do operador ';'
% ======================================================================

:- ensure_loaded(kb_matchtrip).

% ======================================================================
% 1. NEGACAO POR CORTE-FALHA E UTILITARIOS RECURSIVOS COM LISTAS
% ======================================================================

nao(Objetivo) :-
	Objetivo,
	!,
	fail.
nao(_).

somar_lista(Lista, Soma) :-
	somar_lista_acc(Lista, 0, Soma).

somar_lista_acc([], Acc, Acc).
somar_lista_acc([H|T], Acc, Soma) :-
	NovoAcc is Acc + H,
	somar_lista_acc(T, NovoAcc, Soma).

contar_lista(Lista, Total) :-
	contar_lista_acc(Lista, 0, Total).

contar_lista_acc([], Acc, Acc).
contar_lista_acc([_|T], Acc, Total) :-
	NovoAcc is Acc + 1,
	contar_lista_acc(T, NovoAcc, Total).

media_inteira([], 0) :- !.
media_inteira(Lista, Media) :-
	somar_lista(Lista, Soma),
	contar_lista(Lista, Tam),
	Tam > 0,
	Media is Soma // Tam.

limitar_valor(Valor, Min, _, Min) :-
	Valor < Min,
	!.
limitar_valor(Valor, _, Max, Max) :-
	Valor > Max,
	!.
limitar_valor(Valor, _, _, Valor).

menor_numero([X], X) :- !.
menor_numero([H|T], Menor) :-
	menor_numero(T, MenorResto),
	menor_entre(H, MenorResto, Menor).

menor_entre(A, B, A) :-
	A =< B,
	!.
menor_entre(_, B, B).

lista_sem_duplicatas(Lista) :-
	lista_sem_duplicatas_acc(Lista, []).

lista_sem_duplicatas_acc([], _).
lista_sem_duplicatas_acc([H|T], Vistas) :-
	nao(member(H, Vistas)),
	lista_sem_duplicatas_acc(T, [H|Vistas]).

pegar_primeiros_n(0, _, []) :- !.
pegar_primeiros_n(_, [], []) :- !.
pegar_primeiros_n(N, [H|T], [H|Resto]) :-
	N > 0,
	N1 is N - 1,
	pegar_primeiros_n(N1, T, Resto).

dois_digitos(N, Atomo) :-
	N < 10,
	!,
	atomic_list_concat(['0', N], Atomo).
dois_digitos(N, Atomo) :-
	atomic_list_concat([N], Atomo).

formatar_data(data(Ano, Mes, Dia), Texto) :-
	dois_digitos(Dia, DStr),
	dois_digitos(Mes, MStr),
	atomic_list_concat([DStr, '/', MStr, '/', Ano], Texto).

formatar_data_iso(data(Ano, Mes, Dia), Texto) :-
	dois_digitos(Dia, DStr),
	dois_digitos(Mes, MStr),
	atomic_list_concat([Ano, '-', MStr, '-', DStr], Texto).

formatar_horario(horario(Hora, Min), Texto) :-
	dois_digitos(Hora, HStr),
	dois_digitos(Min, MStr),
	atomic_list_concat([HStr, ':', MStr], Texto).

% ======================================================================
% 2. CALENDARIO, CLASSIFICACAO DE JOGO, RIVALIDADES E TURNOS
% ======================================================================

dias_acumulados_mes(1, 0).
dias_acumulados_mes(2, 31).
dias_acumulados_mes(3, 59).
dias_acumulados_mes(4, 90).
dias_acumulados_mes(5, 120).
dias_acumulados_mes(6, 151).
dias_acumulados_mes(7, 181).
dias_acumulados_mes(8, 212).
dias_acumulados_mes(9, 243).
dias_acumulados_mes(10, 273).
dias_acumulados_mes(11, 304).
dias_acumulados_mes(12, 334).

dias_no_mes(1, 31).
dias_no_mes(2, 28).
dias_no_mes(3, 31).
dias_no_mes(4, 30).
dias_no_mes(5, 31).
dias_no_mes(6, 30).
dias_no_mes(7, 31).
dias_no_mes(8, 31).
dias_no_mes(9, 30).
dias_no_mes(10, 31).
dias_no_mes(11, 30).
dias_no_mes(12, 31).

recuar_um_dia(data(Ano, Mes, Dia), data(Ano, Mes, DiaAnt)) :-
	Dia > 1,
	!,
	DiaAnt is Dia - 1.
recuar_um_dia(data(Ano, 1, 1), data(AnoAnt, 12, 31)) :-
	!,
	AnoAnt is Ano - 1.
recuar_um_dia(data(Ano, Mes, 1), data(Ano, MesAnt, UltimoDia)) :-
	Mes > 1,
	MesAnt is Mes - 1,
	dias_no_mes(MesAnt, UltimoDia).

arredondar_centena_acima(Valor, Arred) :-
	Arred is ((Valor + 99) // 100) * 100.

data_para_ordinal(data(Ano, Mes, Dia), Ordinal) :-
	dias_acumulados_mes(Mes, Acum),
	Ordinal is Ano * 365 + Acum + Dia.

partida_na_janela(PartidaId, DataInicio, Dias, DiaJogo) :-
	partida(PartidaId, _, _, _, _, DataPartida, _, _, _, _),
	data_para_ordinal(DataInicio, OrdInicio),
	data_para_ordinal(DataPartida, OrdPartida),
	OrdFim is OrdInicio + Dias - 1,
	OrdPartida >= OrdInicio,
	OrdPartida =< OrdFim,
	DiaJogo is OrdPartida - OrdInicio + 1.

% Rivalidade simetrica a partir dos 16 classicos confirmados (32 jogos)
clube_rival(TimeA, TimeB) :-
	classico_par(TimeA, TimeB).
clube_rival(TimeA, TimeB) :-
	classico_par(TimeB, TimeA).

eh_classico(TimeA, TimeB) :-
	clube_rival(TimeA, TimeB).

% Classificacao declarativa do tipo de jogo (abertura, final, classico, regular)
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

tipo_jogo_partida(PartidaId, TipoJogo) :-
	partida(PartidaId, _, _, Mandante, Visitante, _, _, Rodada, _, _),
	classificar_tipo_jogo(Rodada, Mandante, Visitante, TipoJogo).

classificar_turno_jogo(Hora, manha) :-
	Hora < 13,
	!.
classificar_turno_jogo(Hora, tarde) :-
	Hora < 18,
	!.
classificar_turno_jogo(_, noite).

rotulo_turno_jogo(manha, 'Manha (Jogo Principal)').
rotulo_turno_jogo(tarde, 'Tarde (Jogo Principal)').
rotulo_turno_jogo(noite, 'Noite (Jogo Principal)').

% ======================================================================
% 3. PRECIFICACAO DINAMICA E RESTRICOES RIGIDAS DE VIABILIDADE
% ======================================================================

preco_ingresso_dinamico(PartidaId, IngressoFinal, AdicIng) :-
	partida(PartidaId, _, _, _, _, _, _, _, _, Base),
	tipo_jogo_partida(PartidaId, TipoJogo),
	adicional_ingresso_tipo(TipoJogo, AdicIng),
	IngressoFinal is Base + AdicIng.

acrescimo_evento_viagem(PartidaId, AdicIng, AdicDem, AcrescimoTotal) :-
	tipo_jogo_partida(PartidaId, TipoJogo),
	adicional_ingresso_tipo(TipoJogo, AdicIng),
	adicional_demanda_viagem(TipoJogo, AdicDem),
	AcrescimoTotal is AdicIng + AdicDem.

custo_viagem(Cidade, Dias, PartidaId, CustoTotal) :-
	cidade(Cidade, _, _, _, Desloc, Diaria, _, _),
	partida(PartidaId, Cidade, _, _, _, _, _, _, _, Base),
	tipo_jogo_partida(PartidaId, TipoJogo),
	adicional_ingresso_tipo(TipoJogo, AdicIng),
	adicional_demanda_viagem(TipoJogo, AdicDem),
	IngressoFinal is Base + AdicIng,
	CustoTotal is Desloc + (Dias * Diaria) + IngressoFinal + AdicDem.

custo_minimo_base(Cidade, Dias, CustoMin) :-
	cidade(Cidade, _, _, _, Desloc, Diaria, _, _),
	CustoMin is Desloc + (Dias * Diaria) + 95.

viavel_orcamento(Custo, Orcamento) :- Custo =< Orcamento.

viavel_duracao(Cidade, Dias) :-
	cidade(Cidade, _, _, _, _, _, DuracaoMin, _),
	DuracaoMin =< Dias.

viavel_data(Cidade, DataInicio, Dias, PartidaId, DiaJogo) :-
	partida(PartidaId, Cidade, _, _, _, _, _, _, _, _),
	partida_na_janela(PartidaId, DataInicio, Dias, DiaJogo).

time_participa_partida(Time, Time, _).
time_participa_partida(Time, _, Time).

viavel_time_favorito(_, nenhum, _) :- !.
viavel_time_favorito(_, _, preferencial) :- !.
viavel_time_favorito(PartidaId, TimeFav, obrigatorio) :-
	partida(PartidaId, _, _, Mandante, Visitante, _, _, _, _, _),
	time_participa_partida(TimeFav, Mandante, Visitante).

destino_viavel(Cidade, Orcamento, DataInicio, Dias, TimeFav, ModoTime,
	PartidaId, DiaJogo, Custo) :-
	viavel_duracao(Cidade, Dias),
	viavel_data(Cidade, DataInicio, Dias, PartidaId, DiaJogo),
	viavel_time_favorito(PartidaId, TimeFav, ModoTime),
	custo_viagem(Cidade, Dias, PartidaId, Custo),
	viavel_orcamento(Custo, Orcamento).

% ======================================================================
% 4. COMPATIBILIDADE, PONTUACAO E RANKING
% ======================================================================

bonus_time_favorito(nenhum, _, _, _, 0) :- !.
bonus_time_favorito(Time, obrigatorio, Time, _, 50) :- !.
bonus_time_favorito(Time, obrigatorio, _, Time, 42) :- !.
bonus_time_favorito(Time, preferencial, Time, _, 40) :- !.
bonus_time_favorito(Time, preferencial, _, Time, 32) :- !.
bonus_time_favorito(_, _, _, _, 0).

notas_futebol_cidade(Cidade, Estadio, [NotaEst|N12]) :-
	estadio(Estadio, _, _, _, _, NotaEst),
	findall(N, atracao(_, Cidade, _, estadio, _, _, N), N1),
	findall(N, atracao(_, Cidade, _, futebol, _, _, N), N2),
	append(N1, N2, N12).

score_futebol(Cidade, Estadio, PesoFut, Pontos) :-
	notas_futebol_cidade(Cidade, Estadio, Notas),
	media_inteira(Notas, Media),
	Pontos is (Media * PesoFut) // 2.

score_categoria(Cidade, Categoria, Peso, Pontos) :-
	findall(N, atracao(_, Cidade, _, Categoria, _, _, N), Notas),
	media_inteira(Notas, Media),
	Pontos is (Media * Peso) // 2.

bonus_economia(Custo, Orcamento, Bonus) :-
	Orcamento > 0,
	Folga is ((Orcamento - Custo) * 20) // Orcamento,
	limitar_valor(Folga, 0, 12, Bonus).

calcular_pontuacao(Cidade, PartidaId, Custo, Orcamento,
	preferencias(TimeFav, ModoTime, PesoFut, PesoTur, PesoGas),
	ScoreTotal, Detalhes) :-
	partida(PartidaId, Cidade, Estadio, Mandante, Visitante, _, _,
		_, _, _),
	tipo_jogo_partida(PartidaId, TipoJogo),
	bonus_time_favorito(TimeFav, ModoTime, Mandante, Visitante,
		PtsTime),
	pontos_tipo_jogo(TipoJogo, PtsPartida),
	score_futebol(Cidade, Estadio, PesoFut, PtsFut),
	score_categoria(Cidade, turismo, PesoTur, PtsTur),
	score_categoria(Cidade, gastronomia, PesoGas, PtsGas),
	bonus_economia(Custo, Orcamento, PtsEcon),
	ListaPontos = [PtsTime, PtsPartida, PtsFut, PtsTur, PtsGas, PtsEcon],
	somar_lista(ListaPontos, ScoreTotal),
	Detalhes = detalhes(PtsTime, PtsPartida, PtsFut, PtsTur, PtsGas,
		PtsEcon).

avaliar_destino(Cidade, Orcamento, DataInicio, Dias, Prefs,
	avaliacao(Score, Cidade, PartidaId, DiaJogo, Custo, Detalhes)) :-
	Prefs = preferencias(TimeFav, ModoTime, _, _, _),
	destino_viavel(Cidade, Orcamento, DataInicio, Dias, TimeFav,
		ModoTime, PartidaId, DiaJogo, Custo),
	calcular_pontuacao(Cidade, PartidaId, Custo, Orcamento, Prefs,
		Score, Detalhes).

ordenar_avaliacoes([], []).
ordenar_avaliacoes([H|T], Ordenada) :-
	ordenar_avaliacoes(T, RestoOrd),
	inserir_avaliacao(H, RestoOrd, Ordenada).

inserir_avaliacao(A, [], [A]).
inserir_avaliacao(A, [B|T], [A, B|T]) :-
	avaliacao_melhor(A, B),
	!.
inserir_avaliacao(A, [B|T], [B|Resto]) :-
	inserir_avaliacao(A, T, Resto).

avaliacao_melhor(avaliacao(S1, _, _, _, _, _),
	avaliacao(S2, _, _, _, _, _)) :-
	S1 > S2,
	!.
avaliacao_melhor(avaliacao(S1, _, _, _, C1, _),
	avaliacao(S2, _, _, _, C2, _)) :-
	S1 =:= S2,
	C1 =< C2.

melhor_avaliacao_cidade(Cidade, Orcamento, DataInicio, Dias, Prefs,
	Melhor) :-
	findall(Aval,
		avaliar_destino(Cidade, Orcamento, DataInicio, Dias, Prefs,
			Aval),
		Avals),
	ordenar_avaliacoes(Avals, [Melhor|_]).

coletar_melhores_cidades([], _, _, _, _, Acc, Acc).
coletar_melhores_cidades([Cidade|Resto], Orc, DataIni, Dias, Prefs,
	Acc, Resultado) :-
	melhor_avaliacao_cidade(Cidade, Orc, DataIni, Dias, Prefs, Melhor),
	!,
	coletar_melhores_cidades(Resto, Orc, DataIni, Dias, Prefs,
		[Melhor|Acc], Resultado).
coletar_melhores_cidades([_|Resto], Orc, DataIni, Dias, Prefs,
	Acc, Resultado) :-
	coletar_melhores_cidades(Resto, Orc, DataIni, Dias, Prefs,
		Acc, Resultado).

ranquear_destinos(Orcamento, DataInicio, Dias, Prefs, Ranking) :-
	findall(C, cidade(C, _, _, _, _, _, _, _), Cidades),
	coletar_melhores_cidades(Cidades, Orcamento, DataInicio, Dias,
		Prefs, [], Avaliacoes),
	ordenar_avaliacoes(Avaliacoes, Ranking).

% ======================================================================
% 5. DIAGNOSTICO DE BUSCA RIGIDA, DESCARTES E JUSTIFICATIVAS LOGICAS
% ======================================================================

partida_do_time_na_janela(TimeFav, DataIni, Dias, PartidaId, Cidade,
	DiaJogo) :-
	partida(PartidaId, Cidade, _, Mand, Vis, _, _, _, _, _),
	time_participa_partida(TimeFav, Mand, Vis),
	partida_na_janela(PartidaId, DataIni, Dias, DiaJogo).

diagnosticar_busca([_|_], _, _, _,
	preferencias(TimeFav, obrigatorio, _, _, _),
	[motivo(filtro_time_obrigatorio_ativo, Texto)]) :-
	TimeFav \= nenhum,
	!,
	clube(TimeFav, NomeFav, _, _),
	atomic_list_concat(['Modo obrigatorio ativo: o motor Prolog ',
		'restringiu a busca exclusivamente as partidas de ', NomeFav,
		' (mandante ou visitante), garantindo prioridade maxima ao ',
		'time favorito.'], Texto).
diagnosticar_busca([_|_], _, _, _, _, []) :- !.
diagnosticar_busca([], Orc, DataIni, Dias,
	preferencias(TimeFav, obrigatorio, _, _, _), Diagnostico) :-
	TimeFav \= nenhum,
	!,
	diagnosticar_falha_time_obrigatorio(TimeFav, Orc, DataIni, Dias,
		Diagnostico).
diagnosticar_busca([], Orc, DataIni, Dias, _,
	[motivo(nenhum_destino_viavel, Texto)]) :-
	formatar_data(DataIni, DataStr),
	atomic_list_concat(['Nenhuma cidade satisfez simultaneamente o ',
		'orcamento de R$ ', Orc, ', a duracao de ', Dias,
		' dias e a janela iniciada em ', DataStr,
		'. Consulte os descartes por cidade abaixo.'], Texto).

diagnosticar_falha_time_obrigatorio(TimeFav, Orc, DataIni, Dias,
	Diagnostico) :-
	findall(jogo_time(PId, Cid, DiaJ),
		partida_do_time_na_janela(TimeFav, DataIni, Dias, PId, Cid,
			DiaJ),
		Jogos),
	Jogos \= [],
	!,
	explicar_jogos_time_bloqueados(Jogos, TimeFav, Orc, Dias,
		Diagnostico).
diagnosticar_falha_time_obrigatorio(TimeFav, _, DataIni, Dias,
	[motivo(time_obrigatorio_sem_jogo_na_data, Texto)]) :-
	clube(TimeFav, NomeFav, _, _),
	formatar_data(DataIni, DataStr),
	sugestoes_datas_time(TimeFav, DataIni, SugestaoStr),
	atomic_list_concat(['Busca rigida sem resultado: ', NomeFav,
		' nao possui partida agendada na janela iniciada em ', DataStr,
		' (', Dias, ' dias). O modo obrigatorio nao substitui seu ',
		'time por outro jogo. ', SugestaoStr], Texto).

explicar_jogos_time_bloqueados([], _, _, _, []).
explicar_jogos_time_bloqueados([jogo_time(PId, Cid, _)|Resto], TimeFav,
	Orc, Dias, Motivos) :-
	partida(PId, Cid, EstId, Mand, Vis, DataP, _, Rodada, _, _),
	tipo_jogo_partida(PId, TipoJogo),
	cidade(Cid, NomeCid, UF, _, _, _, DurMin, _),
	estadio(EstId, NomeEst, _, _, _, _),
	clube(TimeFav, NomeFav, _, _),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	nome_tipo_jogo(TipoJogo, RotuloTipo),
	formatar_data(DataP, DataPStr),
	custo_viagem(Cid, Dias, PId, Custo),
	acrescimo_evento_viagem(PId, _, _, Acresc),
	atomic_list_concat(['Busca rigida bloqueada para ', NomeFav, ': ',
		'foi encontrado o jogo ', NomeM, ' x ', NomeV, ' (Rodada ',
		Rodada, ', ', RotuloTipo, ') em ', NomeCid, '/', UF, ' (',
		NomeEst, ', ', DataPStr, '), mas a viagem nao cumpriu todas ',
		'as restricoes rigidas.'], TxtCab),
	motivo_bloqueio_duracao_time(NomeCid, DurMin, Dias, MDur),
	motivo_bloqueio_orcamento_time(NomeCid, Custo, Orc, Acresc,
		RotuloTipo, MOrc),
	append([motivo(time_obrigatorio_inviavel, TxtCab)|MDur], MOrc,
		Atual),
	explicar_jogos_time_bloqueados(Resto, TimeFav, Orc, Dias, Prox),
	append(Atual, Prox, Motivos).

motivo_bloqueio_duracao_time(NomeCid, DurMin, Dias,
	[motivo(duracao_insuficiente, Texto)]) :-
	DurMin > Dias,
	!,
	atomic_list_concat([NomeCid, ' exige pelo menos ', DurMin,
		' dias recomendados, mas voce selecionou ', Dias, ' dias.'],
		Texto).
motivo_bloqueio_duracao_time(_, _, _, []).

motivo_bloqueio_orcamento_time(NomeCid, Custo, Orc, Acresc, RotuloTipo,
	[motivo(orcamento_excedido, Texto)]) :-
	Custo > Orc,
	Acresc > 0,
	!,
	Excesso is Custo - Orc,
	atomic_list_concat(['O custo total estimado em ', NomeCid, ' e de ',
		'R$ ', Custo, ' (inclui acrescimo de R$ ', Acresc, ' por ',
		RotuloTipo, '), excedendo o orcamento de R$ ', Orc, ' em R$ ',
		Excesso, '.'], Texto).
motivo_bloqueio_orcamento_time(NomeCid, Custo, Orc, _, _,
	[motivo(orcamento_excedido, Texto)]) :-
	Custo > Orc,
	!,
	Excesso is Custo - Orc,
	atomic_list_concat(['O custo total estimado em ', NomeCid, ' e de ',
		'R$ ', Custo, ', excedendo o orcamento de R$ ', Orc, ' em R$ ',
		Excesso, '.'], Texto).
motivo_bloqueio_orcamento_time(_, _, _, _, _, []).

sugestoes_datas_time(TimeFav, DataIni, Texto) :-
	findall(Item,
		formatar_partida_time_apos(TimeFav, DataIni, Item),
		Proximas),
	Proximas \= [],
	!,
	pegar_primeiros_n(5, Proximas, Top5),
	atomic_list_concat(Top5, ' | ', ListaTxt),
	atomic_list_concat(['Proximas rodadas do time na base 2026: ',
		ListaTxt, '.'], Texto).
sugestoes_datas_time(TimeFav, _, Texto) :-
	findall(Item,
		formatar_partida_time(TimeFav, Item),
		Lista),
	Lista \= [],
	!,
	pegar_primeiros_n(5, Lista, Top5),
	atomic_list_concat(Top5, ' | ', ListaTxt),
	atomic_list_concat(['Rodadas disponiveis do time na base 2026: ',
		ListaTxt, '.'], Texto).
sugestoes_datas_time(_, _, 'Nenhuma partida cadastrada para este clube.').

formatar_partida_time_apos(TimeFav, DataIni, Item) :-
	partida(PId, Cid, _, Mand, Vis, DataP, _, Rodada, _, _),
	time_participa_partida(TimeFav, Mand, Vis),
	data_para_ordinal(DataIni, OrdIni),
	data_para_ordinal(DataP, OrdP),
	OrdP >= OrdIni,
	formatar_resumo_partida(PId, Cid, Mand, Vis, DataP, Rodada, Item).

formatar_partida_time(TimeFav, Item) :-
	partida(PId, Cid, _, Mand, Vis, DataP, _, Rodada, _, _),
	time_participa_partida(TimeFav, Mand, Vis),
	formatar_resumo_partida(PId, Cid, Mand, Vis, DataP, Rodada, Item).

formatar_resumo_partida(PId, Cid, Mand, Vis, DataP, Rodada, Item) :-
	tipo_jogo_partida(PId, TipoJogo),
	cidade(Cid, NomeCid, UF, _, _, _, _, _),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	nome_tipo_jogo(TipoJogo, RotuloTipo),
	formatar_data(DataP, DataStr),
	atomic_list_concat(['R', Rodada, ' (', DataStr, '): ', NomeM,
		' x ', NomeV, ' em ', NomeCid, '/', UF, ' [', RotuloTipo, ']'],
		Item).

diagnosticar_descartados(Orcamento, DataInicio, Dias, TimeFav,
	ModoTime, Descartados) :-
	findall(C, cidade(C, _, _, _, _, _, _, _), Cidades),
	diagnosticar_lista_cidades(Cidades, Orcamento, DataInicio, Dias,
		TimeFav, ModoTime, Descartados).

diagnosticar_lista_cidades([], _, _, _, _, _, []).
diagnosticar_lista_cidades([Cidade|Resto], Orc, DataIni, Dias, TimeFav,
	ModoTime, [descartado(Cidade, CustoRef, Motivos)|Outros]) :-
	nao(destino_viavel(Cidade, Orc, DataIni, Dias, TimeFav, ModoTime,
		_, _, _)),
	!,
	custo_referencia_descarte(Cidade, DataIni, Dias, TimeFav, ModoTime,
		CustoRef),
	coletar_motivos_descarte(Cidade, Orc, DataIni, Dias, TimeFav,
		ModoTime, Motivos),
	diagnosticar_lista_cidades(Resto, Orc, DataIni, Dias, TimeFav,
		ModoTime, Outros).
diagnosticar_lista_cidades([_|Resto], Orc, DataIni, Dias, TimeFav,
	ModoTime, Outros) :-
	diagnosticar_lista_cidades(Resto, Orc, DataIni, Dias, TimeFav,
		ModoTime, Outros).

custo_partida_na_janela(Cidade, DataIni, Dias, TimeFav, ModoTime,
	Custo) :-
	viavel_data(Cidade, DataIni, Dias, PId, _),
	viavel_time_favorito(PId, TimeFav, ModoTime),
	custo_viagem(Cidade, Dias, PId, Custo).

custo_partida_qualquer_janela(Cidade, DataIni, Dias, Custo) :-
	viavel_data(Cidade, DataIni, Dias, PId, _),
	custo_viagem(Cidade, Dias, PId, Custo).

custo_referencia_descarte(Cidade, DataIni, Dias, TimeFav, ModoTime,
	MenorCusto) :-
	findall(Custo,
		custo_partida_na_janela(Cidade, DataIni, Dias, TimeFav,
			ModoTime, Custo),
		Custos),
	Custos \= [],
	!,
	menor_numero(Custos, MenorCusto).
custo_referencia_descarte(Cidade, DataIni, Dias, _, _, MenorCusto) :-
	findall(Custo,
		custo_partida_qualquer_janela(Cidade, DataIni, Dias, Custo),
		Custos),
	Custos \= [],
	!,
	menor_numero(Custos, MenorCusto).
custo_referencia_descarte(Cidade, _, Dias, _, _, CustoBase) :-
	custo_minimo_base(Cidade, Dias, CustoBase).

coletar_motivos_descarte(Cidade, Orc, DataIni, Dias, TimeFav, ModoTime,
	Motivos) :-
	motivo_time_obrigatorio_lista(Cidade, DataIni, Dias, TimeFav,
		ModoTime, M0),
	motivo_duracao_lista(Cidade, Dias, M1),
	motivo_data_lista(Cidade, DataIni, Dias, M2),
	motivo_orcamento_lista(Cidade, Orc, DataIni, Dias, TimeFav,
		ModoTime, M3),
	append(M0, M1, A1),
	append(A1, M2, A2),
	append(A2, M3, Motivos).

motivo_time_obrigatorio_lista(Cidade, DataIni, Dias, TimeFav,
	obrigatorio, [motivo(time_obrigatorio_ausente, Texto)]) :-
	TimeFav \= nenhum,
	viavel_data(Cidade, DataIni, Dias, _, _),
	nao(cidade_tem_jogo_do_time(Cidade, DataIni, Dias, TimeFav)),
	!,
	cidade(Cidade, NomeCid, _, _, _, _, _, _),
	clube(TimeFav, NomeFav, _, _),
	atomic_list_concat([NomeCid, ' possui jogo na janela, mas ',
		NomeFav, ' nao entra em campo neste destino (descartado pelo ',
		'filtro obrigatorio de time favorito).'], Texto).
motivo_time_obrigatorio_lista(_, _, _, _, _, []).

cidade_tem_jogo_do_time(Cidade, DataIni, Dias, TimeFav) :-
	viavel_data(Cidade, DataIni, Dias, PId, _),
	viavel_time_favorito(PId, TimeFav, obrigatorio).

motivo_duracao_lista(Cidade, Dias,
	[motivo(duracao_insuficiente, Texto)]) :-
	cidade(Cidade, Nome, _, _, _, _, DurMin, _),
	DurMin > Dias,
	!,
	atomic_list_concat([Nome, ' requer pelo menos ', DurMin,
		' dias recomendados, mas voce informou ', Dias, ' dias.'],
		Texto).
motivo_duracao_lista(_, _, []).

motivo_data_lista(Cidade, DataIni, Dias,
	[motivo(sem_partida_na_data, Texto)]) :-
	nao(viavel_data(Cidade, DataIni, Dias, _, _)),
	!,
	cidade(Cidade, Nome, _, _, _, _, _, _),
	formatar_data(DataIni, DataStr),
	proxima_data_sugestao(Cidade, DataIni, SugestaoStr),
	atomic_list_concat([Nome, ' nao possui partida agendada na janela ',
		'iniciada em ', DataStr, ' (', Dias, ' dias). ', SugestaoStr],
		Texto).
motivo_data_lista(_, _, _, []).

proxima_data_sugestao(Cidade, DataIni, Texto) :-
	data_para_ordinal(DataIni, OrdIni),
	partida(_, Cidade, _, Mand, Vis, DataAlt, _, Rodada, _, _),
	data_para_ordinal(DataAlt, OrdAlt),
	OrdAlt >= OrdIni,
	!,
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	formatar_data(DataAlt, DataAltStr),
	atomic_list_concat(['Proxima partida na Rodada ', Rodada, ': ',
		NomeM, ' x ', NomeV, ' em ', DataAltStr, '.'], Texto).
proxima_data_sugestao(Cidade, _, Texto) :-
	partida(_, Cidade, _, Mand, Vis, DataAlt, _, Rodada, _, _),
	!,
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	formatar_data(DataAlt, DataAltStr),
	atomic_list_concat(['Partida disponivel na Rodada ', Rodada, ': ',
		NomeM, ' x ', NomeV, ' em ', DataAltStr, '.'], Texto).
proxima_data_sugestao(_, _, 'Nenhuma partida cadastrada na base local.').

motivo_orcamento_lista(Cidade, Orc, DataIni, Dias, TimeFav, ModoTime,
	[motivo(orcamento_excedido, Texto)]) :-
	findall(Custo,
		custo_partida_na_janela(Cidade, DataIni, Dias, TimeFav,
			ModoTime, Custo),
		Custos),
	Custos \= [],
	menor_numero(Custos, MenorCusto),
	MenorCusto > Orc,
	!,
	Excesso is MenorCusto - Orc,
	cidade(Cidade, Nome, _, _, _, _, _, _),
	atomic_list_concat([Nome, ' tem jogo compativel na data, mas o ',
		'custo estimado de R$ ', MenorCusto, ' (com precificacao ',
		'dinamica do evento) excede o orcamento de R$ ', Orc,
		' em R$ ', Excesso, '.'], Texto).
motivo_orcamento_lista(Cidade, Orc, DataIni, Dias, _, _,
	[motivo(orcamento_excedido, Texto)]) :-
	nao(viavel_data(Cidade, DataIni, Dias, _, _)),
	custo_minimo_base(Cidade, Dias, CustoMin),
	CustoMin > Orc,
	!,
	Excesso is CustoMin - Orc,
	cidade(Cidade, Nome, _, _, _, _, _, _),
	atomic_list_concat(['Mesmo em rodada regular, o custo base de ',
		Nome, ' (R$ ', CustoMin, ') excede o orcamento em R$ ',
		Excesso, '.'], Texto).
motivo_orcamento_lista(_, _, _, _, _, _, []).

justificar_escolha([], _, _, _, []).
justificar_escolha([Melhor|Resto], Prefs, Orcamento, Dias,
	Justificativas) :-
	Melhor = avaliacao(Score, Cidade, PartidaId, DiaJogo, Custo,
		Detalhes),
	Detalhes = detalhes(PtsTime, PtsPart, PtsFut, PtsTur, PtsGas, _),
	cidade(Cidade, NomeCid, _, _, _, _, DurMin, _),
	partida(PartidaId, Cidade, EstId, Mand, Vis, DataP, _, Rodada,
		_, _),
	tipo_jogo_partida(PartidaId, TipoJogo),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	estadio(EstId, NomeEst, _, _, _, _),
	nome_tipo_jogo(TipoJogo, RotuloTipo),
	acrescimo_evento_viagem(PartidaId, _, _, AcrescTotal),
	formatar_data(DataP, DataPStr),
	Folga is Orcamento - Custo,
	atomic_list_concat([NomeCid, ' atendeu todas as restricoes rigidas: ',
		'custo estimado de R$ ', Custo, ' (folga de R$ ', Folga,
		' no orcamento) e duracao minima de ', DurMin, ' dias para ',
		Dias, ' dias disponiveis.'], TxtViab),
	texto_partida_dinamica(DiaJogo, Rodada, NomeM, NomeV, DataPStr,
		NomeEst, RotuloTipo, PtsPart, AcrescTotal, TxtPartida),
	MBase = [motivo(viabilidade_completa, TxtViab),
		motivo(partida_compativel, TxtPartida)],
	justificativa_time(Prefs, PtsTime, NomeM, NomeV, MTime),
	justificativa_pilar(PtsFut, PtsTur, PtsGas, MPilar),
	justificativa_lideranca(Score, Resto, MLider),
	append(MBase, MTime, A1),
	append(A1, MPilar, A2),
	append(A2, MLider, Justificativas).

texto_partida_dinamica(DiaJogo, Rodada, NomeM, NomeV, DataPStr,
	NomeEst, RotuloTipo, PtsPart, AcrescTotal, Texto) :-
	AcrescTotal > 0,
	!,
	atomic_list_concat(['Partida selecionada no Dia ', DiaJogo,
		' (Rodada ', Rodada, '): ', NomeM, ' x ', NomeV, ' em ',
		DataPStr, ' no estadio ', NomeEst, ' [', RotuloTipo,
		', +', PtsPart, ' pts de atratividade, acrescimo dinamico ',
		'de R$ ', AcrescTotal, ' incluido no orcamento].'], Texto).
texto_partida_dinamica(DiaJogo, Rodada, NomeM, NomeV, DataPStr,
	NomeEst, RotuloTipo, PtsPart, _, Texto) :-
	atomic_list_concat(['Partida selecionada no Dia ', DiaJogo,
		' (Rodada ', Rodada, '): ', NomeM, ' x ', NomeV, ' em ',
		DataPStr, ' no estadio ', NomeEst, ' [', RotuloTipo,
		', +', PtsPart, ' pts de atratividade, sem acrescimo ',
		'adicional de demanda].'], Texto).

justificativa_time(preferencias(TimeFav, obrigatorio, _, _, _),
	PtsTime, NomeM, NomeV, [motivo(time_favorito_obrigatorio, Texto)]) :-
	PtsTime > 0,
	!,
	clube(TimeFav, NomeFav, _, _),
	atomic_list_concat(['Prioridade maxima cumprida (modo obrigatorio): ',
		NomeFav, ' entra em campo em ', NomeM, ' x ', NomeV,
		' (+', PtsTime, ' pts).'], Texto).
justificativa_time(preferencias(TimeFav, preferencial, _, _, _),
	PtsTime, NomeM, NomeV, [motivo(time_favorito, Texto)]) :-
	PtsTime > 0,
	!,
	clube(TimeFav, NomeFav, _, _),
	atomic_list_concat(['Seu time favorito (', NomeFav, ') entra em ',
		'campo em ', NomeM, ' x ', NomeV, ', adicionando +', PtsTime,
		' pontos em modo preferencial.'], Texto).
justificativa_time(_, _, _, _, []).

justificativa_pilar(PtsFut, PtsTur, PtsGas,
	[motivo(alinhamento_preferencias, Texto)]) :-
	PtsFut >= PtsTur,
	PtsFut >= PtsGas,
	!,
	atomic_list_concat(['Forte alinhamento com experiencia de estadio ',
		'e cultura futebolistica (+', PtsFut, ' pts), equilibrando ',
		'turismo (+', PtsTur, ' pts) e gastronomia (+', PtsGas,
		' pts).'], Texto).
justificativa_pilar(PtsFut, PtsTur, PtsGas,
	[motivo(alinhamento_preferencias, Texto)]) :-
	PtsTur >= PtsFut,
	PtsTur >= PtsGas,
	!,
	atomic_list_concat(['Destaque em atracoes turisticas (+', PtsTur,
		' pts), complementadas por futebol/estadio (+', PtsFut,
		' pts) e gastronomia (+', PtsGas, ' pts).'], Texto).
justificativa_pilar(PtsFut, PtsTur, PtsGas,
	[motivo(alinhamento_preferencias, Texto)]) :-
	atomic_list_concat(['Forte destaque gastronomico (+', PtsGas,
		' pts), combinado com futebol/estadio (+', PtsFut,
		' pts) e turismo (+', PtsTur, ' pts).'], Texto).

justificativa_lideranca(_, [], [motivo(unica_viavel, Texto)]) :-
	!,
	atomic_list_concat(['Foi o unico destino que satisfez todas as ',
		'restricoes rigidas ativas nesta consulta.'], Texto).
justificativa_lideranca(Score1, [Segundo|_],
	[motivo(vantagem_ranking, Texto)]) :-
	Segundo = avaliacao(Score2, Cid2, _, _, _, _),
	cidade(Cid2, Nome2, _, _, _, _, _, _),
	Dif is Score1 - Score2,
	atomic_list_concat(['Superou ', Nome2, ' (2o lugar) por ', Dif,
		' pontos na combinacao de jogo, preferencias e folga ',
		'orcamentaria.'], Texto).

justificar_rebaixados([], []).
justificar_rebaixados([_], []).
justificar_rebaixados([Melhor, Seg|Resto], Rebaixados) :-
	montar_rebaixados(Melhor, [Seg|Resto], Rebaixados).

montar_rebaixados(_, [], []).
montar_rebaixados(Melhor, [Atual|Resto],
	[rebaixado(Cidade, Score, Dif, Motivos)|Outros]) :-
	Melhor = avaliacao(S1, Cid1, _, _, C1, D1),
	Atual = avaliacao(Score, Cidade, _, _, C2, D2),
	Dif is S1 - Score,
	cidade(Cid1, Nome1, _, _, _, _, _, _),
	motivos_rebaixamento(Nome1, Dif, C1, D1, C2, D2, Motivos),
	montar_rebaixados(Melhor, Resto, Outros).

motivos_rebaixamento(Nome1, Dif, C1,
	detalhes(T1, P1, F1, Tu1, G1, _), C2,
	detalhes(T2, P2, F2, Tu2, G2, _), Motivos) :-
	motivo_reb_time(T1, T2, M1),
	motivo_reb_partida(P1, P2, M2),
	motivo_reb_custo(C1, C2, M3),
	motivo_reb_perfis(F1, Tu1, G1, F2, Tu2, G2, M4),
	append(M1, M2, A1),
	append(A1, M3, A2),
	append(A2, M4, Parciais),
	garantir_motivo_rebaixamento(Parciais, Nome1, Dif, Motivos).

motivo_reb_time(T1, T2, [motivo(sem_time_favorito, Texto)]) :-
	T1 > T2,
	!,
	DifT is T1 - T2,
	atomic_list_concat(['Nao conta com o mesmo bonus de time favorito ',
		'(-', DifT, ' pts em relacao ao lider).'], Texto).
motivo_reb_time(_, _, []).

motivo_reb_partida(P1, P2, [motivo(menor_peso_partida, Texto)]) :-
	P1 > P2,
	!,
	DifP is P1 - P2,
	atomic_list_concat(['Partida de menor peso/tipo de evento (-', DifP,
		' pts na pontuacao do jogo).'], Texto).
motivo_reb_partida(_, _, []).

motivo_reb_custo(C1, C2, [motivo(custo_mais_alto, Texto)]) :-
	C2 > C1,
	!,
	DifC is C2 - C1,
	atomic_list_concat(['Custo estimado R$ ', DifC, ' mais alto que ',
		'o destino lider, reduzindo o bonus de economia.'], Texto).
motivo_reb_custo(_, _, []).

motivo_reb_perfis(F1, Tu1, G1, F2, Tu2, G2,
	[motivo(menor_aderencia_perfil, Texto)]) :-
	Soma1 is F1 + Tu1 + G1,
	Soma2 is F2 + Tu2 + G2,
	Soma1 > Soma2,
	!,
	DifS is Soma1 - Soma2,
	atomic_list_concat(['Menor pontuacao combinada nos pesos de ',
		'futebol, turismo e gastronomia (-', DifS, ' pts).'], Texto).
motivo_reb_perfis(_, _, _, _, _, _, []).

garantir_motivo_rebaixamento([], Nome1, Dif,
	[motivo(pontuacao_geral, Texto)]) :-
	!,
	atomic_list_concat(['Ficou ', Dif, ' ponto(s) atras de ', Nome1,
		' no balanco geral de criterios.'], Texto).
garantir_motivo_rebaixamento(Lista, _, _, Lista).

% ======================================================================
% 6. FILTRO RIGOROSO DE TORCIDA / RIVALIDADE, ROTEIRO E AUDITORIAS
% ======================================================================

% Define o clube de torcida representado no roteiro:
% - TimeFav \= nenhum -> representa o proprio TimeFav (casa ou fora)
% - TimeFav == nenhum -> representa o Mandante da partida escolhida
clube_torcida_referencia(nenhum, Mandante, Mandante) :- !.
clube_torcida_referencia(TimeFav, _, TimeFav).

clube_adversario_oposto(ClubeAtr, TimeRef, Mandante, Visitante) :-
	TimeRef == Mandante,
	ClubeAtr == Visitante,
	TimeRef \== Visitante.
clube_adversario_oposto(ClubeAtr, TimeRef, Mandante, Visitante) :-
	TimeRef == Visitante,
	ClubeAtr == Mandante,
	TimeRef \== Mandante.

% Bloqueia qualquer esquenta, concentracao ou tour de outro clube/rival
atracao_compativel_torcida(Id,
	ctx_torcida(TimeRef, Mandante, Visitante)) :-
	atracao_torcida(Id, ClubeAtr, _),
	!,
	ClubeAtr == TimeRef,
	nao(clube_rival(TimeRef, ClubeAtr)),
	nao(clube_adversario_oposto(ClubeAtr, TimeRef, Mandante, Visitante)).
atracao_compativel_torcida(Id, _) :-
	nao(atracao_torcida(Id, _, _)).

% Verifica se uma atracao do CSV fica proxima do estadio da partida
atracao_proxima_estadio(Id, Cidade, EstId) :-
	atracao_csv(Id, Cidade, _, _, nao, _, _, _, EstId, DistKm, _, _, _),
	DistKm =< 6.0.

% Regra explicita: nunca alocar atividade de esforco alto antes do jogo.
esforco_pre_jogo_permitido(Esforco) :-
	member(Esforco, [baixo, medio]),
	\+ Esforco = alto.

esforco_leve(baixo).

categoria_estadio_futebol(estadio).
categoria_estadio_futebol(futebol).

ordenar_pares_desc([], []).
ordenar_pares_desc([H|T], Ord) :-
	ordenar_pares_desc(T, RestoOrd),
	inserir_par_desc(H, RestoOrd, Ord).

inserir_par_desc(P, [], [P]).
inserir_par_desc(par(V1, C1), [par(V2, C2)|T],
	[par(V1, C1), par(V2, C2)|T]) :-
	V1 >= V2,
	!.
inserir_par_desc(P, [H|T], [H|Resto]) :-
	inserir_par_desc(P, T, Resto).

extrair_categorias([], []).
extrair_categorias([par(_, Cat)|T], [Cat|Resto]) :-
	extrair_categorias(T, Resto).

categorias_por_preferencia(preferencias(_, _, PF, PT, PG), Categorias) :-
	ordenar_pares_desc(
		[par(PF, estadio), par(PT, turismo), par(PG, gastronomia)],
		Ordenados),
	extrair_categorias(Ordenados, Principais),
	append(Principais, [futebol, turismo, gastronomia, estadio],
		Categorias).

montar_roteiro(Cidade, PartidaId, DiaJogo, Dias, Prefs, Roteiro) :-
	Prefs = preferencias(TimeFav, _, _, _, _),
	partida(PartidaId, Cidade, EstId, Mandante, Visitante, _, _, _, _, _),
	estadio(EstId, _, _, RegiaoEst, _, _),
	clube_torcida_referencia(TimeFav, Mandante, TimeRef),
	CtxTorcida = ctx_torcida(TimeRef, Mandante, Visitante),
	categorias_por_preferencia(Prefs, OrdemCats),
	montar_dias(1, Dias, Cidade, PartidaId, EstId, RegiaoEst, DiaJogo,
		OrdemCats, CtxTorcida, [], Roteiro).

montar_dias(DiaAtual, Dias, _, _, _, _, _, _, _, _, []) :-
	DiaAtual > Dias,
	!.
montar_dias(DiaAtual, Dias, Cidade, PartidaId, EstId, RegiaoEst, DiaJogo,
	OrdemCats, CtxTorcida, Usadas,
	[dia_roteiro(DiaAtual, 'Dia de Jogo', Ativs)|Resto]) :-
	DiaAtual =:= DiaJogo,
	!,
	montar_dia_jogo(DiaAtual, Cidade, PartidaId, EstId, RegiaoEst,
		OrdemCats, CtxTorcida, Usadas, NovasUsadas, Ativs),
	ProxDia is DiaAtual + 1,
	montar_dias(ProxDia, Dias, Cidade, PartidaId, EstId, RegiaoEst,
		DiaJogo, OrdemCats, CtxTorcida, NovasUsadas, Resto).
montar_dias(DiaAtual, Dias, Cidade, PartidaId, EstId, RegiaoEst, DiaJogo,
	OrdemCats, CtxTorcida, Usadas,
	[dia_roteiro(DiaAtual, Papel, Ativs)|Resto]) :-
	definir_papel_dia(DiaAtual, DiaJogo, Papel),
	definir_limite_noite(DiaAtual, DiaJogo, LimiteNoite),
	montar_dia_regular(DiaAtual, Cidade, EstId, RegiaoEst, OrdemCats,
		LimiteNoite, CtxTorcida, Usadas, NovasUsadas, Ativs),
	ProxDia is DiaAtual + 1,
	montar_dias(ProxDia, Dias, Cidade, PartidaId, EstId, RegiaoEst,
		DiaJogo, OrdemCats, CtxTorcida, NovasUsadas, Resto).

definir_papel_dia(1, _, 'Chegada e Experiencia Futebolistica') :- !.
definir_papel_dia(DiaAtual, DiaJogo, 'Preparacao e Turismo Leve') :-
	DiaPrev is DiaJogo - 1,
	DiaAtual =:= DiaPrev,
	!.
definir_papel_dia(_, _, 'Turismo e Gastronomia Local').

definir_limite_noite(DiaAtual, DiaJogo, sem_alto) :-
	DiaPrev is DiaJogo - 1,
	DiaAtual =:= DiaPrev,
	!.
definir_limite_noite(_, _, livre).

montar_dia_jogo(DiaAtual, Cidade, PartidaId, EstId, RegiaoEst, OrdemCats,
	CtxTorcida, Usadas, UsadasFim, Ativs) :-
	partida(PartidaId, Cidade, EstId, Mand, Vis, _, horario(Hora, Min),
		Rodada, _, _),
	tipo_jogo_partida(PartidaId, TipoJogo),
	estadio(EstId, NomeEst, _, RegiaoEst, _, _),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	nome_tipo_jogo(TipoJogo, RotuloTipo),
	formatar_horario(horario(Hora, Min), HorStr),
	classificar_turno_jogo(Hora, TurnoAtom),
	rotulo_turno_jogo(TurnoAtom, RotuloTurno),
	atomic_list_concat([NomeM, ' x ', NomeV, ' - ', NomeEst, ' (',
		HorStr, ', Rodada ', Rodada, ' - ', RotuloTipo, ')'],
		DescJogo),
	AtivJogo = atividade(PartidaId, RotuloTurno, jogo, DescJogo,
		futebol, medio, RegiaoEst),
	montar_grade_dia_jogo(TurnoAtom, DiaAtual, Cidade, EstId, RegiaoEst,
		OrdemCats, CtxTorcida, AtivJogo, [PartidaId|Usadas],
		UsadasFim, Ativs).

% Turno MANHA: jogo abre o dia, seguido por pos-jogo a tarde e noite
montar_grade_dia_jogo(manha, DiaAtual, Cidade, _, RegiaoEst, OrdemCats,
	CtxTorcida, AtivJogo, Usadas, UsadasFim,
	[AtivJogo, AtivTarde, AtivNoite]) :-
	selecionar_pos_jogo(DiaAtual, 'Tarde (Pos-jogo)', Cidade, RegiaoEst,
		[gastronomia|OrdemCats], sem_alto, CtxTorcida, Usadas,
		Usadas1, AtivTarde),
	selecionar_pos_jogo(DiaAtual, 'Noite (Pos-jogo)', Cidade, RegiaoEst,
		[gastronomia, turismo], leve, CtxTorcida, Usadas1, UsadasFim,
		AtivNoite).

% Turno TARDE: pre-jogo leve/medio pela manha, jogo a tarde, pos-jogo a noite
montar_grade_dia_jogo(tarde, DiaAtual, Cidade, EstId, RegiaoEst, _,
	CtxTorcida, AtivJogo, Usadas, UsadasFim,
	[AtivPre, AtivJogo, AtivPos]) :-
	selecionar_pre_jogo(DiaAtual, 'Manha (Pre-jogo)', Cidade, EstId,
		RegiaoEst, [futebol, estadio, gastronomia, turismo],
		CtxTorcida, Usadas, Usadas1, AtivPre),
	selecionar_pos_jogo(DiaAtual, 'Noite (Pos-jogo)', Cidade, RegiaoEst,
		[gastronomia, turismo], leve, CtxTorcida, Usadas1, UsadasFim,
		AtivPos).

% Turno NOITE: manha leve, pre-jogo proximo ao estadio a tarde, jogo a noite
montar_grade_dia_jogo(noite, DiaAtual, Cidade, EstId, RegiaoEst, _,
	CtxTorcida, AtivJogo, Usadas, UsadasFim,
	[AtivManha, AtivTarde, AtivJogo]) :-
	selecionar_pre_jogo_manha(DiaAtual, 'Manha (Pre-jogo)', Cidade,
		RegiaoEst, [turismo, gastronomia, futebol, estadio],
		CtxTorcida, Usadas, Usadas1, AtivManha),
	selecionar_pre_jogo(DiaAtual, 'Tarde (Pre-jogo)', Cidade, EstId,
		RegiaoEst, [futebol, estadio, gastronomia, turismo],
		CtxTorcida, Usadas1, UsadasFim, AtivTarde).

selecionar_pre_jogo_manha(_, Turno, Cidade, _, Categorias, CtxTorcida,
	Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	member(Cat, Categorias),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_pre_jogo_permitido(Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
selecionar_pre_jogo_manha(DiaAtual, Turno, _, RegiaoEst, _, _, Usadas,
	[FallbackId|Usadas],
	atividade(FallbackId, Turno, descanso,
		'Passeio leve e almoco tranquilo antes do pre-jogo',
		gastronomia, baixo, RegiaoEst)) :-
	atomic_list_concat([descanso_manha_d, DiaAtual, '_', Turno],
		FallbackId).

% Prioridade 1 no pre-jogo: esquenta/concentracao da propria torcida TimeRef
selecionar_pre_jogo(_, Turno, Cidade, _, _, _,
	ctx_torcida(TimeRef, Mandante, Visitante), Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	atracao_torcida(Id, TimeRef, esquenta_torcida),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_pre_jogo_permitido(Esf),
	atracao_compativel_torcida(Id,
		ctx_torcida(TimeRef, Mandante, Visitante)),
	nao(member(Id, Usadas)),
	!.
% Prioridade 2 no pre-jogo: atracao na regiao ou proxima ao estadio da partida
selecionar_pre_jogo(_, Turno, Cidade, EstId, RegiaoEst, Categorias,
	CtxTorcida, Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	member(Cat, Categorias),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	proxima_ou_mesma_regiao(Id, Cidade, EstId, Regiao, RegiaoEst),
	esforco_pre_jogo_permitido(Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
% Prioridade 3 no pre-jogo: qualquer atracao compativel leve/media na cidade
selecionar_pre_jogo(_, Turno, Cidade, _, _, Categorias, CtxTorcida,
	Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	member(Cat, Categorias),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_pre_jogo_permitido(Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
selecionar_pre_jogo(DiaAtual, Turno, _, _, RegiaoEst, _, _, Usadas,
	[FallbackId|Usadas],
	atividade(FallbackId, Turno, descanso,
		'Caminhada leve e almoco proximo ao estadio',
		gastronomia, baixo, RegiaoEst)) :-
	atomic_list_concat([descanso_pre_d, DiaAtual, '_', Turno],
		FallbackId).

proxima_ou_mesma_regiao(_, _, _, Regiao, RegiaoEst) :-
	Regiao == RegiaoEst,
	!.
proxima_ou_mesma_regiao(Id, Cidade, EstId, _, _) :-
	atracao_proxima_estadio(Id, Cidade, EstId).

selecionar_pos_jogo(_, Turno, Cidade, _, Categorias, Limite, CtxTorcida,
	Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	member(Cat, Categorias),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_compativel(Limite, Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
selecionar_pos_jogo(DiaAtual, Turno, _, RegiaoEst, _, _, _, Usadas,
	[FallbackId|Usadas],
	atividade(FallbackId, Turno, descanso,
		'Jantar leve e retorno tranquilo ao hotel apos a partida',
		gastronomia, baixo, RegiaoEst)) :-
	atomic_list_concat([descanso_pos_d, DiaAtual, '_', Turno],
		FallbackId).

montar_dia_regular(1, Cidade, EstId, RegiaoEst, OrdemCats, LimiteNoite,
	CtxTorcida, Usadas, UsadasFim, [Ativ1, Ativ2]) :-
	!,
	selecionar_atracao_prioritaria(1, Cidade, EstId, RegiaoEst,
		[estadio, futebol|OrdemCats], livre, 'Manha', CtxTorcida,
		Usadas, Usadas1, Ativ1),
	selecionar_atracao_prioritaria(1, Cidade, EstId, RegiaoEst,
		OrdemCats, LimiteNoite, 'Tarde / Noite', CtxTorcida,
		Usadas1, UsadasFim, Ativ2).
montar_dia_regular(DiaAtual, Cidade, EstId, RegiaoEst, OrdemCats,
	LimiteNoite, CtxTorcida, Usadas, UsadasFim, [Ativ1, Ativ2]) :-
	selecionar_atracao_prioritaria(DiaAtual, Cidade, EstId, RegiaoEst,
		OrdemCats, livre, 'Manha', CtxTorcida, Usadas, Usadas1,
		Ativ1),
	rotacionar_lista(OrdemCats, OrdemCats2),
	selecionar_atracao_prioritaria(DiaAtual, Cidade, EstId, RegiaoEst,
		OrdemCats2, LimiteNoite, 'Tarde / Noite', CtxTorcida,
		Usadas1, UsadasFim, Ativ2).

rotacionar_lista([], []).
rotacionar_lista([H|T], Rot) :-
	append(T, [H], Rot).

% Para categorias estadio/futebol, prioriza regiao do estadio e respeita torcida
selecionar_atracao_prioritaria(_, Cidade, EstId, RegiaoEst, [Cat|_],
	LimiteEsforco, Turno, CtxTorcida, Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	categoria_estadio_futebol(Cat),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	proxima_ou_mesma_regiao(Id, Cidade, EstId, Regiao, RegiaoEst),
	esforco_compativel(LimiteEsforco, Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
selecionar_atracao_prioritaria(_, Cidade, _, _, [Cat|_], LimiteEsforco,
	Turno, CtxTorcida, Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_compativel(LimiteEsforco, Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
selecionar_atracao_prioritaria(DiaAtual, Cidade, EstId, RegiaoEst,
	[_|RestoCats], LimiteEsforco, Turno, CtxTorcida, Usadas,
	NovasUsadas, Ativ) :-
	selecionar_atracao_prioritaria(DiaAtual, Cidade, EstId, RegiaoEst,
		RestoCats, LimiteEsforco, Turno, CtxTorcida, Usadas,
		NovasUsadas, Ativ).
selecionar_atracao_prioritaria(_, Cidade, _, _, [], LimiteEsforco, Turno,
	CtxTorcida, Usadas, [Id|Usadas],
	atividade(Id, Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_compativel(LimiteEsforco, Esf),
	atracao_compativel_torcida(Id, CtxTorcida),
	nao(member(Id, Usadas)),
	!.
selecionar_atracao_prioritaria(DiaAtual, _, _, RegiaoEst, [], _, Turno,
	_, Usadas, [FallbackId|Usadas],
	atividade(FallbackId, Turno, descanso,
		'Tempo livre para explorar cafe local ou descansar',
		gastronomia, baixo, RegiaoEst)) :-
	atomic_list_concat([descanso_reg_d, DiaAtual, '_', Turno],
		FallbackId).

esforco_compativel(livre, _).
esforco_compativel(sem_alto, Esf) :-
	esforco_pre_jogo_permitido(Esf).
esforco_compativel(leve, Esf) :-
	esforco_leve(Esf).

% Auditoria 1: nenhuma atividade de esforco alto antes do jogo no DiaJogo
roteiro_respeita_esforco([], _) :- !.
roteiro_respeita_esforco([dia_roteiro(Dia, _, Ativs)|Resto], DiaJogo) :-
	Dia =:= DiaJogo,
	!,
	sem_esforco_alto_antes_do_jogo(Ativs),
	roteiro_respeita_esforco(Resto, DiaJogo).
roteiro_respeita_esforco([_|Resto], DiaJogo) :-
	roteiro_respeita_esforco(Resto, DiaJogo).

sem_esforco_alto_antes_do_jogo([]).
sem_esforco_alto_antes_do_jogo([atividade(_, _, jogo, _, _, _, _)|_]) :-
	!.
sem_esforco_alto_antes_do_jogo([atividade(_, _, _, _, _, Esf, _)|Resto]) :-
	\+ Esf = alto,
	sem_esforco_alto_antes_do_jogo(Resto).

% Auditoria 2: todos os dias 1..Dias presentes sem lacunas e com atividades
roteiro_cobre_dias(Roteiro, Dias) :-
	roteiro_cobre_dias_seq(Roteiro, 1, Dias).

roteiro_cobre_dias_seq([], DiaEsperado, Dias) :-
	DiaEsperado is Dias + 1.
roteiro_cobre_dias_seq([dia_roteiro(Dia, _, [_|_])|Resto],
	DiaEsperado, Dias) :-
	Dia =:= DiaEsperado,
	Dia =< Dias,
	ProxDia is DiaEsperado + 1,
	roteiro_cobre_dias_seq(Resto, ProxDia, Dias).

% Auditoria 3: nenhuma atracao duplicada em todo o roteiro
roteiro_sem_duplicacoes(Roteiro) :-
	extrair_ids_roteiro(Roteiro, Ids),
	lista_sem_duplicatas(Ids).

% Auditoria 4: nenhuma atracao de torcida rival ou adversaria no roteiro
roteiro_respeita_torcida(Roteiro, TimeFav, PartidaId) :-
	partida(PartidaId, _, _, Mandante, Visitante, _, _, _, _, _),
	clube_torcida_referencia(TimeFav, Mandante, TimeRef),
	CtxTorcida = ctx_torcida(TimeRef, Mandante, Visitante),
	extrair_ids_roteiro(Roteiro, Ids),
	todos_ids_respeitam_torcida(Ids, CtxTorcida).

todos_ids_respeitam_torcida([], _).
todos_ids_respeitam_torcida([Id|Resto], CtxTorcida) :-
	atracao_compativel_torcida(Id, CtxTorcida),
	todos_ids_respeitam_torcida(Resto, CtxTorcida).

extrair_ids_roteiro([], []).
extrair_ids_roteiro([dia_roteiro(_, _, Ativs)|Resto], TodosIds) :-
	extrair_ids_atividades(Ativs, IdsDia),
	extrair_ids_roteiro(Resto, IdsResto),
	append(IdsDia, IdsResto, TodosIds).

extrair_ids_atividades([], []).
extrair_ids_atividades([atividade(Id, _, _, _, _, _, _)|Resto],
	[Id|RestoIds]) :-
	extrair_ids_atividades(Resto, RestoIds).

% ======================================================================
% 7. ORQUESTRADOR PRINCIPAL DO MOTOR LOGICO
% ======================================================================

planejar_viagem(Orcamento, DataInicio, Dias, Prefs, Ranking, Roteiro,
	Justificativas, Rebaixados, Descartados, DiagnosticoBusca) :-
	Prefs = preferencias(TimeFav, ModoTime, _, _, _),
	ranquear_destinos(Orcamento, DataInicio, Dias, Prefs, Ranking),
	diagnosticar_busca(Ranking, Orcamento, DataInicio, Dias, Prefs,
		DiagnosticoBusca),
	diagnosticar_descartados(Orcamento, DataInicio, Dias, TimeFav,
		ModoTime, Descartados),
	justificar_escolha(Ranking, Prefs, Orcamento, Dias, Justificativas),
	justificar_rebaixados(Ranking, Rebaixados),
	gerar_roteiro_melhor(Ranking, Dias, Prefs, Roteiro).

gerar_roteiro_melhor([], _, _, []).
gerar_roteiro_melhor([avaliacao(_, Cidade, PartidaId, DiaJogo, _, _)|_],
	Dias, Prefs, Roteiro) :-
	montar_roteiro(Cidade, PartidaId, DiaJogo, Dias, Prefs, Roteiro).

% ======================================================================
% 8. SERIALIZACAO JSON PURA EM PROLOG (SEM DEPENDENCIAS EXTERNAS)
% ======================================================================

executar_planejamento_json(Orcamento, DataInicio, Dias, TimeFav,
	ModoTime, PesoFut, PesoTur, PesoGas) :-
	Prefs = preferencias(TimeFav, ModoTime, PesoFut, PesoTur, PesoGas),
	planejar_viagem(Orcamento, DataInicio, Dias, Prefs, Ranking,
		Roteiro, Justificativas, Rebaixados, Descartados,
		DiagnosticoBusca),
	status_esforco(Ranking, Roteiro, RegraEsforcoOk),
	status_dias_completos(Ranking, Roteiro, Dias, DiasOk),
	status_sem_duplicacoes(Roteiro, SemDupOk),
	status_torcida(Ranking, Roteiro, TimeFav, TorcidaOk),
	write('{'),
	write('"status":"ok",'),
	write('"modo_time":'), json_string(ModoTime),
	write(',"regra_esforco_pre_jogo_ok":'), json_bool(RegraEsforcoOk),
	write(',"roteiro_dias_completos_ok":'), json_bool(DiasOk),
	write(',"roteiro_sem_duplicacoes_ok":'), json_bool(SemDupOk),
	write(',"roteiro_torcida_compativel_ok":'), json_bool(TorcidaOk),
	write(',"diagnostico_busca":'),
	json_lista_motivos(DiagnosticoBusca),
	write(',"ranking":'),
	json_lista_ranking(Ranking, 1),
	write(',"roteiro":'),
	json_lista_roteiro(Roteiro),
	write(',"justificativas":'),
	json_lista_motivos(Justificativas),
	write(',"rebaixados":'),
	json_lista_rebaixados(Rebaixados),
	write(',"descartados":'),
	json_lista_descartados(Descartados),
	write('}'),
	nl.

status_esforco([], _, true) :- !.
status_esforco([avaliacao(_, _, _, DiaJogo, _, _)|_], Roteiro, true) :-
	roteiro_respeita_esforco(Roteiro, DiaJogo),
	!.
status_esforco(_, _, false).

status_dias_completos([], _, _, true) :- !.
status_dias_completos([_|_], Roteiro, Dias, true) :-
	roteiro_cobre_dias(Roteiro, Dias),
	!.
status_dias_completos(_, _, _, false).

status_sem_duplicacoes(Roteiro, true) :-
	roteiro_sem_duplicacoes(Roteiro),
	!.
status_sem_duplicacoes(_, false).

status_torcida([], _, _, true) :- !.
status_torcida([avaliacao(_, _, PartidaId, _, _, _)|_], Roteiro,
	TimeFav, true) :-
	roteiro_respeita_torcida(Roteiro, TimeFav, PartidaId),
	!.
status_torcida(_, _, _, false).

executar_roteiro_json(Cidade, PartidaId, DiaJogo, Dias, TimeFav,
	ModoTime, PesoFut, PesoTur, PesoGas) :-
	Prefs = preferencias(TimeFav, ModoTime, PesoFut, PesoTur, PesoGas),
	montar_roteiro(Cidade, PartidaId, DiaJogo, Dias, Prefs, Roteiro),
	status_esforco_roteiro(Roteiro, DiaJogo, RegraEsforcoOk),
	status_dias_roteiro(Roteiro, Dias, DiasOk),
	status_sem_duplicacoes(Roteiro, SemDupOk),
	status_torcida_roteiro(Roteiro, TimeFav, PartidaId, TorcidaOk),
	write('{'),
	write('"status":"ok",'),
	write('"regra_esforco_pre_jogo_ok":'), json_bool(RegraEsforcoOk),
	write(',"roteiro_dias_completos_ok":'), json_bool(DiasOk),
	write(',"roteiro_sem_duplicacoes_ok":'), json_bool(SemDupOk),
	write(',"roteiro_torcida_compativel_ok":'), json_bool(TorcidaOk),
	write(',"roteiro":'),
	json_lista_roteiro(Roteiro),
	write('}'),
	nl.

status_esforco_roteiro(Roteiro, DiaJogo, true) :-
	roteiro_respeita_esforco(Roteiro, DiaJogo),
	!.
status_esforco_roteiro(_, _, false).

status_dias_roteiro(Roteiro, Dias, true) :-
	roteiro_cobre_dias(Roteiro, Dias),
	!.
status_dias_roteiro(_, _, false).

status_torcida_roteiro(Roteiro, TimeFav, PartidaId, true) :-
	roteiro_respeita_torcida(Roteiro, TimeFav, PartidaId),
	!.
status_torcida_roteiro(_, _, _, false).

% ======================================================================
% 7B. CENARIOS RAPIDOS DERIVADOS DECLARATIVAMENTE DOS 380 JOGOS DA BASE
% ======================================================================

coletar_cenarios_rapidos(Cenarios) :-
	coletar_cenarios_por_tipo(
		[norte_final, nordeste_classico, centro_oeste_bsb,
		 sudeste_classico, sul_classico, bloqueio_rigido,
		 turno_manha],
		Cenarios).

coletar_cenarios_por_tipo([], []).
coletar_cenarios_por_tipo([Tipo|Resto], [Cenario|Outros]) :-
	selecionar_cenario_rapido(Tipo, Cenario),
	!,
	coletar_cenarios_por_tipo(Resto, Outros).
coletar_cenarios_por_tipo([_|Resto], Outros) :-
	coletar_cenarios_por_tipo(Resto, Outros).

% 1. Norte: jogo de final (Rodada 38) na regiao Norte
selecionar_cenario_rapido(norte_final,
	cenario(norte_final, 'Norte', PId, Cid, Mand,
		obrigatorio, 3, Orc, DataIni, 5, 4, 4, false)) :-
	cidade(Cid, _, _, norte, _, _, _, _),
	partida(PId, Cid, _, Mand, _, DataP, _, _, _, _),
	tipo_jogo_partida(PId, final),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(Cid, 3, PId, CustoReal),
	OrcBruto is CustoReal + 250,
	arredondar_centena_acima(OrcBruto, Orc).

% 2. Nordeste: classico estadual na regiao Nordeste
selecionar_cenario_rapido(nordeste_classico,
	cenario(nordeste_classico, 'Nordeste', PId, Cid, Mand,
		preferencial, 3, Orc, DataIni, 5, 4, 5, false)) :-
	cidade(Cid, _, _, nordeste, _, _, _, _),
	partida(PId, Cid, _, Mand, _, DataP, _, _, _, _),
	tipo_jogo_partida(PId, classico),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(Cid, 3, PId, CustoReal),
	OrcBruto is CustoReal + 250,
	arredondar_centena_acima(OrcBruto, Orc).

% 3. Centro-Oeste: partida real na regiao Centro-Oeste
selecionar_cenario_rapido(centro_oeste_bsb,
	cenario(centro_oeste_bsb, 'Centro-Oeste', PId, Cid, Mand,
		obrigatorio, 3, Orc, DataIni, 5, 4, 3, false)) :-
	cidade(Cid, _, _, centro_oeste, _, _, _, _),
	partida(PId, Cid, _, Mand, _, DataP, _, _, _, _),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(Cid, 3, PId, CustoReal),
	OrcBruto is CustoReal + 250,
	arredondar_centena_acima(OrcBruto, Orc).

% 4. Sudeste: classico no Maracana (com filtro de torcida rival)
selecionar_cenario_rapido(sudeste_classico,
	cenario(sudeste_classico, 'Sudeste', PId, rio_de_janeiro,
		flamengo, obrigatorio, 3, Orc, DataIni, 5, 4, 3, false)) :-
	partida(PId, rio_de_janeiro, maracana, Mand, Vis, DataP, _, _,
		_, _),
	time_participa_partida(flamengo, Mand, Vis),
	tipo_jogo_partida(PId, classico),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(rio_de_janeiro, 3, PId, CustoReal),
	OrcBruto is CustoReal + 350,
	arredondar_centena_acima(OrcBruto, Orc).

% 5. Sul: classico estadual na regiao Sul
selecionar_cenario_rapido(sul_classico,
	cenario(sul_classico, 'Sul', PId, Cid, Mand,
		preferencial, 3, Orc, DataIni, 5, 4, 4, false)) :-
	cidade(Cid, _, _, sul, _, _, _, _),
	partida(PId, Cid, _, Mand, _, DataP, _, _, _, _),
	tipo_jogo_partida(PId, classico),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(Cid, 3, PId, CustoReal),
	OrcBruto is CustoReal + 250,
	arredondar_centena_acima(OrcBruto, Orc).

% 6. Bloqueio rigido: classico real acima do orcamento (sem substituir clube)
selecionar_cenario_rapido(bloqueio_rigido,
	cenario(bloqueio_rigido, 'Bloqueio Rigido', PId, rio_de_janeiro,
		flamengo, obrigatorio, 3, Orc, DataIni, 5, 4, 3, true)) :-
	partida(PId, rio_de_janeiro, maracana, Mand, Vis, DataP, _, _,
		_, _),
	time_participa_partida(flamengo, Mand, Vis),
	tipo_jogo_partida(PId, classico),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(rio_de_janeiro, 3, PId, CustoReal),
	OrcBruto is CustoReal - 800,
	arredondar_centena_acima(OrcBruto, OrcArred),
	limitar_valor(OrcArred, 1200, 2200, Orc).

% 7. Turno Manha: partida real matinal (Hora < 13) em viagem curta de 2 dias
selecionar_cenario_rapido(turno_manha,
	cenario(turno_manha, 'Turno Manha', PId, Cid, Mand,
		obrigatorio, 2, Orc, DataIni, 5, 3, 4, false)) :-
	partida(PId, Cid, _, Mand, _, DataP, horario(Hora, _), _, _, _),
	cidade(Cid, _, _, _, _, _, DurMin, _),
	DurMin =< 2,
	classificar_turno_jogo(Hora, manha),
	!,
	recuar_um_dia(DataP, DataIni),
	custo_viagem(Cid, 2, PId, CustoReal),
	OrcBruto is CustoReal + 250,
	arredondar_centena_acima(OrcBruto, Orc).

exportar_catalogo_json :-
	findall(c(Id, Nome, UF, Reg, Desloc, Diaria, DurMin, Perfil),
		cidade(Id, Nome, UF, Reg, Desloc, Diaria, DurMin, Perfil),
		Cidades),
	findall(cl(Id, Nome, Cid),
		clube(Id, Nome, Cid, _),
		Clubes),
	findall(p(Id, Cid, Est, Mand, Vis, Data, Hor, Rod, Base),
		partida(Id, Cid, Est, Mand, Vis, Data, Hor, Rod, _, Base),
		Partidas),
	coletar_cenarios_rapidos(Cenarios),
	write('{'),
	write('"cidades":'),
	json_lista_cidades(Cidades),
	write(',"clubes":'),
	json_lista_clubes(Clubes),
	write(',"partidas":'),
	json_lista_partidas(Partidas),
	write(',"cenarios_rapidos":'),
	json_lista_cenarios(Cenarios),
	write('}'),
	nl.

json_bool(true) :- write('true').
json_bool(false) :- write('false').

json_string(Atomo) :-
	write('"'),
	atom_codes(Atomo, Codigos),
	json_escrever_codigos(Codigos),
	write('"').

json_escrever_codigos([]).
json_escrever_codigos([34|T]) :-
	!,
	write('\\"'),
	json_escrever_codigos(T).
json_escrever_codigos([92|T]) :-
	!,
	write('\\\\'),
	json_escrever_codigos(T).
json_escrever_codigos([10|T]) :-
	!,
	write('\\n'),
	json_escrever_codigos(T).
json_escrever_codigos([13|T]) :-
	!,
	write('\\r'),
	json_escrever_codigos(T).
json_escrever_codigos([9|T]) :-
	!,
	write('\\t'),
	json_escrever_codigos(T).
json_escrever_codigos([C|T]) :-
	put_code(C),
	json_escrever_codigos(T).

json_lista_cidades(Lista) :-
	write('['),
	json_itens_cidades(Lista),
	write(']').

json_itens_cidades([]).
json_itens_cidades([X]) :-
	!,
	json_item_cidade(X).
json_itens_cidades([X|T]) :-
	json_item_cidade(X),
	write(','),
	json_itens_cidades(T).

json_item_cidade(c(Id, Nome, UF, Reg, Desloc, Diaria, DurMin, Perfil)) :-
	nome_regiao(Reg, NomeReg),
	write('{"id":'), json_string(Id),
	write(',"nome":'), json_string(Nome),
	write(',"uf":'), json_string(UF),
	write(',"regiao":'), json_string(Reg),
	write(',"regiao_nome":'), json_string(NomeReg),
	write(',"custo_deslocamento":'), write(Desloc),
	write(',"custo_diaria":'), write(Diaria),
	write(',"duracao_minima":'), write(DurMin),
	write(',"perfil":'), json_string(Perfil),
	write('}').

json_lista_clubes(Lista) :-
	write('['),
	json_itens_clubes(Lista),
	write(']').

json_itens_clubes([]).
json_itens_clubes([X]) :-
	!,
	json_item_clube(X).
json_itens_clubes([X|T]) :-
	json_item_clube(X),
	write(','),
	json_itens_clubes(T).

json_item_clube(cl(Id, Nome, Cid)) :-
	cidade(Cid, NomeCid, _, Reg, _, _, _, _),
	nome_regiao(Reg, NomeReg),
	write('{"id":'), json_string(Id),
	write(',"nome":'), json_string(Nome),
	write(',"cidade_id":'), json_string(Cid),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"regiao":'), json_string(Reg),
	write(',"regiao_nome":'), json_string(NomeReg),
	write('}').

json_lista_partidas(Lista) :-
	write('['),
	json_itens_partidas(Lista),
	write(']').

json_itens_partidas([]).
json_itens_partidas([X]) :-
	!,
	json_item_partida(X).
json_itens_partidas([X|T]) :-
	json_item_partida(X),
	write(','),
	json_itens_partidas(T).

json_item_partida(p(Id, Cid, Est, Mand, Vis, Data, Hor, Rod, Base)) :-
	cidade(Cid, NomeCid, UF, Reg, _, _, _, _),
	nome_regiao(Reg, NomeReg),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	estadio(Est, NomeEst, _, _, _, _),
	Hor = horario(Hora, _),
	classificar_turno_jogo(Hora, TurnoJogo),
	tipo_jogo_partida(Id, Tipo),
	nome_tipo_jogo(Tipo, RotuloTipo),
	preco_ingresso_dinamico(Id, IngFinal, AdicIng),
	acrescimo_evento_viagem(Id, _, AdicDem, AcrescTotal),
	formatar_data(Data, DataBr),
	formatar_data_iso(Data, DataIso),
	formatar_horario(Hor, HorStr),
	write('{"id":'), json_string(Id),
	write(',"cidade_id":'), json_string(Cid),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"regiao_nome":'), json_string(NomeReg),
	write(',"rodada":'), write(Rod),
	write(',"data":'), json_string(DataBr),
	write(',"data_iso":'), json_string(DataIso),
	write(',"mandante":'), json_string(NomeM),
	write(',"visitante":'), json_string(NomeV),
	write(',"horario":'), json_string(HorStr),
	write(',"turno_jogo":'), json_string(TurnoJogo),
	write(',"estadio":'), json_string(NomeEst),
	write(',"tipo_jogo":'), json_string(Tipo),
	write(',"tipo_jogo_rotulo":'), json_string(RotuloTipo),
	write(',"custo_ingresso_base":'), write(Base),
	write(',"acrescimo_ingresso":'), write(AdicIng),
	write(',"acrescimo_demanda":'), write(AdicDem),
	write(',"acrescimo_total":'), write(AcrescTotal),
	write(',"custo_ingresso":'), write(IngFinal),
	write('}').

json_lista_cenarios(Lista) :-
	write('['),
	json_itens_cenarios(Lista),
	write(']').

json_itens_cenarios([]).
json_itens_cenarios([X]) :-
	!,
	json_item_cenario(X).
json_itens_cenarios([X|T]) :-
	json_item_cenario(X),
	write(','),
	json_itens_cenarios(T).

json_item_cenario(cenario(Id, Tag, PId, Cid, TimeFav, ModoTime, Dias,
	Orc, DataIni, PF, PT, PG, EhBloqueio)) :-
	cidade(Cid, NomeCid, UF, Reg, _, _, _, _),
	nome_regiao(Reg, NomeReg),
	partida(PId, Cid, Est, Mand, Vis, DataP, Hor, Rodada, _, _),
	Hor = horario(Hora, _),
	classificar_turno_jogo(Hora, TurnoJogo),
	tipo_jogo_partida(PId, TipoJogo),
	nome_tipo_jogo(TipoJogo, RotuloTipo),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	clube(TimeFav, NomeFav, _, _),
	estadio(Est, NomeEst, _, _, _, _),
	custo_viagem(Cid, Dias, PId, CustoEst),
	formatar_data(DataP, DataBr),
	formatar_data_iso(DataP, DataJogoIso),
	formatar_data_iso(DataIni, DataIniIso),
	formatar_horario(Hor, HorStr),
	texto_cenario_titulo(EhBloqueio, NomeM, NomeV, NomeCid, Titulo),
	texto_cenario_subtitulo(EhBloqueio, Rodada, NomeEst, DataBr, HorStr,
		RotuloTipo, Orc, CustoEst, Dias, NomeFav, Subtitulo),
	write('{"id":'), json_string(Id),
	write(',"tag":'), json_string(Tag),
	write(',"eh_bloqueio":'), json_bool(EhBloqueio),
	write(',"partida_id":'), json_string(PId),
	write(',"titulo":'), json_string(Titulo),
	write(',"subtitulo":'), json_string(Subtitulo),
	write(',"cidade_id":'), json_string(Cid),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"regiao_nome":'), json_string(NomeReg),
	write(',"rodada":'), write(Rodada),
	write(',"mandante":'), json_string(NomeM),
	write(',"visitante":'), json_string(NomeV),
	write(',"estadio":'), json_string(NomeEst),
	write(',"data":'), json_string(DataBr),
	write(',"data_jogo_iso":'), json_string(DataJogoIso),
	write(',"horario":'), json_string(HorStr),
	write(',"turno_jogo":'), json_string(TurnoJogo),
	write(',"tipo_jogo":'), json_string(TipoJogo),
	write(',"tipo_jogo_rotulo":'), json_string(RotuloTipo),
	write(',"custo_estimado":'), write(CustoEst),
	write(',"params":{'),
	write('"orcamento":'), write(Orc),
	write(',"data_inicio":'), json_string(DataIniIso),
	write(',"dias":'), write(Dias),
	write(',"time_favorito":'), json_string(TimeFav),
	write(',"modo_time":'), json_string(ModoTime),
	write(',"peso_futebol":'), write(PF),
	write(',"peso_turismo":'), write(PT),
	write(',"peso_gastronomia":'), write(PG),
	write('}}').

texto_cenario_titulo(true, NomeM, NomeV, NomeCid, Titulo) :-
	!,
	atomic_list_concat([NomeM, ' x ', NomeV, ' acima do orcamento (',
		NomeCid, ')'], Titulo).
texto_cenario_titulo(false, NomeM, NomeV, NomeCid, Titulo) :-
	atomic_list_concat([NomeM, ' x ', NomeV, ' em ', NomeCid], Titulo).

texto_cenario_subtitulo(true, Rodada, NomeEst, DataBr, HorStr,
	RotuloTipo, Orc, CustoEst, Dias, NomeFav, Sub) :-
	!,
	atomic_list_concat(['R', Rodada, ' (', RotuloTipo, ') • ', NomeEst,
		' • ', DataBr, ' ', HorStr, ' • ', NomeFav,
		' obrigatorio com R$ ', Orc, ' (custo R$ ', CustoEst, ', ',
		Dias, ' dias)'], Sub).
texto_cenario_subtitulo(false, Rodada, NomeEst, DataBr, HorStr,
	RotuloTipo, Orc, _, Dias, _, Sub) :-
	atomic_list_concat(['R', Rodada, ' (', RotuloTipo, ') • ', NomeEst,
		' • ', DataBr, ' ', HorStr, ' • R$ ', Orc, ' • ', Dias,
		' dias'], Sub).

json_lista_ranking(Lista, PosIni) :-
	write('['),
	json_itens_ranking(Lista, PosIni),
	write(']').

json_itens_ranking([], _).
json_itens_ranking([X], Pos) :-
	!,
	json_item_ranking(X, Pos).
json_itens_ranking([X|T], Pos) :-
	json_item_ranking(X, Pos),
	write(','),
	ProxPos is Pos + 1,
	json_itens_ranking(T, ProxPos).

json_item_ranking(avaliacao(Score, Cidade, PartidaId, DiaJogo, Custo,
	detalhes(PtsTime, PtsPart, PtsFut, PtsTur, PtsGas, PtsEcon)), Pos) :-
	cidade(Cidade, NomeCid, UF, Reg, _, _, DurMin, Perfil),
	nome_regiao(Reg, NomeReg),
	partida(PartidaId, Cidade, Est, Mand, Vis, Data, Hor, Rodada,
		_, Base),
	tipo_jogo_partida(PartidaId, TipoJogo),
	Hor = horario(Hora, _),
	classificar_turno_jogo(Hora, TurnoJogo),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	estadio(Est, NomeEst, _, RegiaoEst, Cap, NotaEst),
	nome_tipo_jogo(TipoJogo, RotuloTipo),
	preco_ingresso_dinamico(PartidaId, IngFinal, AdicIng),
	acrescimo_evento_viagem(PartidaId, _, AdicDem, AcrescTotal),
	formatar_data(Data, DataBr),
	formatar_horario(Hor, HorStr),
	write('{"posicao":'), write(Pos),
	write(',"score":'), write(Score),
	write(',"cidade_id":'), json_string(Cidade),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"regiao":'), json_string(Reg),
	write(',"regiao_nome":'), json_string(NomeReg),
	write(',"duracao_minima":'), write(DurMin),
	write(',"perfil":'), json_string(Perfil),
	write(',"custo_estimado":'), write(Custo),
	write(',"dia_jogo":'), write(DiaJogo),
	write(',"partida":{'),
	write('"id":'), json_string(PartidaId),
	write(',"rodada":'), write(Rodada),
	write(',"mandante":'), json_string(NomeM),
	write(',"visitante":'), json_string(NomeV),
	write(',"data":'), json_string(DataBr),
	write(',"horario":'), json_string(HorStr),
	write(',"turno_jogo":'), json_string(TurnoJogo),
	write(',"estadio":'), json_string(NomeEst),
	write(',"regiao_estadio":'), json_string(RegiaoEst),
	write(',"capacidade":'), write(Cap),
	write(',"nota_estadio":'), write(NotaEst),
	write(',"tipo_jogo":'), json_string(TipoJogo),
	write(',"tipo_jogo_rotulo":'), json_string(RotuloTipo),
	write(',"custo_ingresso_base":'), write(Base),
	write(',"acrescimo_ingresso":'), write(AdicIng),
	write(',"acrescimo_demanda":'), write(AdicDem),
	write(',"acrescimo_total":'), write(AcrescTotal),
	write(',"custo_ingresso":'), write(IngFinal),
	write('},"detalhes_score":{'),
	write('"time_favorito":'), write(PtsTime),
	write(',"importancia_partida":'), write(PtsPart),
	write(',"futebol_estadio":'), write(PtsFut),
	write(',"turismo":'), write(PtsTur),
	write(',"gastronomia":'), write(PtsGas),
	write(',"economia":'), write(PtsEcon),
	write('}}').

json_lista_roteiro(Lista) :-
	write('['),
	json_itens_roteiro(Lista),
	write(']').

json_itens_roteiro([]).
json_itens_roteiro([X]) :-
	!,
	json_item_dia_roteiro(X).
json_itens_roteiro([X|T]) :-
	json_item_dia_roteiro(X),
	write(','),
	json_itens_roteiro(T).

json_item_dia_roteiro(dia_roteiro(Dia, Papel, Ativs)) :-
	write('{"dia":'), write(Dia),
	write(',"papel":'), json_string(Papel),
	write(',"atividades":'),
	json_lista_atividades(Ativs),
	write('}').

json_lista_atividades(Lista) :-
	write('['),
	json_itens_atividades(Lista),
	write(']').

json_itens_atividades([]).
json_itens_atividades([X]) :-
	!,
	json_item_atividade(X).
json_itens_atividades([X|T]) :-
	json_item_atividade(X),
	write(','),
	json_itens_atividades(T).

json_item_atividade(atividade(Id, Turno, Tipo, Nome, Cat, Esf, Regiao)) :-
	write('{"id":'), json_string(Id),
	write(',"turno":'), json_string(Turno),
	write(',"tipo":'), json_string(Tipo),
	write(',"nome":'), json_string(Nome),
	write(',"categoria":'), json_string(Cat),
	write(',"esforco":'), json_string(Esf),
	write(',"regiao":'), json_string(Regiao),
	json_extras_atracao(Id),
	write('}').

json_extras_atracao(Id) :-
	atracao_csv(Id, _, _, Municipio, ForaSede, _, _, Subcat, _,
		DistKm, TempoMin, PrecoBrl, Bairro),
	!,
	write(',"municipio":'), json_string(Municipio),
	write(',"fora_municipio_sede":'), json_string(ForaSede),
	write(',"subcategoria":'), json_string(Subcat),
	write(',"distancia_min_km":'), write(DistKm),
	write(',"tempo_estimado_min":'), write(TempoMin),
	write(',"preco_entrada_brl":'), write(PrecoBrl),
	write(',"bairro_regiao":'), json_string(Bairro).
json_extras_atracao(Id) :-
	atracao_torcida(Id, Clube, TipoVinc),
	!,
	clube(Clube, NomeClube, _, _),
	write(',"clube_vinculado":'), json_string(NomeClube),
	write(',"tipo_vinculo":'), json_string(TipoVinc).
json_extras_atracao(_).

json_lista_motivos(Lista) :-
	write('['),
	json_itens_motivos(Lista),
	write(']').

json_itens_motivos([]).
json_itens_motivos([X]) :-
	!,
	json_item_motivo(X).
json_itens_motivos([X|T]) :-
	json_item_motivo(X),
	write(','),
	json_itens_motivos(T).

json_item_motivo(motivo(Codigo, Texto)) :-
	write('{"codigo":'), json_string(Codigo),
	write(',"texto":'), json_string(Texto),
	write('}').

json_lista_rebaixados(Lista) :-
	write('['),
	json_itens_rebaixados(Lista),
	write(']').

json_itens_rebaixados([]).
json_itens_rebaixados([X]) :-
	!,
	json_item_rebaixado(X).
json_itens_rebaixados([X|T]) :-
	json_item_rebaixado(X),
	write(','),
	json_itens_rebaixados(T).

json_item_rebaixado(rebaixado(Cidade, Score, Dif, Motivos)) :-
	cidade(Cidade, NomeCid, UF, Reg, _, _, _, _),
	nome_regiao(Reg, NomeReg),
	write('{"cidade_id":'), json_string(Cidade),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"regiao_nome":'), json_string(NomeReg),
	write(',"score":'), write(Score),
	write(',"diferenca_lider":'), write(Dif),
	write(',"motivos":'),
	json_lista_motivos(Motivos),
	write('}').

json_lista_descartados(Lista) :-
	write('['),
	json_itens_descartados(Lista),
	write(']').

json_itens_descartados([]).
json_itens_descartados([X]) :-
	!,
	json_item_descartado(X).
json_itens_descartados([X|T]) :-
	json_item_descartado(X),
	write(','),
	json_itens_descartados(T).

json_item_descartado(descartado(Cidade, CustoRef, Motivos)) :-
	cidade(Cidade, NomeCid, UF, Reg, _, _, DurMin, _),
	nome_regiao(Reg, NomeReg),
	write('{"cidade_id":'), json_string(Cidade),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"regiao_nome":'), json_string(NomeReg),
	write(',"custo_referencia":'), write(CustoRef),
	write(',"duracao_minima":'), write(DurMin),
	write(',"motivos":'),
	json_lista_motivos(Motivos),
	write('}').
