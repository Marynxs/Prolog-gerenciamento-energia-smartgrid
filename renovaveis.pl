/*
  renovaveis.pl
  -------------
  Base de conhecimento sobre tipos de energia e compatibilidade.
  Simula as regras de conversão física (inversores, transformadores).
*/


% TIPOS DE ENERGIA

tipo_energia(solar).
tipo_energia(eolica).
tipo_energia(eletrica).


% COMPATIBILIDADE

/*
  compativel/2
  ------------
  Define se uma fonte pode alimentar um consumidor.
  
  Regras:
  1. Solar pode virar Elétrica (via inversores).
  2. Eólica pode virar Elétrica.
  3. Qualquer energia é compatível com ela mesma.
*/
compativel(solar, eletrica).
compativel(eolica, eletrica).
compativel(X, X).


% CÁLCULO DE ENERGIA RENOVÁVEL

/*
  calcular_renovavel/1
  --------------------
  Calcula o total de energia renovável disponível no sistema.
  
  Considera como renovável:
  - Solar
  - Eólica
  
  NÃO considera:
  - Hidrelétrica (tecnicamente renovável, mas classificada como 'eletrica')
  - Térmica (não renovável)
  
  Parâmetros:
    - Total: Soma das capacidades de fontes solar + eólica
*/
calcular_renovavel(Total) :-
    findall(Cap, 
        (fonte(_, Cap, Tipo), (Tipo = solar ; Tipo = eolica)), 
        Caps
    ),
    sum_list(Caps, Total).

/*
  percentual_renovavel/2
  ----------------------
  Calcula o percentual de energia renovável em relação ao total.
  
  Parâmetros:
    - TotalCapacidade: Capacidade total do sistema
    - Percentual: Percentual de renováveis (0-100)
*/
percentual_renovavel(TotalCapacidade, Percentual) :-
    calcular_renovavel(TotalRenovavel),
    (TotalCapacidade > 0 ->
        Percentual is round((TotalRenovavel / TotalCapacidade) * 100)
    ;
        Percentual = 0
    ).

/*
  eh_renovavel/1
  --------------
  Verifica se uma fonte é renovável.
  
  Exemplos:
    ?- eh_renovavel(solar).
    true.
    
    ?- eh_renovavel(termica).
    false.
*/
eh_renovavel(Tipo) :- Tipo = solar.
eh_renovavel(Tipo) :- Tipo = eolica.

/*
  fontes_renovaveis/1
  -------------------
  Lista todas as fontes renováveis do sistema.
  
  Exemplo:
    ?- fontes_renovaveis(Lista).
    Lista = [solar, eolica].
*/
fontes_renovaveis(Lista) :-
    findall(Nome, 
        (fonte(Nome, _, Tipo), eh_renovavel(Tipo)), 
        ListaBruta
    ),
    sort(ListaBruta, Lista).