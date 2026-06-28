# Calculadora de Marketplace — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Criar um arquivo HTML único que calcula e compara o lucro líquido de um produto nos 5 principais marketplaces brasileiros (Amazon, Mercado Livre, Shopee, Magalu, Netshoes) com taxas editáveis e regime tributário.

**Architecture:** Arquivo `index.html` com CSS embutido em `<style>` e toda lógica em `<script>`. A lógica segue três camadas: dados (`MARKETPLACES_DATA`), cálculo (`calcularMarketplace`, `calcularImpostos`) e renderização (`renderTabela`, `renderDetalhe`). Cálculo em tempo real via eventos `input`. Testes inline usando funções `assert()` no console do browser.

**Tech Stack:** HTML5, CSS3, JavaScript ES6 vanilla — sem dependências externas, sem build.

## Global Constraints

- Zero dependências externas — nenhum CDN, nenhum framework
- Funciona como arquivo local (`file://`) — sem servidor necessário
- Cálculo em tempo real — sem botão "calcular"
- Todas as taxas pré-preenchidas mas editáveis pelo usuário
- Responsivo: mobile empilha colunas verticalmente
- Arquivo único: `index.html` na raiz do projeto

---

## File Map

| Arquivo | Responsabilidade |
|---|---|
| `index.html` | Tudo: markup, estilos e lógica |
| `index.html > <style>` | Layout dois painéis, tabela comparativa, accordion, responsivo |
| `index.html > <script> MARKETPLACES_DATA` | Taxas padrão 2026 por marketplace e categoria |
| `index.html > <script> calcularImpostos()` | Alíquota por regime tributário |
| `index.html > <script> calcularShopee()` | Lógica por faixa de preço (Shopee é especial) |
| `index.html > <script> calcularMarketplace()` | Breakdown completo por marketplace |
| `index.html > <script> renderTabela()` | Atualiza tabela comparativa no DOM |
| `index.html > <script> renderDetalhe()` | Exibe breakdown detalhado ao clicar |
| `index.html > <script> initAccordion()` | Campos editáveis de taxas por marketplace |
| `index.html > <script> runTests()` | Testes inline executados no console |

---

## Task 1: Scaffold HTML + Layout CSS

**Files:**
- Create: `index.html`

**Interfaces:**
- Produz: estrutura DOM que as tarefas seguintes preencherão com lógica

- [ ] **Step 1: Criar `index.html` com estrutura base**

