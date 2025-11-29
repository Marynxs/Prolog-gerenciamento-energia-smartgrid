# ⚡ Sistema de Gerenciamento Lógico de Energia (Smart Grid)

---

## 🎯 Visão Geral

Sistema especialista em Prolog para gerenciamento inteligente de distribuição de energia elétrica em uma rede hierárquica (Smart Grid). O sistema:

- ✅ Modela hierarquia de distribuição (usina → zonas → consumidores)
- ✅ Calcula balanceamento entre oferta e demanda
- ✅ Propaga energia através da rede
- ✅ Respeita compatibilidade de tipos (solar, eólica, elétrica)
- ✅ Implementa sistema de prioridades (crítica, alta, média, baixa)
- ✅ Diagnostica falhas e gera explicações
- ✅ Gera relatórios gerenciais automatizados

---

## 📂 Estrutura do Projeto

```
smart-grid-prolog/
│
├── principal.pl              # Arquivo principal (gera relatório)
├── entrada.txt               # Base de conhecimento (fatos)
├── saida.txt                 # Relatório gerado automaticamente
│
├── rede.pl                   # Hierarquia e propagação de energia
├── balanceamento.pl          # Cálculos de capacidade e demanda
├── controle.pl               # Decisões e diagnósticos
└── renovaveis.pl             # Compatibilidade de tipos de energia
```

### Descrição dos Módulos

| Arquivo | Responsabilidade |
|---------|------------------|
| `principal.pl` | Orquestra o sistema e gera `saida.txt` |
| `entrada.txt` | Base de fatos (fontes, consumidores, hierarquia) |
| `rede.pl` | Navegação hierárquica (ancestral, descendente, propagação) |
| `balanceamento.pl` | Cálculos quantitativos (consumo, energia disponível) |
| `controle.pl` | Diagnóstico de falhas e prioridades |
| `renovaveis.pl` | Tipos de energia e compatibilidade |

---

## 🔧 Pré-requisitos

### Software Necessário
- **SWI-Prolog** (versão 8.0 ou superior)
  - Download: https://www.swi-prolog.org/download/stable

### Verificar Instalação
```bash
swipl --version
```

---

## ▶️ Como Executar

### Método 1: Geração Automática de Relatório

```bash
swipl principal.pl
```

Dentro do Prolog:
```prolog
?- executar.
```

**Resultado:** Arquivo `saida.txt` será gerado com o relatório completo.

### Método 2: Consultas Interativas

```bash
swipl
```

Dentro do Prolog:
```prolog
?- consult('entrada.txt').
?- consult('rede.pl').
?- consult('balanceamento.pl').
?- consult('controle.pl').
?- consult('renovaveis.pl').

% Agora você pode fazer consultas manuais
?- pode_fornecer(usina_central, hospital_regional).
true.
```

### Método 3: Script Único

```bash
swipl -s principal.pl -g "executar, halt."
```

---

## 📄 Arquivos de Entrada e Saída

### `entrada.txt` - Base de Conhecimento

Contém todos os fatos do sistema:

#### Estrutura da Rede
```prolog
no_pai(zona_norte, usina_central).
no_pai(hospital_regional, zona_norte).
```

#### Consumidores
```prolog
consumidor(hospital_regional, eletrica, 150).
% Formato: consumidor(Nome, TipoEnergia, DemandaKW)
```

#### Fontes de Energia
```prolog
fonte(hidreletrica, 1000, eletrica).
% Formato: fonte(Nome, CapacidadeKW, Tipo)
```

#### Conexões
```prolog
conectado(hidreletrica, usina_central).
% Formato: conectado(Fonte, No)
```

#### Prioridades
```prolog
prioridade_consumidor(hospital_regional, critica).
% Opções: critica, alta, media, baixa
```

### `saida.txt` - Relatório Gerencial

Estrutura do relatório gerado:

```
=== ANALISE DE DEMANDA ===
Zona Norte: 270 kW
Zona Sul: 500 kW
Zona Leste: 600 kW
Zona Oeste: 100 kW
Centro: 380 kW
TOTAL: 1850 kW

=== CAPACIDADE DISPONIVEL (DIA) ===
Hidreletrica: 1000 kW
Solar: 300 kW
Eolica: 200 kW
Termica: 800 kW
TOTAL: 2300 kW
MARGEM: 450 kW (20%)

=== DECISOES DE CONTROLE ===
1. Priorizar fontes renovaveis (dia)
2. Alocar solar para zona_leste (comercial)
3. Alocar hidreletrica para cargas criticas (hospital)
4. Manter termica em standby

=== BALANCEAMENTO ===
v Todas as regioes atendidas
v Prioridades respeitadas
v 22% energia renovavel

=== RESUMO ===
Demanda: 1850 kW
Fornecimento: 1850 kW
Renovaveis: 22%
Status: BALANCEADO

```

