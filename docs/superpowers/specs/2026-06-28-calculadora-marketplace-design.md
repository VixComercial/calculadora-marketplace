# Calculadora de Marketplace — Design Spec
**Data:** 2026-06-28  
**Status:** Aprovado

---

## 1. Objetivo

Aplicação web (arquivo HTML único) que calcula e compara o lucro líquido de um produto vendido nos marketplaces **Amazon, Mercado Livre, Shopee, Magalu e Netshoes**, considerando comissões por categoria, custos fixos, frete e regime tributário do vendedor.

**Perfil do usuário:** vendedor individual que quer precificar um produto E gestor de e-commerce que quer comparar canais lado a lado.

---

## 2. Tecnologia

- **HTML5 + CSS3 + JavaScript ES6** — arquivo único `index.html`
- Sem dependências externas, sem build, sem servidor
- Funciona offline e pode ser hospedado em qualquer CDN estático (GitHub Pages, Netlify, etc.)

---

## 3. Estrutura do Arquivo

```
index.html
  ├── <style>   — todo o CSS embutido
  ├── <body>    — layout da UI
  └── <script>  — dados das taxas + lógica de cálculo + renderização
```

### Módulos lógicos (dentro do `<script>`)

| Módulo | Responsabilidade |
|---|---|
| `MARKETPLACES_DATA` | Objeto com taxas padrão editáveis (comissão %, custo fixo R$, frete %) por marketplace e categoria |
| `calcularMarketplace(params)` | Função pura: recebe inputs, retorna breakdown de custos por marketplace |
| `calcularImpostos(regime, valor)` | Aplica alíquota conforme regime tributário |
| `renderTabela()` | Atualiza DOM com tabela comparativa dos 5 canais |
| `renderDetalhe(marketplace)` | Exibe breakdown detalhado de um canal ao clicar |

**Fluxo de dados:**
```
[Inputs do usuário] → calcularMarketplace() → renderTabela()
                                            ↘ renderDetalhe() (ao clicar na tabela)
```

---

## 4. Inputs do Usuário

### Painel principal
| Campo | Tipo | Observação |
|---|---|---|
| Preço de venda | `number` | R$, 2 casas decimais |
| Custo do produto | `number` | Custo de aquisição/fabricação |
| Custo de frete (saída) | `number` | O que o vendedor paga para enviar |
| Categoria do produto | `select` | Ver lista abaixo |
| Regime tributário | `select` | MEI / Simples Nacional / Lucro Presumido / Não tributado |

### Categorias mapeadas
Eletrônicos · Celulares · Informática · Eletrodomésticos · Casa e Decoração · Moda e Vestuário · Calçados · Esporte e Lazer · Brinquedos · Livros · Beleza e Saúde · Alimentos e Bebidas · Ferramentas · Automotivo

### Painel de taxas editáveis (accordion por marketplace)
Cada marketplace tem campos editáveis pré-preenchidos com as taxas padrão 2026:
- Comissão (%)
- Custo fixo por pedido (R$)
- Participação no frete marketplace (% ou R$ fixo)

---

## 5. Taxas Padrão 2026 (pré-carregadas, editáveis pelo usuário)

### Amazon Brasil
- Comissão: varia por categoria (8% a 20%)
- Plano Individual: R$ 2,00/item vendido
- Plano Profissional: R$ 19,00/mês (calculadora usa modelo por item)
- Exemplos: Celulares 12%, Livros 15%, Eletrônicos 13%, Casa 11%, Moda 15%

### Mercado Livre
- Anúncio Clássico: 11% a 14% por categoria
- Anúncio Premium: 16% a 19% por categoria
- Custo fixo: R$ 5,50–R$ 6,75 para itens abaixo de R$ 79
- Exemplos: Eletrônicos 11-13% (Clássico) / 16-18% (Premium); Moda 14% / 19%

### Shopee (estrutura por faixa de preço, desde março/2026)
- Itens até R$ 79,99: 20% + R$ 4,00 fixos
- R$ 80 a R$ 99,99: 14% + R$ 16,00 fixos
- R$ 100 a R$ 199,99: 14% + R$ 20,00 fixos
- Acima de R$ 200: 14% + R$ 26,00 fixos
- Taxa adicional CPF (>450 pedidos/90 dias): R$ 3,00/item

### Magalu
- Comissão: 10% a 20% por categoria
- Exemplos: Celulares ~16%, Eletrônicos ~18%, Casa ~12%
- Sem taxa fixa por item
- Promoção novos sellers: 9,9% por 3 meses (editável)

### Netshoes
- Comissão: 15% a 25% dependendo da categoria (foco em esportes/moda)
- Custo fixo por pedido: R$ 2,49
- Sem mensalidade ou taxa de adesão

---

## 6. Regimes Tributários

| Regime | Alíquota aplicada |
|---|---|
| Não tributado | 0% |
| MEI | 0% sobre faturamento por venda (INSS é fixo, não entra) |
| Simples Nacional | Configurável (padrão 6%, faixa média do Anexo I/II) |
| Lucro Presumido | ~11,33% (IRPJ + CSLL sobre base presumida + PIS/COFINS 3,65%) |

---

## 7. Outputs

### Tabela comparativa (5 colunas)
Para cada marketplace, exibir:
- Lucro líquido (R$)
- Margem líquida (%)
- Indicador visual: verde = melhor lucro, vermelho = prejuízo

### Detalhe por marketplace (expandível ao clicar)
```
Preço de venda:          R$ 150,00
(-) Comissão X%:        -R$  XX,XX
(-) Custo fixo:         -R$  XX,XX
(-) Frete marketplace:  -R$  XX,XX
(-) Frete saída:        -R$  XX,XX
(-) Impostos X%:        -R$  XX,XX
(-) Custo produto:      -R$  XX,XX
= LUCRO LÍQUIDO:         R$  XX,XX
  Margem:                  XX,X%
```

---

## 8. Layout

```
┌──────────────────────┬────────────────────────────────────────┐
│   PAINEL DE INPUTS   │         RESULTADOS                     │
│                      │                                        │
│  Preço de venda      │  Tabela comparativa (5 marketplaces)  │
│  Custo produto       │  ┌──────┬──────┬──────┬──────┬──────┐ │
│  Custo frete         │  │AMZN  │MELI  │SHOPE │MAGAL │NETS  │ │
│  Categoria           │  ├──────┼──────┼──────┼──────┼──────┤ │
│  Regime tributário   │  │R$XX  │R$XX  │R$XX  │R$XX  │R$XX  │ │
│                      │  │ XX%  │ XX%  │ XX%  │ XX%  │ XX%  │ │
│  ▶ Amazon            │  └──────┴──────┴──────┴──────┴──────┘ │
│  ▶ Mercado Livre     │                                        │
│  ▶ Shopee            │  [Detalhe expandível ao clicar]        │
│  ▶ Magalu            │                                        │
│  ▶ Netshoes          │                                        │
└──────────────────────┴────────────────────────────────────────┘
```

- Cálculo em **tempo real** (sem botão "calcular")
- **Responsivo:** em mobile as colunas empilham verticalmente

---

## 9. Fora do Escopo

- Backend / banco de dados
- Autenticação / login
- Histórico de cálculos
- Exportação para PDF/Excel
- Atualização automática de taxas via API

---

## 10. Critérios de Sucesso

1. Usuário preenche 5 campos e vê resultado instantâneo nos 5 marketplaces
2. Qualquer taxa pode ser editada sem tocar no código
3. Detalhe mostra exatamente onde vai cada centavo do preço de venda
4. Funciona offline como arquivo HTML local