```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Calculadora de Marketplace 2026</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      font-size: 14px;
      background: #f0f2f5;
      color: #1a1a2e;
      min-height: 100vh;
    }

    header {
      background: #1a1a2e;
      color: #fff;
      padding: 16px 24px;
      display: flex;
      align-items: center;
      gap: 12px;
    }

    header h1 { font-size: 20px; font-weight: 700; }
    header span { font-size: 12px; opacity: 0.6; }

    .layout {
      display: grid;
      grid-template-columns: 340px 1fr;
      gap: 16px;
      padding: 16px;
      max-width: 1200px;
      margin: 0 auto;
    }

    /* Painel esquerdo - inputs */
    .panel {
      background: #fff;
      border-radius: 12px;
      padding: 20px;
      box-shadow: 0 1px 4px rgba(0,0,0,.08);
    }

    .panel h2 {
      font-size: 13px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: .05em;
      color: #666;
      margin-bottom: 16px;
    }

    .field { margin-bottom: 14px; }

    .field label {
      display: block;
      font-size: 12px;
      font-weight: 600;
      color: #555;
      margin-bottom: 4px;
    }

    .field input, .field select {
      width: 100%;
      padding: 8px 10px;
      border: 1.5px solid #e0e0e0;
      border-radius: 8px;
      font-size: 14px;
      color: #1a1a2e;
      transition: border-color .15s;
      background: #fafafa;
    }

    .field input:focus, .field select:focus {
      outline: none;
      border-color: #4361ee;
      background: #fff;
    }

    .field .prefix {
      position: relative;
    }

    .field .prefix span {
      position: absolute;
      left: 10px;
      top: 50%;
      transform: translateY(-50%);
      color: #888;
      font-size: 13px;
    }

    .field .prefix input { padding-left: 28px; }

    /* Accordion de taxas */
    .accordion { margin-top: 20px; }
    .accordion-title {
      font-size: 13px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: .05em;
      color: #666;
      margin-bottom: 8px;
    }

    .accordion-item {
      border: 1.5px solid #e0e0e0;
      border-radius: 8px;
      margin-bottom: 6px;
      overflow: hidden;
    }

    .accordion-header {
      display: flex;
      align-items: center;
      gap: 8px;
      padding: 10px 12px;
      cursor: pointer;
      background: #fafafa;
      user-select: none;
      font-weight: 600;
      font-size: 13px;
    }

    .accordion-header:hover { background: #f0f2f5; }

    .accordion-dot {
      width: 10px;
      height: 10px;
      border-radius: 50%;
      flex-shrink: 0;
    }

    .accordion-arrow {
      margin-left: auto;
      transition: transform .2s;
      font-size: 10px;
      color: #999;
    }

    .accordion-item.open .accordion-arrow { transform: rotate(180deg); }

    .accordion-body {
      display: none;
      padding: 12px;
      background: #fff;
      border-top: 1px solid #e0e0e0;
    }

    .accordion-item.open .accordion-body { display: block; }

    .tax-row {
      display: flex;
      align-items: center;
      gap: 8px;
      margin-bottom: 8px;
    }

    .tax-row label {
      flex: 1;
      font-size: 12px;
      color: #555;
    }

    .tax-row input {
      width: 80px;
      padding: 5px 8px;
      border: 1.5px solid #e0e0e0;
      border-radius: 6px;
      font-size: 13px;
      text-align: right;
    }

    .tax-row input:focus {
      outline: none;
      border-color: #4361ee;
    }

    .tax-row .unit {
      font-size: 12px;
      color: #888;
      width: 20px;
    }

    /* Painel direito - resultados */
    .results { display: flex; flex-direction: column; gap: 16px; }

    /* Tabela comparativa */
    .compare-table {
      background: #fff;
      border-radius: 12px;
      padding: 20px;
      box-shadow: 0 1px 4px rgba(0,0,0,.08);
    }

    .compare-table h2 {
      font-size: 13px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: .05em;
      color: #666;
      margin-bottom: 16px;
    }

    .mp-grid {
      display: grid;
      grid-template-columns: repeat(5, 1fr);
      gap: 10px;
    }

    .mp-card {
      border: 2px solid #e0e0e0;
      border-radius: 10px;
      padding: 14px 10px;
      text-align: center;
      cursor: pointer;
      transition: all .15s;
      position: relative;
    }

    .mp-card:hover { border-color: #4361ee; background: #f7f8ff; }
    .mp-card.active { border-color: #4361ee; background: #f0f3ff; }
    .mp-card.best { border-color: #2ecc71; background: #f0fdf4; }
    .mp-card.loss { border-color: #e74c3c; background: #fff5f5; }

    .mp-card .mp-logo {
      font-size: 11px;
      font-weight: 800;
      letter-spacing: .03em;
      margin-bottom: 8px;
    }

    .mp-card .mp-profit {
      font-size: 18px;
      font-weight: 800;
      margin-bottom: 4px;
    }

    .mp-card .mp-margin {
      font-size: 12px;
      color: #666;
    }

    .mp-card .mp-badge {
      position: absolute;
      top: -8px;
      left: 50%;
      transform: translateX(-50%);
      background: #2ecc71;
      color: #fff;
      font-size: 10px;
      font-weight: 700;
      padding: 2px 8px;
      border-radius: 10px;
      white-space: nowrap;
    }

    .mp-card.loss .mp-profit { color: #e74c3c; }
    .mp-card.best .mp-profit { color: #2ecc71; }

    /* Painel de detalhe */
    .detail-panel {
      background: #fff;
      border-radius: 12px;
      padding: 20px;
      box-shadow: 0 1px 4px rgba(0,0,0,.08);
      display: none;
    }

    .detail-panel.visible { display: block; }

    .detail-panel h2 {
      font-size: 13px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: .05em;
      color: #666;
      margin-bottom: 16px;
    }

    .breakdown-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 8px 0;
      border-bottom: 1px solid #f0f0f0;
      font-size: 14px;
    }

    .breakdown-row:last-child { border-bottom: none; }

    .breakdown-row.negative .value { color: #e74c3c; }
    .breakdown-row.total {
      font-weight: 800;
      font-size: 16px;
      border-top: 2px solid #1a1a2e;
      border-bottom: none;
      margin-top: 4px;
      padding-top: 12px;
    }

    .breakdown-row.total.positive .value { color: #2ecc71; }
    .breakdown-row.total.negative .value { color: #e74c3c; }

    /* Empty state */
    .empty-state {
      text-align: center;
      padding: 40px;
      color: #aaa;
    }

    .empty-state .icon { font-size: 48px; margin-bottom: 12px; }
    .empty-state p { font-size: 14px; }

    /* Responsivo */
    @media (max-width: 768px) {
      .layout {
        grid-template-columns: 1fr;
      }
      .mp-grid {
        grid-template-columns: repeat(2, 1fr);
      }
      .mp-grid .mp-card:last-child {
        grid-column: span 2;
      }
    }
  </style>
</head>
<body>

<header>
  <div>
    <h1>Calculadora de Marketplace</h1>
    <span>Taxas atualizadas 2026 · Amazon · Mercado Livre · Shopee · Magalu · Netshoes</span>
  </div>
</header>

<div class="layout">

  <!-- PAINEL ESQUERDO: inputs -->
  <aside>
    <div class="panel">
      <h2>Dados do Produto</h2>

      <div class="field">
        <label for="precovenda">Preço de Venda</label>
        <div class="prefix">
          <span>R$</span>
          <input type="number" id="precovenda" min="0" step="0.01" placeholder="0,00">
        </div>
      </div>

      <div class="field">
        <label for="custoproduto">Custo do Produto</label>
        <div class="prefix">
          <span>R$</span>
          <input type="number" id="custoproduto" min="0" step="0.01" placeholder="0,00">
        </div>
      </div>

      <div class="field">
        <label for="custofrete">Custo de Frete (saída)</label>
        <div class="prefix">
          <span>R$</span>
          <input type="number" id="custofrete" min="0" step="0.01" placeholder="0,00">
        </div>
      </div>

      <div class="field">
        <label for="categoria">Categoria</label>
        <select id="categoria">
          <option value="Eletrônicos">Eletrônicos</option>
          <option value="Celulares">Celulares</option>
          <option value="Informática">Informática</option>
          <option value="Eletrodomésticos">Eletrodomésticos</option>
          <option value="Casa e Decoração">Casa e Decoração</option>
          <option value="Moda e Vestuário">Moda e Vestuário</option>
          <option value="Calçados">Calçados</option>
          <option value="Esporte e Lazer">Esporte e Lazer</option>
          <option value="Brinquedos">Brinquedos</option>
          <option value="Livros">Livros</option>
          <option value="Beleza e Saúde">Beleza e Saúde</option>
          <option value="Alimentos e Bebidas">Alimentos e Bebidas</option>
          <option value="Ferramentas">Ferramentas</option>
          <option value="Automotivo">Automotivo</option>
        </select>
      </div>

      <div class="field">
        <label for="regime">Regime Tributário</label>
        <select id="regime">
          <option value="nao_tributado">Não tributado</option>
          <option value="mei">MEI</option>
          <option value="simples">Simples Nacional (6%)</option>
          <option value="presumido">Lucro Presumido (11,33%)</option>
        </select>
      </div>

      <!-- Accordion de taxas editáveis -->
      <div class="accordion">
        <div class="accordion-title">Taxas dos Marketplaces (editáveis)</div>
        <div id="accordion-container"></div>
      </div>
    </div>
  </aside>

  <!-- PAINEL DIREITO: resultados -->
  <main class="results">

    <div class="compare-table">
      <h2>Comparativo de Lucro</h2>
      <div id="mp-grid" class="mp-grid">
        <div class="empty-state" style="grid-column:span 5">
          <div class="icon">🧮</div>
          <p>Preencha o preço de venda para ver o comparativo</p>
        </div>
      </div>
    </div>

    <div id="detail-panel" class="detail-panel">
      <h2 id="detail-title">Detalhamento</h2>
      <div id="detail-body"></div>
    </div>

  </main>
</div>

<script>
  // Lógica será adicionada nas próximas tasks
</script>

</body>
</html>
```

