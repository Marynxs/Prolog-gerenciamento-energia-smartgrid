/*
  balanceamento.pl
  ----------------
  Predicados de cálculo quantitativo: soma de demandas e verificação de capacidade.
  Aqui usamos recursividade para somar consumos árvore abaixo.
*/

:- use_module(library(lists)).


/*
  consumo_total/2
  ---------------
  Calcula a demanda total de um nó, somando sua própria demanda 
  com a demanda de TODOS os seus filhos e netos.
  
  Parâmetros:
    - No: O nó que queremos medir
    - Total: O resultado da soma em kW
    
  Comportamento Recursivo:
    1. Verifica se o nó é consumidor (tem demanda própria)
    2. Encontra todos os filhos diretos
    3. Chama consumo_total recursivamente para cada filho
    4. Soma tudo
*/
consumo_total(No, Total) :-
    % Verifica se o próprio nó consome energia
    (consumidor(No, _, DemandaPropria) -> 
        D = DemandaPropria 
    ; 
        D = 0
    ),
    
    % Encontra todos os filhos diretos e calcula consumo recursivamente
    findall(ConsumoFilho,
        (no_pai(Filho, No), consumo_total(Filho, ConsumoFilho)), 
        ListaConsumos
    ),
    
    % Soma consumo próprio + consumo dos filhos
    sum_list(ListaConsumos, SomaFilhos),
    Total is D + SomaFilhos.


/*
  energia_disponivel_para/2
  -------------------------
  Calcula quanta energia chega efetivamente em um nó.
  Considera:
    - Fontes conectadas diretamente
    - Fontes herdadas de ancestrais
    - Compatibilidade de tipos
  
  Parâmetros:
    - No: O nó analisado
    - Total: Energia total disponível em kW
*/
energia_disponivel_para(No, Total) :-
    findall(Capacidade,
        (
            fonte_acessivel(No, Fonte),
            fonte(Fonte, Capacidade, TipoFonte),
            
            % Obtem tipo do consumidor
            (consumidor(No, TipoConsumidor, _) -> true ; TipoConsumidor = eletrica),
            
            % Verifica compatibilidade
            compativel(TipoFonte, TipoConsumidor)
        ),
        ListaCapacidades
    ),
    
    % Remove duplicatas e soma
    sort(ListaCapacidades, ListaUnica),
    sum_list(ListaUnica, Total).


/*
  necessita_reforco/1
  -------------------
  Retorna TRUE se um nó tem déficit energético.
  
  Condições:
    1. Demanda > 0 (ignora nós desligados)
    2. Oferta < Demanda (déficit real)
  
  Parâmetros:
    - No: O nó a ser verificado
*/
necessita_reforco(No) :-
    consumo_total(No, Demanda),
    Demanda > 0,
    energia_disponivel_para(No, Oferta),
    Oferta < Demanda.

/*
  pode_fornecer/2
  ---------------
  Verifica se um nó de origem pode fornecer energia 
  suficiente para atender a demanda de um nó de destino.
  
  Parâmetros:
    - Origem: Nó fornecedor
    - Destino: Nó consumidor
    
  Retorna TRUE se: energia_disponivel(Origem) >= demanda(Destino)
*/
pode_fornecer(Origem, Destino) :-
    energia_disponivel_para(Origem, EnergiaDisp),
    consumo_total(Destino, Demanda),
    EnergiaDisp >= Demanda.

/*
  capacidade_total_sistema/1
  --------------------------
  Calcula a capacidade total de todas as fontes do sistema.
  
  Parâmetros:
    - Total: Soma de todas as capacidades em kW
*/
capacidade_total_sistema(Total) :-
    findall(Cap, fonte(_, Cap, _), Caps),
    sum_list(Caps, Total).

/*
  demanda_total_sistema/1
  -----------------------
  Calcula a demanda total de todos os consumidores do sistema.
  
  Parâmetros:
    - Total: Soma de todas as demandas em kW
*/
demanda_total_sistema(Total) :-
    findall(Dem, consumidor(_, _, Dem), Dems),
    sum_list(Dems, Total).

/*
  sistema_balanceado/0
  --------------------
  Verifica se o sistema está balanceado globalmente.
  
  Retorna TRUE se: capacidade_total >= demanda_total
*/
sistema_balanceado :-
    capacidade_total_sistema(Cap),
    demanda_total_sistema(Dem),
    Cap >= Dem.