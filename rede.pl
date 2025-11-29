/*
  rede.pl
  -------
  Predicados responsáveis pela estrutura topológica da rede elétrica.
  
  Define:
    - Hierarquia (Árvore)
    - Navegação (Ancestrais e Descendentes)
    - Propagação de Recursos (Herança de Energia)
*/

:- use_module(library(lists)).

/*
  no/1
  ----
  Identifica se um átomo é um "nó" válido na rede.
  
  Um nó é:
    - Qualquer coisa que tenha um filho (é Pai), OU
    - Qualquer coisa que tenha um pai (é Filho)
  
  Isso abrange automaticamente:
    - Usinas
    - Subestações
    - Bairros/Zonas
    - Consumidores
*/
no(X) :- 
    no_pai(X, _).  % X é pai de alguém

no(X) :- 
    no_pai(_, X).  % X é filho de alguém


/*
  ancestral/2
  -----------
  Implementa o fecho transitivo da relação hierárquica.
  Permite navegar "para cima" na árvore.
  
  Hierarquia típica:
    usina_central → zona_norte → hospital_regional
  
  Parâmetros:
    - X: O suposto ancestral
    - Y: O nó analisado
  
  Comportamento Recursivo:
    1. Caso Base: X é pai direto de Y
    2. Passo Recursivo: X é ancestral do pai de Y
  
  Exemplos:
    ?- ancestral(usina_central, zona_norte).
    true.  % ancestral direto
    
    ?- ancestral(usina_central, hospital_regional).
    true.  % ancestral transitivo (2 níveis)
*/
ancestral(X, Y) :- 
    no_pai(Y, X).  % Caso base: conexão direta

ancestral(X, Y) :- 
    no_pai(Y, PaiIntermediario),
    ancestral(X, PaiIntermediario).


/*
  descendente/2
  -------------
  O inverso de ancestral/2.
  Permite navegar "para baixo" na árvore.
  
  Útil para:
    - Calcular demanda total de uma zona
    - Listar todos os consumidores de uma subestação
  
  Parâmetros:
    - X: O nó superior
    - Y: O possível descendente
  
  Comportamento Recursivo:
    1. Caso Base: Y é filho direto de X
    2. Passo Recursivo: Y é descendente de um filho de X
  
  Exemplos:
    ?- descendente(usina_central, Y).
    Y = zona_norte ;
    Y = zona_sul ;
    Y = hospital_regional ;  % todos os descendentes
    ...
*/
descendente(X, Y) :- 
    no_pai(Y, X).  % Caso base: filho direto

descendente(X, Y) :- 
    no_pai(FilhoIntermediario, X),
    descendente(FilhoIntermediario, Y).


/*
  fonte_acessivel/2
  -----------------
  Define a regra FUNDAMENTAL do Smart Grid: HERANÇA DE ENERGIA.
  
  Uma fonte está disponível para um nó se:
    1. Está conectada diretamente ao nó, OU
    2. Está conectada a qualquer ancestral do nó
  
  Isso permite que a usina no topo alimente 
  a casa na base da hierarquia.
  
  Parâmetros:
    - No: O nó analisado
    - Fonte: A fonte acessível
  
  Propagação:
    usina_central (fonte: hidreletrica)
      → zona_norte
        → hospital_regional  ← também acessa hidreletrica!
  
  Exemplos:
    ?- fonte_acessivel(hospital_regional, F).
    F = hidreletrica ;  % herdada da usina_central
    F = solar.          % conectada na zona_norte
*/
fonte_acessivel(No, Fonte) :-
    conectado(Fonte, No).  % Conexão direta

fonte_acessivel(No, Fonte) :-
    ancestral(Ancestral, No),
    conectado(Fonte, Ancestral).  % Herança via ancestral


/*
  fontes_disponiveis/2
  --------------------
  Lista todas as fontes acessíveis a um nó,
  removendo duplicatas e ordenando.
  
  Útil para:
    - Visualização de recursos
    - Relatórios de configuração
    - Debug
  
  Parâmetros:
    - No: O nó analisado
    - Fontes: Lista ordenada de fontes
  
  Exemplo:
    ?- fontes_disponiveis(hospital_regional, F).
    F = [hidreletrica, solar].
*/
fontes_disponiveis(No, Fontes) :-
    findall(F, fonte_acessivel(No, F), ListaBruta),
    sort(ListaBruta, Fontes).


/*
  consumidores_atendidos/2
  ------------------------
  Lista todos os consumidores finais que 
  dependem de um determinado nó.
  
  Se pergunto sobre 'zona_norte', retorna TODAS as 
  casas, hospitais, etc., que estão abaixo dela.
  
  Parâmetros:
    - No: O nó analisado
    - ListaConsumidores: Lista de consumidores descendentes
  
  Lógica:
    1. Encontra todos os descendentes do nó
    2. Filtra apenas os que são consumidores
    3. Remove duplicatas e ordena
  
  Exemplo:
    ?- consumidores_atendidos(zona_norte, C).
    C = [hospital_regional, residencial_norte].
*/
consumidores_atendidos(No, ListaConsumidores) :-
    findall(C, 
        (descendente(No, C), consumidor(C, _, _)), 
        ListaBruta
    ),
    sort(ListaBruta, ListaConsumidores).


/*
  nivel_hierarquico/2
  -------------------
  Calcula a profundidade de um nó na hierarquia.
  
  Nível 0: Raiz (usina_central)
  Nível 1: Zonas
  Nível 2: Consumidores
  
  Parâmetros:
    - No: O nó analisado
    - Nivel: Profundidade (0, 1, 2, ...)
*/
nivel_hierarquico(No, 0) :-
    \+ no_pai(No, _).  % Raiz: não tem pai

nivel_hierarquico(No, Nivel) :-
    no_pai(No, Pai),
    nivel_hierarquico(Pai, NivelPai),
    Nivel is NivelPai + 1.

/*
  irmaos/2
  --------
  Encontra nós irmãos (mesmo pai).
  
  Parâmetros:
    - No1: Primeiro nó
    - No2: Nó irmão (diferente de No1)
*/
irmaos(No1, No2) :-
    no_pai(No1, Pai),
    no_pai(No2, Pai),
    No1 \= No2.