- [ ] **Step 2: Abrir `index.html` no browser e verificar layout**

Abrir o arquivo localmente (`file:///caminho/index.html`). Deve aparecer:
- Header escuro com título
- Painel esquerdo com 5 campos de input
- Painel direito com placeholder "Preencha o preço de venda"
- Sem erros no console

- [ ] **Step 3: Commit**

```bash
git init
git add index.html
git commit -m "feat: scaffold HTML + CSS layout"
```

---

## Task 2: Dados dos Marketplaces (`MARKETPLACES_DATA`)

**Files:**
- Modify: `index.html` — substituir `// Lógica será adicionada` pelo objeto de dados

**Interfaces:**
- Produz: `window.MARKETPLACES_DATA` — objeto com estrutura:
  ```js
  {
    amazon: {
      nome: String,
      cor: String,          // cor hex para UI
      categorias: {
        [categoria]: { comissao: Number, custoFixo: Number }
      }
    },
    mercadolivre: {
      nome, cor,
      tipoAnuncio: 'classico'|'premium',  // padrão editável
      categorias: {
        [categoria]: { classico: Number, premium: Number, custoFixo: Number }
      }
    },
    shopee: {
      nome, cor,
      faixas: [{ ate: Number, comissao: Number, fixo: Number }]
    },
    magalu:   { nome, cor, categorias: { [cat]: { comissao, custoFixo } } },
    netshoes: { nome, cor, categorias: { [cat]: { comissao, custoFixo } } }
  }
  ```

- [ ] **Step 1: Substituir `// Lógica será adicionada` pelo objeto `MARKETPLACES_DATA`**

Dentro do `<script>`, adicionar:

