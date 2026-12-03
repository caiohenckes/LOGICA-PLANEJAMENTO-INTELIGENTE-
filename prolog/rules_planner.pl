% ======================================================================
% MatchTrip (Football Trip Planner) - Motor Logico em SWI-Prolog
% Estilo declarativo baseado na apostila MC336 / Clocksin & Mellish:
% - Unificacao, conjuncoes, aritmetica (is, =<, >=, <, >, =:=, =\=)
% - Recursao em listas ([H|T], member, append), acumuladores e findall
% - Negacao por corte-falha (nao/1 e \+) e uso criterioso de corte (!)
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
% 2. CALENDARIO E ARITMETICA DE DATAS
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

data_para_ordinal(data(Ano, Mes, Dia), Ordinal) :-
	dias_acumulados_mes(Mes, Acum),
	Ordinal is Ano * 365 + Acum + Dia.

partida_na_janela(PartidaId, DataInicio, Dias, DiaJogo) :-
	partida(PartidaId, _, DataPartida, _, _, _, _, _),
	data_para_ordinal(DataInicio, OrdInicio),
	data_para_ordinal(DataPartida, OrdPartida),
	OrdFim is OrdInicio + Dias - 1,
	OrdPartida >= OrdInicio,
	OrdPartida =< OrdFim,
	DiaJogo is OrdPartida - OrdInicio + 1.

% ======================================================================
% 3. RESTRICOES RIGIDAS (VIABILIDADE DE DESTINOS)
% ======================================================================

custo_viagem(Cidade, Dias, PartidaId, CustoTotal) :-
	cidade(Cidade, _, _, Desloc, Diaria, _, _),
	partida(PartidaId, Cidade, _, _, _, _, _, Importancia),
	custo_ingresso(Importancia, Ingresso),
	CustoTotal is Desloc + (Dias * Diaria) + Ingresso.

custo_minimo_base(Cidade, Dias, CustoMin) :-
	cidade(Cidade, _, _, Desloc, Diaria, _, _),
	custo_ingresso(regular, IngressoMin),
	CustoMin is Desloc + (Dias * Diaria) + IngressoMin.

viavel_orcamento(Custo, Orcamento) :- Custo =< Orcamento.

viavel_duracao(Cidade, Dias) :-
	cidade(Cidade, _, _, _, _, DuracaoMin, _),
	DuracaoMin =< Dias.

viavel_data(Cidade, DataInicio, Dias, PartidaId, DiaJogo) :-
	partida(PartidaId, Cidade, _, _, _, _, _, _),
	partida_na_janela(PartidaId, DataInicio, Dias, DiaJogo).

destino_viavel(Cidade, Orcamento, DataInicio, Dias,
	PartidaId, DiaJogo, Custo) :-
	viavel_duracao(Cidade, Dias),
	viavel_data(Cidade, DataInicio, Dias, PartidaId, DiaJogo),
	custo_viagem(Cidade, Dias, PartidaId, Custo),
	viavel_orcamento(Custo, Orcamento).

% ======================================================================
% 4. COMPATIBILIDADE, PONTUACAO E RANKING
% ======================================================================

bonus_time_favorito(nenhum, _, _, 0) :- !.
bonus_time_favorito(Time, Time, _, 35) :- !.
bonus_time_favorito(Time, _, Time, 28) :- !.
bonus_time_favorito(_, _, _, 0).

notas_futebol_cidade(Cidade, Estadio, [NotaEst|N12]) :-
	estadio(Estadio, _, Cidade, _, _, NotaEst),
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
	preferencias(TimeFav, PesoFut, PesoTur, PesoGas),
	ScoreTotal, Detalhes) :-
	partida(PartidaId, Cidade, _, Mandante, Visitante, _, Estadio, Imp),
	bonus_time_favorito(TimeFav, Mandante, Visitante, PtsTime),
	pontos_importancia(Imp, PtsPartida),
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
	destino_viavel(Cidade, Orcamento, DataInicio, Dias,
		PartidaId, DiaJogo, Custo),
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
	findall(C, cidade(C, _, _, _, _, _, _), Cidades),
	coletar_melhores_cidades(Cidades, Orcamento, DataInicio, Dias,
		Prefs, [], Avaliacoes),
	ordenar_avaliacoes(Avaliacoes, Ranking).