---

## 🔍 Exemplos de Consultas

### 1. Verificar Fornecimento

```prolog
% Pergunta: A usina central pode fornecer energia ao hospital?
?- pode_fornecer(usina_central, hospital_regional).
true.

% Pergunta: Quais fontes são acessíveis ao hospital?
?- fontes_disponiveis(hospital_regional, Fontes).
Fontes = [eolica, hidreletrica, termica].
```

### 2. Calcular Energia Disponível

```prolog
% Quanto de energia chega ao hospital?
?- energia_disponivel_para(hospital_regional, E).
E = 2000.  % kW

% Qual o consumo total da zona norte?
?- consumo_total(zona_norte, C).
C = 270.  % kW
```

### 3. Detectar Problemas

```prolog
% Há algum nó com déficit?
?- necessita_reforco(X).
false.  % Nenhum déficit detectado

% Diagnosticar um nó específico
?- causa_falha(hospital_regional, Motivo).
Motivo = "Operacao Normal (OK).".
```

### 4. Navegação Hierárquica

```prolog
% Quem são os ancestrais do hospital?
?- ancestral(X, hospital_regional).
X = zona_norte ;
X = usina_central.

% Quem são os descendentes da zona norte?
?- descendente(zona_norte, Y).
Y = hospital_regional ;
Y = residencial_norte.
```

### 5. Análise de Prioridades

```prolog
% Listar consumidores críticos
?- consumidor_critico(C).
C = hospital_regional ;
C = hospital_central.

% Verificar se há críticos em risco
?- criticos_em_risco(Lista).
Lista = [].  % Todos atendidos
```

### 6. Análise de Renováveis

```prolog
% Calcular energia renovável total
?- calcular_renovavel(Total).
Total = 500.  % 300 (solar) + 200 (eólica)

% Percentual de renováveis
?- percentual_renovavel(2300, Perc).
Perc = 22.  % 22% do total
```

### 7. Consultas Avançadas

```prolog
% Listar todos os consumidores de uma zona
?- consumidores_atendidos(zona_norte, Lista).
Lista = [hospital_regional, residencial_norte].

% Verificar compatibilidade de tipos
?- compativel(solar, eletrica).
true.

?- compativel(solar, eolica).
false.

% Sistema está balanceado?
?- sistema_balanceado.
true.
```

---

## 📚 Predicados Principais

### Hierarquia e Propagação (`rede.pl`)

| Predicado | Descrição | Exemplo |
|-----------|-----------|---------|
| `ancestral/2` | Verifica ancestralidade transitiva | `ancestral(usina_central, hospital_regional)` |
| `descendente/2` | Verifica descendência transitiva | `descendente(zona_norte, X)` |
| `fonte_acessivel/2` | Fontes disponíveis (diretas + herdadas) | `fonte_acessivel(hospital_regional, F)` |
| `fontes_disponiveis/2` | Lista todas as fontes acessíveis | `fontes_disponiveis(zona_norte, Lista)` |
| `consumidores_atendidos/2` | Lista consumidores descendentes | `consumidores_atendidos(zona_norte, C)` |

### Balanceamento (`balanceamento.pl`)

| Predicado | Descrição | Exemplo |
|-----------|-----------|---------|
| `consumo_total/2` | Demanda total de um nó + descendentes | `consumo_total(zona_norte, Total)` |
| `energia_disponivel_para/2` | Energia disponível para um nó | `energia_disponivel_para(hospital_regional, E)` |
| `necessita_reforco/1` | Verifica déficit energético | `necessita_reforco(datacenter_sul)` |
| `pode_fornecer/2` | Verifica se origem atende destino | `pode_fornecer(usina_central, hospital_regional)` |
| `sistema_balanceado/0` | Verifica equilíbrio global | `sistema_balanceado` |

### Controle e Diagnóstico (`controle.pl`)