```javascript
const MARKETPLACES_DATA = {
  amazon: {
    nome: 'Amazon',
    cor: '#FF9900',
    categorias: {
      'Eletrônicos':       { comissao: 13, custoFixo: 0 },
      'Celulares':         { comissao: 12, custoFixo: 0 },
      'Informática':       { comissao: 13, custoFixo: 0 },
      'Eletrodomésticos':  { comissao:  9, custoFixo: 0 },
      'Casa e Decoração':  { comissao: 11, custoFixo: 0 },
      'Moda e Vestuário':  { comissao: 15, custoFixo: 0 },
      'Calçados':          { comissao: 15, custoFixo: 0 },
      'Esporte e Lazer':   { comissao: 11, custoFixo: 0 },
      'Brinquedos':        { comissao: 13, custoFixo: 0 },
      'Livros':            { comissao: 15, custoFixo: 0 },
      'Beleza e Saúde':    { comissao: 15, custoFixo: 0 },
      'Alimentos e Bebidas':{ comissao: 8, custoFixo: 0 },
      'Ferramentas':       { comissao: 11, custoFixo: 0 },
      'Automotivo':        { comissao: 12, custoFixo: 0 },
    },
    taxaPlano: 2.00, // R$ por item (plano individual)
  },

  mercadolivre: {
    nome: 'Mercado Livre',
    cor: '#FFE600',
    tipoAnuncio: 'classico', // 'classico' ou 'premium'
    categorias: {
      'Eletrônicos':       { classico: 11, premium: 16, custoFixo: 6.75 },
      'Celulares':         { classico: 11, premium: 16, custoFixo: 6.75 },
      'Informática':       { classico: 12, premium: 17, custoFixo: 6.75 },
      'Eletrodomésticos':  { classico: 11, premium: 16, custoFixo: 6.75 },
      'Casa e Decoração':  { classico: 12, premium: 17, custoFixo: 6.75 },
      'Moda e Vestuário':  { classico: 14, premium: 19, custoFixo: 6.75 },
      'Calçados':          { classico: 14, premium: 19, custoFixo: 6.75 },
      'Esporte e Lazer':   { classico: 12, premium: 17, custoFixo: 6.75 },
      'Brinquedos':        { classico: 13, premium: 18, custoFixo: 6.75 },
      'Livros':            { classico: 12, premium: 17, custoFixo: 6.75 },
      'Beleza e Saúde':    { classico: 13, premium: 18, custoFixo: 6.75 },
      'Alimentos e Bebidas':{ classico:14, premium: 19, custoFixo: 6.75 },
      'Ferramentas':       { classico: 12, premium: 17, custoFixo: 6.75 },
      'Automotivo':        { classico: 12, premium: 17, custoFixo: 6.75 },
    },
  },

  shopee: {
    nome: 'Shopee',
    cor: '#EE4D2D',
    // Shopee usa faixas de preço, não categorias
    faixas: [
      { ate: 79.99,    comissao: 20, fixo: 4  },
      { ate: 99.99,    comissao: 14, fixo: 16 },
      { ate: 199.99,   comissao: 14, fixo: 20 },
      { ate: Infinity, comissao: 14, fixo: 26 },
    ],
  },

  magalu: {
    nome: 'Magalu',
    cor: '#0086FF',
    categorias: {
      'Eletrônicos':       { comissao: 18, custoFixo: 0 },
      'Celulares':         { comissao: 16, custoFixo: 0 },
      'Informática':       { comissao: 16, custoFixo: 0 },
      'Eletrodomésticos':  { comissao: 12, custoFixo: 0 },
      'Casa e Decoração':  { comissao: 12, custoFixo: 0 },
      'Moda e Vestuário':  { comissao: 18, custoFixo: 0 },
      'Calçados':          { comissao: 18, custoFixo: 0 },
      'Esporte e Lazer':   { comissao: 14, custoFixo: 0 },
      'Brinquedos':        { comissao: 14, custoFixo: 0 },
      'Livros':            { comissao: 15, custoFixo: 0 },
      'Beleza e Saúde':    { comissao: 16, custoFixo: 0 },
      'Alimentos e Bebidas':{ comissao:12, custoFixo: 0 },
      'Ferramentas':       { comissao: 14, custoFixo: 0 },
      'Automotivo':        { comissao: 14, custoFixo: 0 },
    },
  },

  netshoes: {
    nome: 'Netshoes',
    cor: '#009BDE',
    categorias: {
      'Eletrônicos':       { comissao: 18, custoFixo: 2.49 },
      'Celulares':         { comissao: 18, custoFixo: 2.49 },
      'Informática':       { comissao: 18, custoFixo: 2.49 },
      'Eletrodomésticos':  { comissao: 18, custoFixo: 2.49 },
      'Casa e Decoração':  { comissao: 18, custoFixo: 2.49 },
      'Moda e Vestuário':  { comissao: 22, custoFixo: 2.49 },
      'Calçados':          { comissao: 22, custoFixo: 2.49 },
      'Esporte e Lazer':   { comissao: 20, custoFixo: 2.49 },
      'Brinquedos':        { comissao: 18, custoFixo: 2.49 },
      'Livros':            { comissao: 15, custoFixo: 2.49 },
      'Beleza e Saúde':    { comissao: 18, custoFixo: 2.49 },
      'Alimentos e Bebidas':{ comissao:18, custoFixo: 2.49 },
      'Ferramentas':       { comissao: 18, custoFixo: 2.49 },
      'Automotivo':        { comissao: 18, custoFixo: 2.49 },
    },
  },
};
```

- [ ] **Step 2: Verificar no console do browser**

Abrir o `index.html` no browser, abrir DevTools (F12) e digitar:
```js
Object.keys(MARKETPLACES_DATA)
// esperado: ['amazon', 'mercadolivre', 'shopee', 'magalu', 'netshoes']

MARKETPLACES_DATA.amazon.categorias['Celulares'].comissao
// esperado: 12

MARKETPLACES_DATA.shopee.faixas[0]
// esperado: { ate: 79.99, comissao: 20, fixo: 4 }
```

- [ ] **Step 3: Commit**

```bash
git add index.html
git commit -m "feat: add MARKETPLACES_DATA with 2026 rates"
```

---

## Task 3: Funções de Cálculo (`calcularImpostos` + `calcularShopee` + `calcularMarketplace`)

**Files:**
- Modify: `index.html` — adicionar funções após `MARKETPLACES_DATA`

**Interfaces:**
- Consome: `MARKETPLACES_DATA` (Task 2)
- Produz:
  ```js
  // calcularImpostos(regime: string, valor: number): number
  // retorna valor em R$ do imposto

  // calcularShopee(preco: number, data: object): object
  // retorna { comissao, custoFixo, comissaoPerc }

  // calcularMarketplace(params: object): object[]
  // retorna array de { id, nome, cor, lucro, margem, breakdown }
  ```

- [ ] **Step 1: Adicionar `calcularImpostos` após `MARKETPLACES_DATA`**

```javascript
// Alíquotas fixas por regime. Simples e Presumido são configuráveis pelo usuário.
const ALIQUOTAS = {
  nao_tributado: 0,
  mei:           0,
  simples:       0.06,    // 6% padrão Anexo I — editável
  presumido:     0.1133,  // 11,33% (IRPJ+CSLL base 8% + PIS/COFINS 3,65%)
};

function calcularImpostos(regime, valor) {
  const aliq = ALIQUOTAS[regime] ?? 0;
  return valor * aliq;
}
```

- [ ] **Step 2: Adicionar `calcularShopee`**

```javascript
function calcularShopee(preco, data) {
  const faixa = data.faixas.find(f => preco <= f.ate) ?? data.faixas[data.faixas.length - 1];
  return {
    comissaoPerc: faixa.comissao,
    comissao: preco * (faixa.comissao / 100),
    custoFixo: faixa.fixo,
  };
}
```

- [ ] **Step 3: Adicionar `calcularMarketplace`**

