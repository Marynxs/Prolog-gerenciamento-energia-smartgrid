/*
  controle.pl
  -----------
  Módulo de decisão e diagnóstico.
  Responsável por explicar porque algo falhou e gerenciar prioridades.
*/

:- use_module(library(lists)).


/*
  causa_falha/2
  -------------
  Diagnostica a causa de falha ou sucesso no fornecimento 
  de energia para um nó.
  
  Retorna um dos seguintes motivos:
    - "ERRO: Nó desconhecido"
    - "CRÍTICO: Sem fontes conectadas"
    - "SOBRECARGA: X kW disponível, Y kW necessário"
    - "Operação Normal (OK)"
  
  Parâmetros:
    - No: O nó analisado
    - Motivo: String com o diagnóstico
*/
causa_falha(No, Motivo) :-
    % Verifica se o nó existe
    (\+ no(No), \+ consumidor(No, _, _) -> 
        Motivo = "ERRO: No desconhecido ou nao cadastrado."
    
    % Verifica se há fontes acessíveis
    ; \+ fonte_acessivel(No, _) -> 
        Motivo = "CRITICO: Sem fontes conectadas (Isolamento da rede)."
    
    % Verifica se há déficit
    ; necessita_reforco(No) -> 
        energia_disponivel_para(No, Oferta),
        consumo_total(No, Demanda),
        format(string(Motivo), 
            "SOBRECARGA: Dispoe de ~w kW mas precisa de ~w kW", 
            [Oferta, Demanda])
    
    % Tudo OK
    ; 
        Motivo = "Operacao Normal (OK)."
    ).


/*
  consumidor_critico/1
  --------------------
  Identifica consumidores com prioridade crítica ou alta.
  
  Considera críticos:
    - prioridade = critica
    - prioridade = alta
  
  Parâmetros:
    - C: Nome do consumidor crítico
*/
consumidor_critico(C) :-
    prioridade_consumidor(C, P),
    (P = critica ; P = alta).

/*
  criticos_em_risco/1
  -------------------
  Lista todos os consumidores críticos que estão 
  com déficit energético.
  
  Isso é essencial para alertas de segurança:
    - Hospitais sem energia
    - Datacenters em risco
    - Infraestrutura governamental comprometida
  
  Parâmetros:
    - Lista: Lista de consumidores críticos com déficit
*/
criticos_em_risco(Lista) :-
    findall(C,
        (consumidor_critico(C), necessita_reforco(C)),
        Lista
    ).

/*
  prioridade_atendida/1
  ---------------------
  Verifica se um consumidor crítico está sendo atendido.
  
  Retorna TRUE se:
    - É crítico E não necessita reforço
  
  Parâmetros:
    - C: Nome do consumidor
*/
prioridade_atendida(C) :-
    consumidor_critico(C),
    \+ necessita_reforco(C).

/*
  consumidores_com_deficit/1
  --------------------------
  Lista TODOS os consumidores (não apenas críticos) 
  que têm déficit energético.
  
  Útil para:
    - Planejamento de reforços
    - Identificação de gargalos
    - Relatórios de manutenção
  
  Parâmetros:
    - Lista: Lista de consumidores com déficit
*/
consumidores_com_deficit(Lista) :-
    findall(C,
        (consumidor(C, _, _), necessita_reforco(C)),
        Lista
    ).

/*
  nos_com_deficit/1
  -----------------
  Lista TODOS os nós (incluindo subestações) 
  que têm déficit energético.
  
  Parâmetros:
    - Lista: Lista de nós com déficit
*/
nos_com_deficit(Lista) :-
    findall(No,
        necessita_reforco(No),
        Lista
    ).


/*
  explicacao_falha_detalhada/2
  ----------------------------
  Fornece uma explicação completa do problema, incluindo:
    - Causa raiz
    - Fontes disponíveis
    - Demanda vs Oferta
    - Sugestões de correção
  
  Parâmetros:
    - No: O nó analisado
    - Explicacao: Estrutura com detalhes completos
*/
explicacao_falha_detalhada(No, Explicacao) :-
    causa_falha(No, Motivo),
    fontes_disponiveis(No, Fontes),
    energia_disponivel_para(No, Energia),
    consumo_total(No, Demanda),
    Deficit is Demanda - Energia,
    
    Explicacao = explicacao(
        no: No,
        motivo: Motivo,
        fontes: Fontes,
        energia_disponivel: Energia,
        demanda: Demanda,
        deficit: Deficit
    ).


/*
  sugerir_reforco/2
  -----------------
  Sugere quanto de reforço é necessário para um nó.
  
  Parâmetros:
    - No: O nó analisado
    - ReforcoNecessario: Quantidade em kW
*/
sugerir_reforco(No, ReforcoNecessario) :-
    consumo_total(No, Demanda),
    energia_disponivel_para(No, Oferta),
    (Oferta < Demanda ->
        ReforcoNecessario is Demanda - Oferta
    ;
        ReforcoNecessario = 0
    ).