% ======================================================================
% 5. DIAGNOSTICO DE DESCARTES E JUSTIFICATIVAS LOGICAS
% ======================================================================

diagnosticar_descartados(Orcamento, DataInicio, Dias, Descartados) :-
	findall(C, cidade(C, _, _, _, _, _, _), Cidades),
	diagnosticar_lista_cidades(Cidades, Orcamento, DataInicio, Dias,
		Descartados).

diagnosticar_lista_cidades([], _, _, _, []).
diagnosticar_lista_cidades([Cidade|Resto], Orc, DataIni, Dias,
	[descartado(Cidade, CustoRef, Motivos)|Outros]) :-
	nao(destino_viavel(Cidade, Orc, DataIni, Dias, _, _, _)),
	!,
	custo_referencia_descarte(Cidade, DataIni, Dias, CustoRef),
	coletar_motivos_descarte(Cidade, Orc, DataIni, Dias, Motivos),
	diagnosticar_lista_cidades(Resto, Orc, DataIni, Dias, Outros).
diagnosticar_lista_cidades([_|Resto], Orc, DataIni, Dias, Outros) :-
	diagnosticar_lista_cidades(Resto, Orc, DataIni, Dias, Outros).

custo_partida_na_janela(Cidade, DataIni, Dias, Custo) :-
	viavel_data(Cidade, DataIni, Dias, PId, _),
	custo_viagem(Cidade, Dias, PId, Custo).

custo_referencia_descarte(Cidade, DataIni, Dias, MenorCusto) :-
	findall(Custo,
		custo_partida_na_janela(Cidade, DataIni, Dias, Custo),
		Custos),
	Custos \= [],
	!,
	menor_numero(Custos, MenorCusto).
custo_referencia_descarte(Cidade, _, Dias, CustoBase) :-
	custo_minimo_base(Cidade, Dias, CustoBase).

coletar_motivos_descarte(Cidade, Orc, DataIni, Dias, Motivos) :-
	motivo_duracao_lista(Cidade, Dias, M1),
	motivo_data_lista(Cidade, DataIni, Dias, M2),
	motivo_orcamento_lista(Cidade, Orc, DataIni, Dias, M3),
	append(M1, M2, M12),
	append(M12, M3, Motivos).

motivo_duracao_lista(Cidade, Dias,
	[motivo(duracao_insuficiente, Texto)]) :-
	cidade(Cidade, Nome, _, _, _, DurMin, _),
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
	cidade(Cidade, Nome, _, _, _, _, _),
	formatar_data(DataIni, DataStr),
	proxima_data_sugestao(Cidade, SugestaoStr),
	atomic_list_concat([Nome, ' nao possui partida agendada na janela ',
		'iniciada em ', DataStr, ' (', Dias, ' dias). ', SugestaoStr],
		Texto).
motivo_data_lista(_, _, _, []).

proxima_data_sugestao(Cidade, Texto) :-
	partida(_, Cidade, DataAlt, Mand, Vis, _, _, _),
	!,
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	formatar_data(DataAlt, DataAltStr),
	atomic_list_concat(['Partida disponivel em outra rodada: ',
		NomeM, ' x ', NomeV, ' em ', DataAltStr, '.'], Texto).
proxima_data_sugestao(_, 'Nenhuma partida cadastrada na base local.').