```javascript
function calcularMarketplace({ preco, custoProduto, custoFrete, categoria, regime }) {
  const resultados = [];

  Object.entries(MARKETPLACES_DATA).forEach(([id, data]) => {
    let comissaoPerc, comissaoValor, custoFixo;

    if (id === 'shopee') {
      const r = calcularShopee(preco, data);
      comissaoPerc  = r.comissaoPerc;
      comissaoValor = r.comissao;
      custoFixo     = r.custoFixo;
    } else if (id === 'mercadolivre') {
      const cat = data.categorias[categoria] ?? data.categorias['Eletrônicos'];
      const tipo = data.tipoAnuncio ?? 'classico';
      comissaoPerc  = cat[tipo];
      comissaoValor = preco * (comissaoPerc / 100);
      custoFixo     = preco < 79 ? cat.custoFixo : 0;
    } else {
      const cat = data.categorias[categoria] ?? data.categorias['Eletrônicos'];
      comissaoPerc  = cat.comissao;
      comissaoValor = preco * (comissaoPerc / 100);
      custoFixo     = cat.custoFixo ?? 0;
      // Amazon: taxa de plano individual
      if (id === 'amazon') custoFixo += data.taxaPlano ?? 0;
    }

    const imposto = calcularImpostos(regime, preco);
    const lucro   = preco - comissaoValor - custoFixo - custoFrete - imposto - custoProduto;
    const margem  = preco > 0 ? (lucro / preco) * 100 : 0;

    resultados.push({
      id,
      nome: data.nome,
      cor:  data.cor,
      lucro,
      margem,
      breakdown: {
        preco,
        comissaoPerc,
        comissaoValor,
        custoFixo,
        custoFrete,
        imposto,
        custoProduto,
        lucro,
        margem,
      },
    });
  });

  return resultados;
}
```

- [ ] **Step 4: Adicionar testes inline `runTests()`**

```javascript
function assert(cond, msg) {
  if (!cond) console.error('❌ FAIL:', msg);
  else        console.log ('✅ PASS:', msg);
}

function runTests() {
  // calcularImpostos
  assert(calcularImpostos('nao_tributado', 100) === 0,   'Não tributado = 0');
  assert(calcularImpostos('mei', 100) === 0,             'MEI = 0');
  assert(Math.abs(calcularImpostos('simples', 100) - 6) < 0.001,   'Simples 6%');
  assert(Math.abs(calcularImpostos('presumido', 100) - 11.33) < 0.01, 'Presumido 11.33%');

  // calcularShopee
  const s1 = calcularShopee(50, MARKETPLACES_DATA.shopee);
  assert(s1.comissaoPerc === 20, 'Shopee faixa <R$80 = 20%');
  assert(s1.custoFixo === 4,     'Shopee faixa <R$80 fixo = R$4');

  const s2 = calcularShopee(90, MARKETPLACES_DATA.shopee);
  assert(s2.comissaoPerc === 14, 'Shopee faixa R$80-100 = 14%');
  assert(s2.custoFixo === 16,    'Shopee faixa R$80-100 fixo = R$16');

  const s3 = calcularShopee(250, MARKETPLACES_DATA.shopee);
  assert(s3.custoFixo === 26,    'Shopee faixa >R$200 fixo = R$26');

  // calcularMarketplace
  const res = calcularMarketplace({
    preco: 150, custoProduto: 60, custoFrete: 10,
    categoria: 'Eletrônicos', regime: 'nao_tributado'
  });
  assert(res.length === 5, 'Retorna 5 marketplaces');

  const amazon = res.find(r => r.id === 'amazon');
  // lucro = 150 - (150*0.13) - 2 - 10 - 0 - 60 = 150 - 19.5 - 2 - 10 - 60 = 58.5
  assert(Math.abs(amazon.lucro - 58.5) < 0.01, 'Amazon lucro correto para Eletrônicos R$150');

  const shopee = res.find(r => r.id === 'shopee');
  // faixa R$100-199: 14% + R$20 fixo
  // lucro = 150 - (150*0.14) - 20 - 10 - 0 - 60 = 150 - 21 - 20 - 10 - 60 = 39
  assert(Math.abs(shopee.lucro - 39) < 0.01, 'Shopee lucro correto para R$150');

  console.log('--- Testes concluídos ---');
}

runTests();
```

- [ ] **Step 5: Abrir browser, verificar console**

Todos os logs devem mostrar ✅. Se aparecer ❌, o valor está errado — revisar a fórmula.

- [ ] **Step 6: Commit**

```bash
git add index.html
git commit -m "feat: add calcularImpostos, calcularShopee, calcularMarketplace + tests"
```

---

## Task 4: Renderização da Tabela Comparativa (`renderTabela`)

**Files:**
- Modify: `index.html` — adicionar `renderTabela()` e `getInputs()` no script

**Interfaces:**
- Consome: `calcularMarketplace()` (Task 3), DOM `#mp-grid`
- Produz: DOM atualizado com 5 cards de marketplace; dispara `renderDetalhe` ao clicar

- [ ] **Step 1: Adicionar `getInputs()` e `renderTabela()`**

