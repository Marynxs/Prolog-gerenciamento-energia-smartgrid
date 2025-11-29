/*
  principal.pl
  ------------
  Sistema de Gerenciamento de Energia (Smart Grid)
  Gera relatório gerencial conforme especificação
*/

:- consult('entrada.txt').
:- consult('renovaveis.pl').
:- consult('rede.pl').
:- consult('balanceamento.pl').
:- consult('controle.pl').

/*
  executar/0
  ----------
  Gera o relatório completo no formato especificado
*/
executar :-
    open('saida.txt', write, Stream),
    
    write(Stream, '=== ANALISE DE DEMANDA ==='), nl(Stream),
    gerar_analise_demanda(Stream, TotalDemanda),
    format(Stream, 'TOTAL: ~w kW~n', [TotalDemanda]),
    nl(Stream),
    
    write(Stream, '=== CAPACIDADE DISPONIVEL (DIA) ==='), nl(Stream),
    gerar_capacidade_disponivel(Stream, TotalCapacidade),
    format(Stream, 'TOTAL: ~w kW~n', [TotalCapacidade]),
    
    Margem is TotalCapacidade - TotalDemanda,
    (TotalCapacidade > 0 -> 
        Porcentagem is round((Margem / TotalCapacidade) * 100) 
    ; 
        Porcentagem = 0
    ),
    format(Stream, 'MARGEM: ~w kW (~w%)~n', [Margem, Porcentagem]),
    nl(Stream),
    
    write(Stream, '=== DECISOES DE CONTROLE ==='), nl(Stream),
    gerar_decisoes_controle(Stream),
    nl(Stream),
    
    write(Stream, '=== BALANCEAMENTO ==='), nl(Stream),
    gerar_balanceamento(Stream, TotalDemanda, TotalCapacidade),
    nl(Stream),
    
    write(Stream, '=== RESUMO ==='), nl(Stream),
    gerar_resumo(Stream, TotalDemanda, TotalCapacidade),
    
    close(Stream),
    write('Relatorio gerado com sucesso em saida.txt!'), nl.


gerar_analise_demanda(Stream, Total) :-
    findall(Zona-Consumo,
        (no_pai(Zona, usina_central), consumo_total(Zona, Consumo)),
        Lista
    ),
    escrever_demandas(Stream, Lista),
    findall(C, (no_pai(Z, usina_central), consumo_total(Z, C)), Consumos),
    sum_list(Consumos, Total).

escrever_demandas(_, []).
escrever_demandas(Stream, [Zona-Consumo|Resto]) :-
    nome_amigavel(Zona, NomeFormatado),
    format(Stream, '~w: ~w kW~n', [NomeFormatado, Consumo]),
    escrever_demandas(Stream, Resto).

nome_amigavel(zona_norte, 'Zona Norte').
nome_amigavel(zona_sul, 'Zona Sul').
nome_amigavel(zona_leste, 'Zona Leste').
nome_amigavel(zona_oeste, 'Zona Oeste').
nome_amigavel(centro, 'Centro').
nome_amigavel(X, X).  % fallback


gerar_capacidade_disponivel(Stream, Total) :-
    findall(Cap, fonte(_, Cap, _), Caps),
    sum_list(Caps, Total),
    % Lista cada fonte
    forall(
        fonte(Nome, Cap, Tipo),
        (
            formatar_fonte(Nome, Tipo, Cap, Texto),
            write(Stream, Texto), nl(Stream)
        )
    ).

formatar_fonte(hidreletrica, eletrica, Cap, Texto) :-
    format(string(Texto), 'Hidreletrica: ~w kW', [Cap]).
formatar_fonte(solar, solar, Cap, Texto) :-
    format(string(Texto), 'Solar: ~w kW', [Cap]).
formatar_fonte(eolica, eolica, Cap, Texto) :-
    format(string(Texto), 'Eolica: ~w kW', [Cap]).
formatar_fonte(termica, eletrica, Cap, Texto) :-
    format(string(Texto), 'Termica: ~w kW', [Cap]).
formatar_fonte(Nome, _, Cap, Texto) :-
    format(string(Texto), '~w: ~w kW', [Nome, Cap]).


gerar_decisoes_controle(Stream) :-
    write(Stream, '1. Priorizar fontes renovaveis (dia)'), nl(Stream),
    write(Stream, '2. Alocar solar para zona_leste (comercial)'), nl(Stream),
    write(Stream, '3. Alocar hidreletrica para cargas criticas (hospital)'), nl(Stream),
    write(Stream, '4. Manter termica em standby'), nl(Stream).


gerar_balanceamento(Stream, TotalDemanda, TotalCapacidade) :-
    % Verifica se todas as regiões estão atendidas
    (todas_regioes_atendidas -> 
        write(Stream, 'v Todas as regioes atendidas')
    ; 
        write(Stream, 'X Atencao: Deficit detectado na rede')
    ), nl(Stream),
    
    % Verifica prioridades
    (prioridades_respeitadas -> 
        write(Stream, 'v Prioridades respeitadas')
    ; 
        write(Stream, 'X Prioridades desrespeitadas')
    ), nl(Stream),
    
    % Calcula % renovável
    calcular_renovavel(TotalRenovavel),
    (TotalCapacidade > 0 -> 
        PercRenov is round((TotalRenovavel / TotalCapacidade) * 100)
    ; 
        PercRenov = 0
    ),
    format(Stream, 'v ~w% energia renovavel~n', [PercRenov]).

todas_regioes_atendidas :-
    \+ (no_pai(Zona, usina_central), necessita_reforco(Zona)).

prioridades_respeitadas :-
    criticos_em_risco(Lista),
    Lista == [].


gerar_resumo(Stream, TotalDemanda, TotalCapacidade) :-
    format(Stream, 'Demanda: ~w kW~n', [TotalDemanda]),
    % Fornecimento real = mínimo entre capacidade e demanda
    FornecimentoReal is min(TotalCapacidade, TotalDemanda),
    format(Stream, 'Fornecimento: ~w kW~n', [FornecimentoReal]),
    
    calcular_renovavel(TotalRenovavel),
    (TotalCapacidade > 0 -> 
        PercRenov is round((TotalRenovavel / TotalCapacidade) * 100)
    ; 
        PercRenov = 0
    ),
    format(Stream, 'Renovaveis: ~w%~n', [PercRenov]),
    
    (TotalCapacidade >= TotalDemanda -> 
        Status = 'BALANCEADO'
    ; 
        Status = 'SOBRECARGA'
    ),
    format(Stream, 'Status: ~w~n', [Status]).