motivo_orcamento_lista(Cidade, Orc, DataIni, Dias,
	[motivo(orcamento_excedido, Texto)]) :-
	findall(Custo,
		custo_partida_na_janela(Cidade, DataIni, Dias, Custo),
		Custos),
	Custos \= [],
	menor_numero(Custos, MenorCusto),
	MenorCusto > Orc,
	!,
	Excesso is MenorCusto - Orc,
	cidade(Cidade, Nome, _, _, _, _, _),
	atomic_list_concat([Nome, ' tem jogo compativel na data, mas o ',
		'custo estimado de R$ ', MenorCusto, ' excede o orcamento de ',
		'R$ ', Orc, ' em R$ ', Excesso, '.'], Texto).
motivo_orcamento_lista(Cidade, Orc, DataIni, Dias,
	[motivo(orcamento_excedido, Texto)]) :-
	nao(viavel_data(Cidade, DataIni, Dias, _, _)),
	custo_minimo_base(Cidade, Dias, CustoMin),
	CustoMin > Orc,
	!,
	Excesso is CustoMin - Orc,
	cidade(Cidade, Nome, _, _, _, _, _),
	atomic_list_concat(['Mesmo com ingresso regular, o custo base de ',
		Nome, ' (R$ ', CustoMin, ') excede o orcamento em R$ ',
		Excesso, '.'], Texto).
motivo_orcamento_lista(_, _, _, _, []).

justificar_escolha([], _, _, _, []).
justificar_escolha([Melhor|Resto], Prefs, Orcamento, Dias,
	Justificativas) :-
	Melhor = avaliacao(Score, Cidade, PartidaId, DiaJogo, Custo,
		Detalhes),
	Detalhes = detalhes(PtsTime, _, PtsFut, PtsTur, PtsGas, _),
	cidade(Cidade, NomeCid, _, _, _, DurMin, _),
	partida(PartidaId, Cidade, DataP, Mand, Vis, _, EstId, Imp),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	estadio(EstId, NomeEst, _, _, _, _),
	nome_importancia(Imp, RotuloImp),
	formatar_data(DataP, DataPStr),
	Folga is Orcamento - Custo,
	atomic_list_concat([NomeCid, ' atendeu todas as restricoes rigidas: ',
		'custo estimado de R$ ', Custo, ' (folga de R$ ', Folga,
		' no orcamento) e duracao minima de ', DurMin, ' dias para ',
		Dias, ' dias disponiveis.'], TxtViab),
	atomic_list_concat(['Partida selecionada no Dia ', DiaJogo, ': ',
		NomeM, ' x ', NomeV, ' em ', DataPStr, ' no estadio ',
		NomeEst, ' (', RotuloImp, ').'], TxtPartida),
	MBase = [motivo(viabilidade_completa, TxtViab),
		motivo(partida_compativel, TxtPartida)],
	justificativa_time(Prefs, PtsTime, NomeM, NomeV, MTime),
	justificativa_pilar(PtsFut, PtsTur, PtsGas, MPilar),
	justificativa_lideranca(Score, Resto, MLider),
	append(MBase, MTime, A1),
	append(A1, MPilar, A2),
	append(A2, MLider, Justificativas).

justificativa_time(preferencias(TimeFav, _, _, _), PtsTime,
	NomeM, NomeV, [motivo(time_favorito, Texto)]) :-
	PtsTime > 0,
	!,
	clube(TimeFav, NomeFav, _, _),
	atomic_list_concat(['Seu time favorito (', NomeFav, ') entra em ',
		'campo em ', NomeM, ' x ', NomeV, ', adicionando +', PtsTime,
		' pontos ao ranking.'], Texto).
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
	Texto = 'Foi o unico destino que satisfez todas as restricoes de data, duracao e orcamento.'.