```javascript
function getInputs() {
  return {
    preco:        parseFloat(document.getElementById('precovenda').value)    || 0,
    custoProduto: parseFloat(document.getElementById('custoproduto').value)  || 0,
    custoFrete:   parseFloat(document.getElementById('custofrete').value)    || 0,
    categoria:    document.getElementById('categoria').value,
    regime:       document.getElementById('regime').value,
  };
}

function fmt(valor) {
  return valor.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
}

function renderTabela() {
  const inputs = getInputs();
  const grid   = document.getElementById('mp-grid');

  if (inputs.preco <= 0) {
    grid.innerHTML = `
      <div class="empty-state" style="grid-column:span 5">
        <div class="icon">🧮</div>
        <p>Preencha o preço de venda para ver o comparativo</p>
      </div>`;
    document.getElementById('detail-panel').classList.remove('visible');
    return;
  }

  const resultados = calcularMarketplace(inputs);
  const melhorLucro = Math.max(...resultados.map(r => r.lucro));

  grid.innerHTML = resultados.map(r => {
    const isBest = r.lucro === melhorLucro && r.lucro > 0;
    const isLoss = r.lucro < 0;
    const cls    = isBest ? 'best' : isLoss ? 'loss' : '';

    return `
      <div class="mp-card ${cls}" data-id="${r.id}" onclick="renderDetalhe('${r.id}')">
        ${isBest ? '<div class="mp-badge">Melhor lucro</div>' : ''}
        <div class="mp-logo" style="color:${r.cor}">${r.nome}</div>
        <div class="mp-profit">${fmt(r.lucro)}</div>
        <div class="mp-margin">${r.margem.toFixed(1)}% margem</div>
      </div>`;
  }).join('');
}
```

- [ ] **Step 2: Adicionar listeners de input**

```javascript
['precovenda', 'custoproduto', 'custofrete', 'categoria', 'regime'].forEach(id => {
  document.getElementById(id).addEventListener('input', renderTabela);
});
```

- [ ] **Step 3: Verificar no browser**

1. Digitar `150` em Preço de Venda → 5 cards aparecem com lucros diferentes
2. Card com maior lucro tem badge "Melhor lucro" e borda verde
3. Mudar categoria → cards atualizam instantaneamente
4. Digitar preço maior que o custo total → nenhum card vermelho

- [ ] **Step 4: Commit**

```bash
git add index.html
git commit -m "feat: add renderTabela with real-time updates"
```

---

## Task 5: Painel de Detalhe (`renderDetalhe`)

**Files:**
- Modify: `index.html` — adicionar `renderDetalhe()` no script

**Interfaces:**
- Consome: `calcularMarketplace()` (Task 3), `MARKETPLACES_DATA` (Task 2)
- Produz: DOM `#detail-panel` e `#detail-body` preenchidos

- [ ] **Step 1: Adicionar `renderDetalhe()`**

```javascript
function renderDetalhe(mpId) {
  const inputs     = getInputs();
  const resultados = calcularMarketplace(inputs);
  const r          = resultados.find(res => res.id === mpId);
  const b          = r.breakdown;

  // Destacar card ativo
  document.querySelectorAll('.mp-card').forEach(c => c.classList.remove('active'));
  const card = document.querySelector(`.mp-card[data-id="${mpId}"]`);
  if (card) card.classList.add('active');

  // Tipo de anúncio para Mercado Livre
  const tipoML = MARKETPLACES_DATA.mercadolivre.tipoAnuncio === 'premium' ? 'Premium' : 'Clássico';
  const labelComissao = mpId === 'mercadolivre'
    ? `Comissão ${b.comissaoPerc}% (${tipoML})`
    : `Comissão ${b.comissaoPerc}%`;

  const rows = [
    { label: 'Preço de venda',      valor: b.preco,         classe: '' },
    { label: labelComissao,          valor: -b.comissaoValor, classe: 'negative' },
    { label: 'Taxa/custo fixo',      valor: -b.custoFixo,     classe: 'negative' },
    { label: 'Frete (saída)',        valor: -b.custoFrete,    classe: 'negative' },
    { label: 'Impostos',             valor: -b.imposto,       classe: 'negative' },
    { label: 'Custo do produto',     valor: -b.custoProduto,  classe: 'negative' },
  ];

  const rowsHTML = rows
    .filter(row => row.valor !== 0)
    .map(row => `
      <div class="breakdown-row ${row.classe}">
        <span class="label">${row.label}</span>
        <span class="value">${fmt(row.valor)}</span>
      </div>`).join('');

  const totalClasse = b.lucro >= 0 ? 'total positive' : 'total negative';

  document.getElementById('detail-title').textContent = `Detalhamento — ${r.nome}`;
  document.getElementById('detail-body').innerHTML = `
    ${rowsHTML}
    <div class="breakdown-row ${totalClasse}">
      <span class="label">= LUCRO LÍQUIDO</span>
      <span class="value">${fmt(b.lucro)}</span>
    </div>
    <div class="breakdown-row" style="color:#666;font-size:12px;padding-top:4px">
      <span>Margem líquida</span>
      <span>${b.margem.toFixed(2)}%</span>
    </div>`;

  document.getElementById('detail-panel').classList.add('visible');
}
```

- [ ] **Step 2: Verificar no browser**

1. Digitar `150` em Preço de Venda, `60` em Custo do Produto, `10` em Frete
2. Clicar no card "Amazon" → painel de detalhe aparece abaixo com breakdown completo
3. Clicar no card "Shopee" → detalhe atualiza para Shopee
4. Mudar regime para "Simples Nacional" → imposto aparece no breakdown
5. Card clicado fica com borda azul (active)

- [ ] **Step 3: Commit**

```bash
git add index.html
git commit -m "feat: add renderDetalhe with full cost breakdown"
```

---

## Task 6: Accordion de Taxas Editáveis (`initAccordion`)

**Files:**
- Modify: `index.html` — adicionar `initAccordion()` e sincronização com `MARKETPLACES_DATA`

**Interfaces:**
- Consome: `MARKETPLACES_DATA` (Task 2), DOM `#accordion-container`
- Produz: campos editáveis que atualizam `MARKETPLACES_DATA` e disparam `renderTabela()`

- [ ] **Step 1: Adicionar `initAccordion()`**