| Predicado | Descrição | Exemplo |
|-----------|-----------|---------|
| `causa_falha/2` | Diagnostica problemas | `causa_falha(hospital_regional, Motivo)` |
| `consumidor_critico/1` | Identifica consumidores prioritários | `consumidor_critico(C)` |
| `criticos_em_risco/1` | Lista críticos com déficit | `criticos_em_risco(Lista)` |
| `explicacao_falha_detalhada/2` | Diagnóstico completo | `explicacao_falha_detalhada(No, Explicacao)` |

### Renováveis (`renovaveis.pl`)

| Predicado | Descrição | Exemplo |
|-----------|-----------|---------|
| `compativel/2` | Verifica compatibilidade de tipos | `compativel(solar, eletrica)` |
| `calcular_renovavel/1` | Total de energia renovável | `calcular_renovavel(Total)` |
| `percentual_renovavel/2` | % de renováveis | `percentual_renovavel(2300, Perc)` |
| `eh_renovavel/1` | Verifica se tipo é renovável | `eh_renovavel(solar)` |

---

## ⭐ Extensão Implementada

### Sistema de Prioridades de Fornecimento

**Funcionalidade:** Classificação hierárquica de consumidores para garantir fornecimento prioritário.

#### Níveis de Prioridade

| Nível | Descrição | Exemplos |
|-------|-----------|----------|
| **Crítica** | Infraestrutura essencial | Hospitais |
| **Alta** | Serviços públicos importantes | Datacenters, Governo |
| **Média** | Atividade econômica | Fábricas, Comércio |
| **Baixa** | Consumo residencial | Casas |

#### Predicados da Extensão

```prolog
% Identificar consumidor crítico
?- consumidor_critico(hospital_regional).
true.

% Verificar se crítico está atendido
?- prioridade_atendida(hospital_regional).
true.

% Listar críticos em risco
?- criticos_em_risco(Lista).
Lista = [].  % Todos OK
```

#### Exemplo de Uso

```prolog
% Cenário: Déficit na rede
?- assertz(consumidor(mega_datacenter, eletrica, 3000)),
   assertz(no_pai(mega_datacenter, zona_sul)),
   assertz(prioridade_consumidor(mega_datacenter, alta)).

% Verificar impacto
?- criticos_em_risco(Lista).
Lista = [mega_datacenter].  % Alerta: alta prioridade em risco!
```

---

## 📊 Resultados Esperados

### Cenário 1: Sistema Balanceado

```prolog
?- executar.
% saida.txt mostrará:
% Status: BALANCEADO
% v Todas as regioes atendidas
% v Prioridades respeitadas
```

### Cenário 2: Déficit Detectado

Adicione consumidor com alta demanda:
```prolog
?- assertz(consumidor(fabrica_gigante, eletrica, 5000)),
   assertz(no_pai(fabrica_gigante, zona_sul)).

?- necessita_reforco(fabrica_gigante).
true.

?- causa_falha(fabrica_gigante, M).
M = "SOBRECARGA: Dispoe de 2000 kW mas precisa de 5000 kW".
```

### Cenário 3: Análise de Renováveis

```prolog
?- calcular_renovavel(R), capacidade_total_sistema(T), 
   Perc is round((R/T)*100).
R = 500,
T = 2300,
Perc = 22.  % 22% de energia renovável
```

---

## 🔧 Troubleshooting

### Problema: "File not found"

**Solução:**
```bash
# Verifique se está no diretório correto
pwd
ls -la principal.pl

# Execute do diretório correto
cd /caminho/para/smart-grid-prolog
swipl principal.pl
```

### Problema: "Undefined procedure"

**Causa:** Módulos não foram carregados.

**Solução:**
```prolog
?- consult('rede.pl').
?- consult('balanceamento.pl').
?- consult('controle.pl').
?- consult('renovaveis.pl').
```

### Problema: Resultados incorretos

**Diagnóstico:**
```prolog
% Verificar se base de dados foi carregada
?- fonte(F, _, _).
F = hidreletrica ;  % Deve listar fontes
...

% Limpar base e recarregar
?- abolish(fonte/3).
?- abolish(consumidor/3).
?- consult('entrada.txt').
```

### Problema: `saida.txt` não é gerado

**Solução:**
```prolog
% Verificar permissões de escrita
?- open('saida.txt', write, S), close(S).

% Executar novamente
?- executar.
```

---

## 👥 Autores
- Produzido por Agatha Santos e Matheus Marini