justificativa_lideranca(Score1, [Segundo|_],
	[motivo(vantagem_ranking, Texto)]) :-
	Segundo = avaliacao(Score2, Cid2, _, _, _, _),
	cidade(Cid2, Nome2, _, _, _, _, _),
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
	cidade(Cid1, Nome1, _, _, _, _, _),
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
	atomic_list_concat(['Partida de menor peso/rivalidade (-', DifP,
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
% 6. MONTAGEM RECURSIVA DE ROTEIRO (2 A 4 DIAS)
% ======================================================================

% Regra explicita: nunca alocar atividade de esforco alto antes do jogo.
esforco_pre_jogo_permitido(Esforco) :-
	member(Esforco, [baixo, medio]),
	\+ Esforco = alto.

esforco_leve(baixo).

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

categorias_por_preferencia(preferencias(_, PF, PT, PG), Categorias) :-
	ordenar_pares_desc(
		[par(PF, estadio), par(PT, turismo), par(PG, gastronomia)],
		Ordenados),
	extrair_categorias(Ordenados, Principais),
	append(Principais, [futebol, turismo, gastronomia, estadio],
		Categorias).

montar_roteiro(Cidade, PartidaId, DiaJogo, Dias, Prefs, Roteiro) :-
	categorias_por_preferencia(Prefs, OrdemCats),
	montar_dias(1, Dias, Cidade, PartidaId, DiaJogo, OrdemCats,
		[], Roteiro).

montar_dias(DiaAtual, Dias, _, _, _, _, _, []) :-
	DiaAtual > Dias,
	!.
montar_dias(DiaAtual, Dias, Cidade, PartidaId, DiaJogo, OrdemCats,
	Usadas, [dia_roteiro(DiaAtual, 'Dia de Jogo', Ativs)|Resto]) :-
	DiaAtual =:= DiaJogo,
	!,
	montar_dia_jogo(Cidade, PartidaId, Usadas, NovasUsadas, Ativs),
	ProxDia is DiaAtual + 1,
	montar_dias(ProxDia, Dias, Cidade, PartidaId, DiaJogo, OrdemCats,
		NovasUsadas, Resto).
montar_dias(DiaAtual, Dias, Cidade, PartidaId, DiaJogo, OrdemCats,
	Usadas, [dia_roteiro(DiaAtual, Papel, Ativs)|Resto]) :-
	definir_papel_dia(DiaAtual, DiaJogo, Papel),
	definir_limite_noite(DiaAtual, DiaJogo, LimiteNoite),
	montar_dia_regular(DiaAtual, Cidade, OrdemCats, LimiteNoite,
		Usadas, NovasUsadas, Ativs),
	ProxDia is DiaAtual + 1,
	montar_dias(ProxDia, Dias, Cidade, PartidaId, DiaJogo, OrdemCats,
		NovasUsadas, Resto).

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

montar_dia_jogo(Cidade, PartidaId, Usadas, UsadasFim,
	[AtivPre, AtivJogo, AtivPos]) :-
	partida(PartidaId, Cidade, _, Mand, Vis, horario(Hora, Min),
		EstId, Imp),
	estadio(EstId, NomeEst, Cidade, RegiaoEst, _, _),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	nome_importancia(Imp, RotuloImp),
	formatar_horario(horario(Hora, Min), HorStr),
	selecionar_pre_jogo(Cidade, RegiaoEst, Usadas, Usadas1, AtivPre),
	turno_partida(Hora, TurnoJogo),
	atomic_list_concat([NomeM, ' x ', NomeV, ' - ', NomeEst, ' (',
		HorStr, ', ', RotuloImp, ')'], DescJogo),
	AtivJogo = atividade(TurnoJogo, jogo, DescJogo, futebol, medio,
		RegiaoEst),
	selecionar_pos_jogo(Cidade, Hora, RegiaoEst, Usadas1, UsadasFim,
		AtivPos).

turno_partida(Hora, 'Tarde (Jogo Principal)') :-
	Hora < 18,
	!.
turno_partida(_, 'Noite (Jogo Principal)').

selecionar_pre_jogo(Cidade, RegiaoEst, Usadas, [Id|Usadas],
	atividade('Manha (Pre-jogo)', atracao, Nome, Cat, Esf, Regiao)) :-
	member(Cat, [futebol, estadio, gastronomia, turismo]),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	Regiao == RegiaoEst,
	esforco_pre_jogo_permitido(Esf),
	nao(member(Id, Usadas)),
	!.
selecionar_pre_jogo(Cidade, _, Usadas, [Id|Usadas],
	atividade('Manha (Pre-jogo)', atracao, Nome, Cat, Esf, Regiao)) :-
	member(Cat, [futebol, estadio, gastronomia, turismo]),
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_pre_jogo_permitido(Esf),
	nao(member(Id, Usadas)),
	!.
selecionar_pre_jogo(_, RegiaoEst, Usadas, Usadas,
	atividade('Manha (Pre-jogo)', descanso,
		'Caminhada leve e almoco proximo ao estadio',
		gastronomia, baixo, RegiaoEst)).

selecionar_pos_jogo(Cidade, Hora, _, Usadas, [Id|Usadas],
	atividade('Noite (Pos-jogo)', atracao, Nome, gastronomia, Esf,
		Regiao)) :-
	Hora < 18,
	esforco_leve(Esf),
	atracao(Id, Cidade, Nome, gastronomia, Esf, Regiao, _),
	nao(member(Id, Usadas)),
	!.
selecionar_pos_jogo(_, _, RegiaoEst, Usadas, Usadas,
	atividade('Pos-jogo', descanso,
		'Jantar leve e retorno tranquilo ao hotel apos a partida',
		gastronomia, baixo, RegiaoEst)).

montar_dia_regular(1, Cidade, OrdemCats, LimiteNoite, Usadas, UsadasFim,
	[Ativ1, Ativ2]) :-
	!,
	selecionar_atracao_prioritaria(Cidade, [estadio, futebol|OrdemCats],
		livre, 'Manha', Usadas, Usadas1, Ativ1),
	selecionar_atracao_prioritaria(Cidade, OrdemCats,
		LimiteNoite, 'Tarde / Noite', Usadas1, UsadasFim, Ativ2).
montar_dia_regular(_, Cidade, OrdemCats, LimiteNoite, Usadas, UsadasFim,
	[Ativ1, Ativ2]) :-
	selecionar_atracao_prioritaria(Cidade, OrdemCats,
		livre, 'Manha', Usadas, Usadas1, Ativ1),
	rotacionar_lista(OrdemCats, OrdemCats2),
	selecionar_atracao_prioritaria(Cidade, OrdemCats2,
		LimiteNoite, 'Tarde / Noite', Usadas1, UsadasFim, Ativ2).

rotacionar_lista([], []).
rotacionar_lista([H|T], Rot) :-
	append(T, [H], Rot).

selecionar_atracao_prioritaria(Cidade, [Cat|_], LimiteEsforco, Turno,
	Usadas, [Id|Usadas],
	atividade(Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_compativel(LimiteEsforco, Esf),
	nao(member(Id, Usadas)),
	!.
selecionar_atracao_prioritaria(Cidade, [_|RestoCats], LimiteEsforco,
	Turno, Usadas, NovasUsadas, Ativ) :-
	selecionar_atracao_prioritaria(Cidade, RestoCats, LimiteEsforco,
		Turno, Usadas, NovasUsadas, Ativ).
selecionar_atracao_prioritaria(Cidade, [], LimiteEsforco, Turno,
	Usadas, [Id|Usadas],
	atividade(Turno, atracao, Nome, Cat, Esf, Regiao)) :-
	atracao(Id, Cidade, Nome, Cat, Esf, Regiao, _),
	esforco_compativel(LimiteEsforco, Esf),
	nao(member(Id, Usadas)),
	!.
selecionar_atracao_prioritaria(_, [], _, Turno, Usadas, Usadas,
	atividade(Turno, descanso,
		'Tempo livre para explorar cafe local ou descansar',
		gastronomia, baixo, centro)).

esforco_compativel(livre, _).
esforco_compativel(sem_alto, Esf) :-
	esforco_pre_jogo_permitido(Esf).

% Auditoria declarativa da regra de esforco pre-jogo
roteiro_respeita_esforco([], _) :- !.
roteiro_respeita_esforco([dia_roteiro(Dia, _, Ativs)|Resto], DiaJogo) :-
	Dia =:= DiaJogo,
	!,
	sem_esforco_alto_antes_do_jogo(Ativs),
	roteiro_respeita_esforco(Resto, DiaJogo).
roteiro_respeita_esforco([_|Resto], DiaJogo) :-
	roteiro_respeita_esforco(Resto, DiaJogo).

sem_esforco_alto_antes_do_jogo([]).
sem_esforco_alto_antes_do_jogo([atividade(_, jogo, _, _, _, _)|_]) :- !.
sem_esforco_alto_antes_do_jogo([atividade(_, _, _, _, Esf, _)|Resto]) :-
	\+ Esf = alto,
	sem_esforco_alto_antes_do_jogo(Resto).

% ======================================================================
% 7. ORQUESTRADOR PRINCIPAL DO MOTOR LOGICO
% ======================================================================

planejar_viagem(Orcamento, DataInicio, Dias, Prefs,
	Ranking, Roteiro, Justificativas, Rebaixados, Descartados) :-
	ranquear_destinos(Orcamento, DataInicio, Dias, Prefs, Ranking),
	diagnosticar_descartados(Orcamento, DataInicio, Dias, Descartados),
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

executar_planejamento_json(Orcamento, DataInicio, Dias,
	TimeFav, PesoFut, PesoTur, PesoGas) :-
	Prefs = preferencias(TimeFav, PesoFut, PesoTur, PesoGas),
	planejar_viagem(Orcamento, DataInicio, Dias, Prefs,
		Ranking, Roteiro, Justificativas, Rebaixados, Descartados),
	status_esforco(Ranking, Roteiro, RegraEsforcoOk),
	write('{'),
	write('"status":"ok",'),
	write('"regra_esforco_pre_jogo_ok":'),
	json_bool(RegraEsforcoOk),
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

executar_roteiro_json(Cidade, PartidaId, DiaJogo, Dias,
	TimeFav, PesoFut, PesoTur, PesoGas) :-
	Prefs = preferencias(TimeFav, PesoFut, PesoTur, PesoGas),
	montar_roteiro(Cidade, PartidaId, DiaJogo, Dias, Prefs, Roteiro),
	status_esforco_roteiro(Roteiro, DiaJogo, RegraEsforcoOk),
	write('{'),
	write('"status":"ok",'),
	write('"regra_esforco_pre_jogo_ok":'),
	json_bool(RegraEsforcoOk),
	write(',"roteiro":'),
	json_lista_roteiro(Roteiro),
	write('}'),
	nl.

status_esforco_roteiro(Roteiro, DiaJogo, true) :-
	roteiro_respeita_esforco(Roteiro, DiaJogo),
	!.
status_esforco_roteiro(_, _, false).

exportar_catalogo_json :-
	findall(c(Id, Nome, UF, Desloc, Diaria, DurMin, Perfil),
		cidade(Id, Nome, UF, Desloc, Diaria, DurMin, Perfil),
		Cidades),
	findall(cl(Id, Nome, Cid),
		clube(Id, Nome, Cid, _),
		Clubes),
	findall(p(Id, Cid, Data, Mand, Vis, Hor, Est, Imp),
		partida(Id, Cid, Data, Mand, Vis, Hor, Est, Imp),
		Partidas),
	write('{'),
	write('"cidades":'),
	json_lista_cidades(Cidades),
	write(',"clubes":'),
	json_lista_clubes(Clubes),
	write(',"partidas":'),
	json_lista_partidas(Partidas),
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

json_item_cidade(c(Id, Nome, UF, Desloc, Diaria, DurMin, Perfil)) :-
	write('{"id":'), json_string(Id),
	write(',"nome":'), json_string(Nome),
	write(',"uf":'), json_string(UF),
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
	cidade(Cid, NomeCid, _, _, _, _, _),
	write('{"id":'), json_string(Id),
	write(',"nome":'), json_string(Nome),
	write(',"cidade_id":'), json_string(Cid),
	write(',"cidade_nome":'), json_string(NomeCid),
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

json_item_partida(p(Id, Cid, Data, Mand, Vis, Hor, Est, Imp)) :-
	cidade(Cid, NomeCid, UF, _, _, _, _),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	estadio(Est, NomeEst, _, _, _, _),
	nome_importancia(Imp, RotuloImp),
	formatar_data(Data, DataBr),
	formatar_data_iso(Data, DataIso),
	formatar_horario(Hor, HorStr),
	write('{"id":'), json_string(Id),
	write(',"cidade_id":'), json_string(Cid),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"data":'), json_string(DataBr),
	write(',"data_iso":'), json_string(DataIso),
	write(',"mandante":'), json_string(NomeM),
	write(',"visitante":'), json_string(NomeV),
	write(',"horario":'), json_string(HorStr),
	write(',"estadio":'), json_string(NomeEst),
	write(',"importancia":'), json_string(RotuloImp),
	write('}').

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
	cidade(Cidade, NomeCid, UF, _, _, DurMin, Perfil),
	partida(PartidaId, Cidade, Data, Mand, Vis, Hor, Est, Imp),
	clube(Mand, NomeM, _, _),
	clube(Vis, NomeV, _, _),
	estadio(Est, NomeEst, _, RegiaoEst, Cap, NotaEst),
	nome_importancia(Imp, RotuloImp),
	custo_ingresso(Imp, Ingresso),
	formatar_data(Data, DataBr),
	formatar_horario(Hor, HorStr),
	write('{"posicao":'), write(Pos),
	write(',"score":'), write(Score),
	write(',"cidade_id":'), json_string(Cidade),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"duracao_minima":'), write(DurMin),
	write(',"perfil":'), json_string(Perfil),
	write(',"custo_estimado":'), write(Custo),
	write(',"dia_jogo":'), write(DiaJogo),
	write(',"partida":{'),
	write('"id":'), json_string(PartidaId),
	write(',"mandante":'), json_string(NomeM),
	write(',"visitante":'), json_string(NomeV),
	write(',"data":'), json_string(DataBr),
	write(',"horario":'), json_string(HorStr),
	write(',"estadio":'), json_string(NomeEst),
	write(',"regiao_estadio":'), json_string(RegiaoEst),
	write(',"capacidade":'), write(Cap),
	write(',"nota_estadio":'), write(NotaEst),
	write(',"importancia":'), json_string(RotuloImp),
	write(',"custo_ingresso":'), write(Ingresso),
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

json_item_atividade(atividade(Turno, Tipo, Nome, Cat, Esf, Regiao)) :-
	write('{"turno":'), json_string(Turno),
	write(',"tipo":'), json_string(Tipo),
	write(',"nome":'), json_string(Nome),
	write(',"categoria":'), json_string(Cat),
	write(',"esforco":'), json_string(Esf),
	write(',"regiao":'), json_string(Regiao),
	write('}').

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
	cidade(Cidade, NomeCid, UF, _, _, _, _),
	write('{"cidade_id":'), json_string(Cidade),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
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
	cidade(Cidade, NomeCid, UF, _, _, DurMin, _),
	write('{"cidade_id":'), json_string(Cidade),
	write(',"cidade_nome":'), json_string(NomeCid),
	write(',"uf":'), json_string(UF),
	write(',"custo_referencia":'), write(CustoRef),
	write(',"duracao_minima":'), write(DurMin),
	write(',"motivos":'),
	json_lista_motivos(Motivos),
	write('}').