```javascript
function initAccordion() {
  const container = document.getElementById('accordion-container');

  const configs = [
    {
      id: 'amazon',
      campos: [
        { label: 'Taxa plano individual', chave: 'taxaPlano', unit: 'R$', tipo: 'fixo' },
      ],
      labelExtra: 'Comissão varia por categoria acima',
    },
    {
      id: 'mercadolivre',
      campos: [
        { label: 'Tipo de anúncio', chave: 'tipoAnuncio', tipo: 'select',
          opcoes: [{ valor: 'classico', texto: 'Clássico' }, { valor: 'premium', texto: 'Premium' }] },
        { label: 'Custo fixo (< R$79)', chave: 'custoFixoCat', unit: 'R$', tipo: 'fixo_cat' },
      ],
    },
    {
      id: 'shopee',
      campos: [
        { label: 'Comissão até R$79,99',    faixa: 0, campo: 'comissao', unit: '%' },
        { label: 'Fixo até R$79,99',         faixa: 0, campo: 'fixo',     unit: 'R$' },
        { label: 'Comissão R$80–R$99,99',   faixa: 1, campo: 'comissao', unit: '%' },
        { label: 'Fixo R$80–R$99,99',        faixa: 1, campo: 'fixo',     unit: 'R$' },
        { label: 'Comissão R$100–R$199,99', faixa: 2, campo: 'comissao', unit: '%' },
        { label: 'Fixo R$100–R$199,99',      faixa: 2, campo: 'fixo',     unit: 'R$' },
        { label: 'Comissão acima R$200',    faixa: 3, campo: 'comissao', unit: '%' },
        { label: 'Fixo acima R$200',         faixa: 3, campo: 'fixo',     unit: 'R$' },
      ],
    },
  ];

  // Categorias padrão para Magalu e Netshoes (mostrar comissão da categoria selecionada)
  ['magalu', 'netshoes'].forEach(id => {
    configs.push({
      id,
      campos: [
        { label: 'Comissão (categoria atual)', chave: 'comissaoCat', unit: '%', tipo: 'cat_comissao' },
        { label: 'Custo fixo por pedido',      chave: 'custoFixoCat', unit: 'R$', tipo: 'cat_fixo' },
      ],
    });
  });

  container.innerHTML = configs.map(cfg => {
    const data = MARKETPLACES_DATA[cfg.id];

    const camposHTML = cfg.campos.map(c => {
      if (c.tipo === 'select') {
        const opts = c.opcoes.map(o =>
          `<option value="${o.valor}" ${data[c.chave] === o.valor ? 'selected' : ''}>${o.texto}</option>`
        ).join('');
        return `
          <div class="tax-row">
            <label>${c.label}</label>
            <select data-mp="${cfg.id}" data-chave="${c.chave}" style="width:100px;padding:5px 8px;border:1.5px solid #e0e0e0;border-radius:6px;">
              ${opts}
            </select>
          </div>`;
      }

      let valor;
      if (c.faixa !== undefined) {
        valor = data.faixas[c.faixa][c.campo];
      } else if (c.tipo === 'fixo') {
        valor = data[c.chave] ?? 0;
      } else if (c.tipo === 'fixo_cat') {
        const cat = document.getElementById('categoria')?.value ?? 'Eletrônicos';
        valor = (data.categorias?.[cat] ?? data.categorias['Eletrônicos']).custoFixo;
      } else if (c.tipo === 'cat_comissao') {
        const cat = document.getElementById('categoria')?.value ?? 'Eletrônicos';
        valor = (data.categorias?.[cat] ?? data.categorias['Eletrônicos']).comissao;
      } else if (c.tipo === 'cat_fixo') {
        const cat = document.getElementById('categoria')?.value ?? 'Eletrônicos';
        valor = (data.categorias?.[cat] ?? data.categorias['Eletrônicos']).custoFixo;
      }

      return `
        <div class="tax-row">
          <label>${c.label}</label>
          <input type="number" min="0" step="0.01" value="${valor}"
            data-mp="${cfg.id}"
            ${c.faixa !== undefined ? `data-faixa="${c.faixa}" data-campo="${c.campo}"` : `data-chave="${c.chave ?? ''}" data-tipo="${c.tipo ?? ''}"`}
          >
          <span class="unit">${c.unit ?? ''}</span>
        </div>`;
    }).join('');

    const extra = cfg.labelExtra ? `<p style="font-size:11px;color:#999;margin-top:8px">${cfg.labelExtra}</p>` : '';

    return `
      <div class="accordion-item" id="acc-${cfg.id}">
        <div class="accordion-header" onclick="toggleAccordion('${cfg.id}')">
          <span class="accordion-dot" style="background:${data.cor}"></span>
          ${data.nome}
          <span class="accordion-arrow">▼</span>
        </div>
        <div class="accordion-body">
          ${camposHTML}
          ${extra}
        </div>
      </div>`;
  }).join('');

  // Listeners nos campos editáveis
  container.querySelectorAll('input[type=number]').forEach(input => {
    input.addEventListener('input', () => {
      const mp    = input.dataset.mp;
      const data  = MARKETPLACES_DATA[mp];
      const valor = parseFloat(input.value) || 0;

      if (input.dataset.faixa !== undefined) {
        data.faixas[parseInt(input.dataset.faixa)][input.dataset.campo] = valor;
      } else if (input.dataset.tipo === 'fixo') {
        data[input.dataset.chave] = valor;
      } else if (input.dataset.tipo === 'cat_comissao' || input.dataset.tipo === 'cat_fixo') {
        const cat = document.getElementById('categoria').value;
        if (!data.categorias[cat]) data.categorias[cat] = { comissao: 0, custoFixo: 0 };
        if (input.dataset.tipo === 'cat_comissao') data.categorias[cat].comissao  = valor;
        else                                        data.categorias[cat].custoFixo = valor;
      }
      renderTabela();
    });
  });

  container.querySelectorAll('select[data-mp]').forEach(sel => {
    sel.addEventListener('change', () => {
      MARKETPLACES_DATA[sel.dataset.mp][sel.dataset.chave] = sel.value;
      renderTabela();
    });
  });
}

function toggleAccordion(id) {
  document.getElementById(`acc-${id}`).classList.toggle('open');
}
```

