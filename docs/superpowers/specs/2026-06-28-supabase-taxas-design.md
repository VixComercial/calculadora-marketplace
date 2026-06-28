# Design: Integração Supabase — Taxas dos Marketplaces

**Data:** 2026-06-28  
**Projeto:** Calculadora de Marketplace  
**Objetivo:** Mover as taxas dos marketplaces do código hardcoded para o Supabase, permitindo edição via painel Supabase sem tocar no código.

---

## Contexto

A calculadora é um único arquivo `index.html` estático com HTML/CSS/JS puro. O objeto `MARKETPLACES_DATA` contém todas as taxas de comissão e custos fixos por marketplace e categoria. Atualmente qualquer alteração de taxa exige edição direta no código.

**Solução:** A calculadora lê as taxas do Supabase via REST API pública ao carregar. O admin edita direto no painel do Supabase. Nenhum login necessário para o usuário final.

---

## Schema do Banco de Dados

### Tabela `marketplace_rates`

Armazena taxas de Amazon, Magalu, Netshoes e Mercado Livre (estrutura por categoria).

| Coluna       | Tipo    | Descrição                              |
|--------------|---------|----------------------------------------|
| id           | text    | Chave do marketplace (ex: `amazon`)    |
| marketplace  | text    | Nome legível (ex: `Amazon`)            |
| cor          | text    | Cor hex (ex: `#FF9900`)                |
| categoria    | text    | Nome da categoria (ex: `Eletrônicos`)  |
| comissao     | numeric | % de comissão padrão                   |
| custo_fixo   | numeric | Custo fixo em R$ por venda             |
| classico     | numeric | % comissão anúncio clássico (só ML)    |
| premium      | numeric | % comissão anúncio premium (só ML)     |
| taxa_plano   | numeric | Taxa de plano fixa em R$ (só Amazon)   |

**Row Level Security:** leitura pública (`SELECT` sem autenticação), sem escrita via API.

### Tabela `shopee_faixas`

Armazena as faixas de preço da Shopee com comissão e custo fixo por faixa.

| Coluna   | Tipo    | Descrição                                      |
|----------|---------|------------------------------------------------|
| id       | serial  | PK auto-increment                              |
| ate      | numeric | Limite superior da faixa (9999999 = Infinity)  |
| comissao | numeric | % de comissão nessa faixa                      |
| fixo     | numeric | Custo fixo em R$ nessa faixa                   |

**Row Level Security:** leitura pública, sem escrita via API.

---

## Fluxo de Carregamento

```
Página abre
    └─► carregarTaxas()
            ├─► fetch /marketplace_rates  ──► monta categorias por marketplace
            └─► fetch /shopee_faixas      ──► monta array de faixas
                    │
                    ├─ Sucesso ──► substitui MARKETPLACES_DATA ──► renderTabela()
                    └─ Erro   ──► usa MARKETPLACES_DATA hardcoded ──► renderTabela()
```

---

## Mudanças no `index.html`

### 1. Constante de configuração Supabase (topo do script)
```js
const SUPABASE_URL = 'https://nzomphxsjhsocdobvpii.supabase.co';
const SUPABASE_KEY = 'sb_publishable_HBLXg-4FxqLrRUWQbZ3-3A_HY-baU_3';
```

### 2. Função `carregarTaxas()`
- Faz dois `fetch` paralelos via `Promise.all` para as tabelas REST do Supabase
- Reconstrói o objeto `MARKETPLACES_DATA` no formato esperado pelas funções de cálculo
- Em caso de erro (rede, Supabase offline), mantém os dados hardcoded e loga o erro
- Retorna o objeto de dados (seja do banco ou fallback)

### 3. Inicialização assíncrona
- Adicionar estado de loading (`"Carregando taxas..."`) no grid de marketplaces
- Aguardar `carregarTaxas()` antes de chamar `renderTabela()`
- Converter inicialização para `async/await`

### 4. Dados hardcoded mantidos como fallback
O `MARKETPLACES_DATA` atual permanece no código como fallback. Se o Supabase não responder, a calculadora continua funcionando com os dados do código.

---

## Dados Iniciais para Popular o Banco

Os dados serão inseridos via SQL no painel do Supabase na fase de implementação. São os mesmos valores atualmente hardcoded no `MARKETPLACES_DATA`.

---

## O Que Não Muda

- Toda a lógica de cálculo (`calcularMarketplace`, `calcularShopee`, `calcularImpostos`)
- Layout e CSS
- Testes existentes (continuam usando o fallback hardcoded)
- Nenhuma dependência externa adicionada (sem SDK, sem npm, sem bundler)

---

## Critérios de Sucesso

1. Ao editar uma taxa diretamente no Supabase, a calculadora reflete o novo valor após recarregar a página
2. Se o Supabase estiver inacessível, a calculadora funciona normalmente com dados hardcoded
3. Nenhuma quebra nas funcionalidades existentes