- [ ] **Step 2: Chamar `initAccordion()` na inicialização**

Adicionar ao final do script, substituindo qualquer chamada de init existente:

```javascript
document.addEventListener('DOMContentLoaded', () => {
  initAccordion();
  renderTabela();

  // Atualizar accordion quando categoria mudar (reflete comissão da categoria atual)
  document.getElementById('categoria').addEventListener('change', () => {
    initAccordion();
    renderTabela();
  });
});
```

- [ ] **Step 3: Verificar no browser**

1. Clicar no accordion "Amazon" → expande e mostra campo "Taxa plano individual" com valor 2
2. Mudar o valor para `3` → tabela comparativa atualiza imediatamente
3. Clicar em "Mercado Livre" → mostrar select "Clássico/Premium"
4. Mudar para "Premium" → lucros do ML diminuem
5. Clicar em "Shopee" → mostrar 8 campos de faixa de preço
6. Mudar "Comissão até R$79,99" para `18` → tabela atualiza

- [ ] **Step 4: Commit**

```bash
git add index.html
git commit -m "feat: add editable rates accordion synced to MARKETPLACES_DATA"
```

---

## Task 7: Polimento Visual + Alíquota Simples Editável + Testes Finais

**Files:**
- Modify: `index.html` — ajustes finais de UX, campo de alíquota do Simples, verificação mobile

**Interfaces:**
- Consome: tudo das tasks anteriores
- Produz: versão final pronta para uso

- [ ] **Step 1: Adicionar campo de alíquota editável para Simples Nacional**

No `<body>`, dentro do `<div class="field">` do select de regime, adicionar logo abaixo:

```html
<div class="field" id="campo-simples" style="display:none">
  <label for="aliq-simples">Alíquota Simples Nacional (%)</label>
  <input type="number" id="aliq-simples" min="0" max="100" step="0.1" value="6">
</div>
```

No script, adicionar listener:

```javascript
document.getElementById('regime').addEventListener('change', function() {
  document.getElementById('campo-simples').style.display =
    this.value === 'simples' ? 'block' : 'none';
});

document.getElementById('aliq-simples').addEventListener('input', function() {
  ALIQUOTAS.simples = (parseFloat(this.value) || 0) / 100;
  renderTabela();
});
```

- [ ] **Step 2: Adicionar indicador de "sem dados suficientes" no detalhe**

No `renderTabela()`, após montar os cards, adicionar abaixo do grid:

```javascript
// Dentro de renderTabela(), após grid.innerHTML = ...
const detail = document.getElementById('detail-panel');
if (detail.classList.contains('visible')) {
  const mpAtivo = document.querySelector('.mp-card.active');
  if (mpAtivo) renderDetalhe(mpAtivo.dataset.id);
}
```

Isso garante que o detalhe aberto re-renderize automaticamente ao mudar inputs.

- [ ] **Step 3: Verificar responsividade mobile**

Abrir DevTools > Toggle device toolbar (Ctrl+Shift+M) > iPhone SE (375px).
Verificar:
- Dois painéis empilham verticalmente
- Grid de marketplace fica 2x2 + 1
- Accordion funciona no toque

- [ ] **Step 4: Executar todos os testes no console**

Abrir DevTools, verificar que `runTests()` rodou automaticamente no carregamento.
Todos os 9 asserts devem mostrar ✅.

- [ ] **Step 5: Teste de regressão manual completo**

| Cenário | Ação | Esperado |
|---|---|---|
| Lucro positivo | Preço R$200, custo R$60, frete R$10, Eletrônicos, Sem tributação | 5 cards com lucro positivo |
| Melhor destaque | Mesmo cenário | Amazon ou Shopee com badge verde |
| Prejuízo | Preço R$50, custo R$60, frete R$10 | Cards com valor vermelho |
| Regime Simples | Mudar para Simples Nacional 6% | Lucro diminui, campo de alíquota aparece |
| Taxa editável | Mudar comissão Amazon para 5% | Lucro Amazon aumenta na tabela |
| Detalhe | Clicar em Mercado Livre Premium | Breakdown mostra comissão premium |
| Tempo real | Digitar caractere por caractere no preço | Tabela atualiza a cada tecla |

- [ ] **Step 6: Commit final**

```bash
git add index.html
git commit -m "feat: complete marketplace calculator - editable rates, regimes, responsive"
```

---

## Self-Review do Plano

**Cobertura do spec:**
- ✅ 5 marketplaces com taxas 2026
- ✅ HTML/CSS/JS puro, arquivo único
- ✅ Inputs: preço, custo, frete, categoria, regime tributário
- ✅ Taxas editáveis via interface
- ✅ Tabela comparativa com destaque do melhor
- ✅ Detalhe expandível com breakdown completo
- ✅ Responsivo mobile
- ✅ Cálculo em tempo real
- ✅ Testes inline no console

**Consistência de tipos:**
- `calcularMarketplace()` retorna array com `{ id, nome, cor, lucro, margem, breakdown }` — usado em `renderTabela()` e `renderDetalhe()` ✅
- `MARKETPLACES_DATA` mutado diretamente pelo accordion, relido em cada cálculo ✅
- `fmt()` usada em todos os pontos de exibição monetária ✅

**Sem placeholders:** todos os steps têm código completo ✅
