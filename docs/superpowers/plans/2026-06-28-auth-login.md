# Sistema de Login e Auth — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Adicionar autenticação Supabase com email/senha à calculadora, com tela de login, proteção de sessão, e painel admin para edição de taxas.

**Architecture:** Três arquivos HTML estáticos (login.html, index.html, admin.html) compartilham um módulo `js/auth.js` com o cliente Supabase e helpers de sessão. O banco Supabase armazena usuários (auth.users), perfis com role (profiles), e as taxas dos marketplaces (marketplace_rates, shopee_faixas). Row Level Security protege todas as tabelas.

**Tech Stack:** Supabase JS SDK v2 via CDN, HTML5/CSS3/JS ES6 vanilla, Supabase Auth (email/senha).

## Global Constraints

- Zero dependências além do Supabase CDN: `https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2`
- `SUPABASE_URL = 'https://nzomphxsjhsocdobvpii.supabase.co'`
- `SUPABASE_KEY = 'sb_publishable_HBLXg-4FxqLrRUWQbZ3-3A_HY-baU_3'`
- Todos os arquivos HTML funcionam como `file://` (sem servidor)
- Arquivo único por página — CSS embutido no `<style>`, JS compartilhado em `js/auth.js`
- Design visual consistente com `index.html` existente (fundo #f0f2f5, header #1a1a2e, fonte system-ui)
- Sem confirmação de email ao cadastrar
- Admin criado manualmente no painel Supabase (sem interface de promoção)

---

## File Map

| Arquivo | Responsabilidade |
|---|---|
| `supabase/setup.sql` | Schema completo: tabelas, trigger, RLS, dados iniciais |
| `js/auth.js` | Cliente Supabase + checkSession() + checkAdmin() + logout() + carregarTaxas() |
| `login.html` | Tela pública de login e cadastro |
| `index.html` | Calculadora existente + guard de sessão + header com usuário + carregarTaxas() |
| `admin.html` | Painel admin para editar marketplace_rates e shopee_faixas |

---

## Task 1: Supabase SQL Setup

**Files:**
- Create: `supabase/setup.sql`

**Interfaces:**
- Produz: tabelas `profiles`, `marketplace_rates`, `shopee_faixas` no Supabase com RLS e dados iniciais

- [ ] **Step 1: Criar arquivo `supabase/setup.sql`**

```sql
-- ============================================================
-- TABELA: profiles
-- Criada automaticamente ao cadastrar via trigger
-- ============================================================
CREATE TABLE IF NOT EXISTS profiles (
  id   uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin'))
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles: leitura propria"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

-- Trigger: cria perfil com role='user' ao cadastrar
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO profiles (id, role) VALUES (NEW.id, 'user');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();


-- ============================================================
-- TABELA: marketplace_rates
-- ============================================================
CREATE TABLE IF NOT EXISTS marketplace_rates (
  id          text NOT NULL,
  marketplace text NOT NULL,
  cor         text NOT NULL,
  categoria   text NOT NULL,
  comissao    numeric DEFAULT 0,
  custo_fixo  numeric DEFAULT 0,
  classico    numeric,
  premium     numeric,
  taxa_plano  numeric,
  PRIMARY KEY (id, categoria)
);

ALTER TABLE marketplace_rates ENABLE ROW LEVEL SECURITY;

CREATE POLICY "rates: leitura autenticada"
  ON marketplace_rates FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "rates: update admin"
  ON marketplace_rates FOR UPDATE
  USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ))
  WITH CHECK (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));


-- ============================================================
-- TABELA: shopee_faixas
-- ============================================================
CREATE TABLE IF NOT EXISTS shopee_faixas (
  id       serial PRIMARY KEY,
  ate      numeric NOT NULL,
  comissao numeric NOT NULL,
  fixo     numeric NOT NULL
);

ALTER TABLE shopee_faixas ENABLE ROW LEVEL SECURITY;

CREATE POLICY "faixas: leitura autenticada"
  ON shopee_faixas FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "faixas: update admin"
  ON shopee_faixas FOR UPDATE
  USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ))
  WITH CHECK (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));


-- ============================================================
-- DADOS: marketplace_rates
-- ============================================================
INSERT INTO marketplace_rates (id, marketplace, cor, categoria, comissao, custo_fixo, taxa_plano) VALUES
-- Amazon
('amazon','Amazon','#FF9900','Eletrônicos',      13, 0, 2.00),
('amazon','Amazon','#FF9900','Celulares',         12, 0, 2.00),
('amazon','Amazon','#FF9900','Informática',       13, 0, 2.00),
('amazon','Amazon','#FF9900','Eletrodomésticos',   9, 0, 2.00),
('amazon','Amazon','#FF9900','Casa e Decoração',  11, 0, 2.00),
('amazon','Amazon','#FF9900','Moda e Vestuário',  15, 0, 2.00),
('amazon','Amazon','#FF9900','Calçados',          15, 0, 2.00),
('amazon','Amazon','#FF9900','Esporte e Lazer',   11, 0, 2.00),
('amazon','Amazon','#FF9900','Brinquedos',        13, 0, 2.00),
('amazon','Amazon','#FF9900','Livros',            15, 0, 2.00),
('amazon','Amazon','#FF9900','Beleza e Saúde',    15, 0, 2.00),
('amazon','Amazon','#FF9900','Alimentos e Bebidas', 8, 0, 2.00),
('amazon','Amazon','#FF9900','Ferramentas',       11, 0, 2.00),
('amazon','Amazon','#FF9900','Automotivo',        12, 0, 2.00)
ON CONFLICT (id, categoria) DO NOTHING;

INSERT INTO marketplace_rates (id, marketplace, cor, categoria, comissao, custo_fixo, classico, premium) VALUES
-- Mercado Livre
('mercadolivre','Mercado Livre','#FFE600','Eletrônicos',      0, 6.75, 11, 16),
('mercadolivre','Mercado Livre','#FFE600','Celulares',         0, 6.75, 11, 16),
('mercadolivre','Mercado Livre','#FFE600','Informática',       0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Eletrodomésticos',  0, 6.75, 11, 16),
('mercadolivre','Mercado Livre','#FFE600','Casa e Decoração',  0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Moda e Vestuário',  0, 6.75, 14, 19),
('mercadolivre','Mercado Livre','#FFE600','Calçados',          0, 6.75, 14, 19),
('mercadolivre','Mercado Livre','#FFE600','Esporte e Lazer',   0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Brinquedos',        0, 6.75, 13, 18),
('mercadolivre','Mercado Livre','#FFE600','Livros',            0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Beleza e Saúde',    0, 6.75, 13, 18),
('mercadolivre','Mercado Livre','#FFE600','Alimentos e Bebidas',0,6.75, 14, 19),
('mercadolivre','Mercado Livre','#FFE600','Ferramentas',       0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Automotivo',        0, 6.75, 12, 17)
ON CONFLICT (id, categoria) DO NOTHING;

INSERT INTO marketplace_rates (id, marketplace, cor, categoria, comissao, custo_fixo) VALUES
-- Magalu
('magalu','Magalu','#0086FF','Eletrônicos',      18, 0),
('magalu','Magalu','#0086FF','Celulares',         16, 0),
('magalu','Magalu','#0086FF','Informática',       16, 0),
('magalu','Magalu','#0086FF','Eletrodomésticos',  12, 0),
('magalu','Magalu','#0086FF','Casa e Decoração',  12, 0),
('magalu','Magalu','#0086FF','Moda e Vestuário',  18, 0),
('magalu','Magalu','#0086FF','Calçados',          18, 0),
('magalu','Magalu','#0086FF','Esporte e Lazer',   14, 0),
('magalu','Magalu','#0086FF','Brinquedos',        14, 0),
('magalu','Magalu','#0086FF','Livros',            15, 0),
('magalu','Magalu','#0086FF','Beleza e Saúde',    16, 0),
('magalu','Magalu','#0086FF','Alimentos e Bebidas',12,0),
('magalu','Magalu','#0086FF','Ferramentas',       14, 0),
('magalu','Magalu','#0086FF','Automotivo',        14, 0),
-- Netshoes
('netshoes','Netshoes','#009BDE','Eletrônicos',      18, 2.49),
('netshoes','Netshoes','#009BDE','Celulares',         18, 2.49),
('netshoes','Netshoes','#009BDE','Informática',       18, 2.49),
('netshoes','Netshoes','#009BDE','Eletrodomésticos',  18, 2.49),
('netshoes','Netshoes','#009BDE','Casa e Decoração',  18, 2.49),
('netshoes','Netshoes','#009BDE','Moda e Vestuário',  22, 2.49),
('netshoes','Netshoes','#009BDE','Calçados',          22, 2.49),
('netshoes','Netshoes','#009BDE','Esporte e Lazer',   20, 2.49),
('netshoes','Netshoes','#009BDE','Brinquedos',        18, 2.49),
('netshoes','Netshoes','#009BDE','Livros',            15, 2.49),
('netshoes','Netshoes','#009BDE','Beleza e Saúde',    18, 2.49),
('netshoes','Netshoes','#009BDE','Alimentos e Bebidas',18,2.49),
('netshoes','Netshoes','#009BDE','Ferramentas',       18, 2.49),
('netshoes','Netshoes','#009BDE','Automotivo',        18, 2.49)
ON CONFLICT (id, categoria) DO NOTHING;


-- ============================================================
-- DADOS: shopee_faixas
-- (9999999 representa Infinity no JS)
-- ============================================================
INSERT INTO shopee_faixas (ate, comissao, fixo) VALUES
  (79.99,    20, 4),
  (99.99,    14, 16),
  (199.99,   14, 20),
  (9999999,  14, 26)
ON CONFLICT DO NOTHING;
```

- [ ] **Step 2: Executar o SQL no Supabase Dashboard**

1. Abrir [https://supabase.com/dashboard](https://supabase.com/dashboard)
2. Selecionar o projeto `nzomphxsjhsocdobvpii`
3. Menu lateral → **SQL Editor** → **New query**
4. Colar o conteúdo de `supabase/setup.sql` e clicar **Run**
5. Verificar no **Table Editor** que as tabelas `profiles`, `marketplace_rates` e `shopee_faixas` existem e têm dados

- [ ] **Step 3: Verificar Auth settings no Supabase**

No Supabase Dashboard:
1. Menu → **Authentication** → **Providers** → verificar que **Email** está habilitado
2. Menu → **Authentication** → **Email Templates** → **Confirm signup** → desabilitar "Enable email confirmations" (para não exigir confirmação)

- [ ] **Step 4: Criar diretório e commitar**

```bash
mkdir -p "C:\Users\walac\Downloads\CURSO IA\calculadora marketplace\supabase"
git add supabase/setup.sql
git commit -m "feat: Supabase SQL schema, RLS e dados iniciais"
```

---

## Task 2: Módulo Compartilhado `js/auth.js`

**Files:**
- Create: `js/auth.js`

**Interfaces:**
- Produz (globais disponíveis em todos os HTMLs que importam este script):
  - `supabase` — cliente Supabase configurado
  - `checkSession(): Promise<Session|null>` — redireciona para login.html se sem sessão
  - `checkAdmin(session): Promise<boolean>` — retorna true se role='admin'
  - `logout(): Promise<void>` — encerra sessão e redireciona para login.html
  - `carregarTaxas(): Promise<object|null>` — busca taxas do Supabase, retorna objeto no formato MARKETPLACES_DATA ou null se erro

- [ ] **Step 1: Criar `js/auth.js`**

```javascript
const SUPABASE_URL = 'https://nzomphxsjhsocdobvpii.supabase.co';
const SUPABASE_KEY = 'sb_publishable_HBLXg-4FxqLrRUWQbZ3-3A_HY-baU_3';
const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

async function checkSession(redirectTo = 'login.html') {
  const { data: { session } } = await supabase.auth.getSession();
  if (!session) {
    window.location.href = redirectTo;
    return null;
  }
  return session;
}

async function checkAdmin(session) {
  const { data } = await supabase
    .from('profiles')
    .select('role')
    .eq('id', session.user.id)
    .single();
  return data?.role === 'admin';
}

async function logout() {
  await supabase.auth.signOut();
  window.location.href = 'login.html';
}

async function carregarTaxas() {
  try {
    const [ratesRes, faixasRes] = await Promise.all([
      supabase.from('marketplace_rates').select('*'),
      supabase.from('shopee_faixas').select('*').order('ate')
    ]);

    if (ratesRes.error) throw ratesRes.error;
    if (faixasRes.error) throw faixasRes.error;

    const data = {};
    ratesRes.data.forEach(row => {
      if (!data[row.id]) {
        data[row.id] = { nome: row.marketplace, cor: row.cor, categorias: {} };
        if (row.id === 'amazon')       data[row.id].taxaPlano    = parseFloat(row.taxa_plano) || 0;
        if (row.id === 'mercadolivre') data[row.id].tipoAnuncio  = 'classico';
      }

      if (row.id === 'mercadolivre') {
        data[row.id].categorias[row.categoria] = {
          classico:  parseFloat(row.classico)   || 0,
          premium:   parseFloat(row.premium)    || 0,
          custoFixo: parseFloat(row.custo_fixo) || 0,
        };
      } else {
        data[row.id].categorias[row.categoria] = {
          comissao:  parseFloat(row.comissao)   || 0,
          custoFixo: parseFloat(row.custo_fixo) || 0,
        };
      }
    });

    data['shopee'] = {
      nome: 'Shopee',
      cor: '#EE4D2D',
      faixas: faixasRes.data.map(f => ({
        ate:      f.ate >= 9999999 ? Infinity : parseFloat(f.ate),
        comissao: parseFloat(f.comissao),
        fixo:     parseFloat(f.fixo),
      })),
    };

    return data;
  } catch (err) {
    console.warn('Supabase indisponível, usando dados locais:', err.message);
    return null;
  }
}
```

- [ ] **Step 2: Verificar que o arquivo existe**

```bash
ls "C:\Users\walac\Downloads\CURSO IA\calculadora marketplace\js\auth.js"
```

- [ ] **Step 3: Commit**

```bash
git add js/auth.js
git commit -m "feat: js/auth.js com cliente Supabase e helpers de sessão"
```

---

## Task 3: `login.html`

**Files:**
- Create: `login.html`

**Interfaces:**
- Consome: `js/auth.js` (supabase, checkSession)
- Produz: sessão ativa no localStorage → redirect para `index.html`

- [ ] **Step 1: Criar `login.html`**

```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Login — Calculadora de Marketplace</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      font-size: 14px;
      background: #f0f2f5;
      color: #1a1a2e;
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 24px;
    }

    .brand {
      text-align: center;
      margin-bottom: 32px;
    }

    .brand h1 {
      font-size: 22px;
      font-weight: 800;
      color: #1a1a2e;
    }

    .brand p {
      font-size: 13px;
      color: #888;
      margin-top: 4px;
    }

    .card {
      background: #fff;
      border-radius: 16px;
      padding: 32px;
      width: 100%;
      max-width: 380px;
      box-shadow: 0 4px 24px rgba(0,0,0,.08);
    }

    .tabs {
      display: flex;
      gap: 4px;
      background: #f0f2f5;
      border-radius: 10px;
      padding: 4px;
      margin-bottom: 24px;
    }

    .tab {
      flex: 1;
      padding: 8px;
      text-align: center;
      font-size: 13px;
      font-weight: 600;
      border-radius: 8px;
      cursor: pointer;
      border: none;
      background: transparent;
      color: #888;
      transition: all .15s;
    }

    .tab.active {
      background: #fff;
      color: #1a1a2e;
      box-shadow: 0 1px 4px rgba(0,0,0,.1);
    }

    .field { margin-bottom: 16px; }

    .field label {
      display: block;
      font-size: 12px;
      font-weight: 600;
      color: #555;
      margin-bottom: 5px;
    }

    .field input {
      width: 100%;
      padding: 10px 12px;
      border: 1.5px solid #e0e0e0;
      border-radius: 8px;
      font-size: 14px;
      color: #1a1a2e;
      transition: border-color .15s;
      background: #fafafa;
    }

    .field input:focus {
      outline: none;
      border-color: #4361ee;
      background: #fff;
    }

    .btn-primary {
      width: 100%;
      padding: 11px;
      background: #4361ee;
      color: #fff;
      border: none;
      border-radius: 8px;
      font-size: 14px;
      font-weight: 700;
      cursor: pointer;
      transition: background .15s;
      margin-top: 4px;
    }

    .btn-primary:hover { background: #3451d1; }
    .btn-primary:disabled { background: #a0aec0; cursor: not-allowed; }

    .error-msg {
      background: #fff5f5;
      border: 1px solid #fed7d7;
      color: #c53030;
      border-radius: 8px;
      padding: 10px 12px;
      font-size: 13px;
      margin-bottom: 16px;
      display: none;
    }

    .error-msg.visible { display: block; }

    .success-msg {
      background: #f0fdf4;
      border: 1px solid #bbf7d0;
      color: #166534;
      border-radius: 8px;
      padding: 10px 12px;
      font-size: 13px;
      margin-bottom: 16px;
      display: none;
    }

    .success-msg.visible { display: block; }
  </style>
</head>
<body>

<div class="brand">
  <h1>Calculadora de Marketplace</h1>
  <p>Taxas 2026 · Amazon · Mercado Livre · Shopee · Magalu · Netshoes</p>
</div>

<div class="card">
  <div class="tabs">
    <button class="tab active" onclick="switchTab('login')">Entrar</button>
    <button class="tab" onclick="switchTab('cadastro')">Criar conta</button>
  </div>

  <div id="error-msg" class="error-msg"></div>
  <div id="success-msg" class="success-msg"></div>

  <!-- Formulário login -->
  <form id="form-login" onsubmit="handleLogin(event)">
    <div class="field">
      <label for="login-email">Email</label>
      <input type="email" id="login-email" placeholder="seu@email.com" required>
    </div>
    <div class="field">
      <label for="login-senha">Senha</label>
      <input type="password" id="login-senha" placeholder="••••••••" required>
    </div>
    <button type="submit" class="btn-primary" id="btn-login">Entrar</button>
  </form>

  <!-- Formulário cadastro -->
  <form id="form-cadastro" onsubmit="handleCadastro(event)" style="display:none">
    <div class="field">
      <label for="cad-email">Email</label>
      <input type="email" id="cad-email" placeholder="seu@email.com" required>
    </div>
    <div class="field">
      <label for="cad-senha">Senha</label>
      <input type="password" id="cad-senha" placeholder="Mínimo 6 caracteres" minlength="6" required>
    </div>
    <button type="submit" class="btn-primary" id="btn-cadastro">Criar conta</button>
  </form>
</div>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script src="js/auth.js"></script>
<script>
  // Redireciona para a calculadora se já estiver logado
  (async () => {
    const { data: { session } } = await supabase.auth.getSession();
    if (session) window.location.href = 'index.html';
  })();

  function switchTab(tab) {
    document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
    event.target.classList.add('active');
    document.getElementById('form-login').style.display   = tab === 'login'   ? '' : 'none';
    document.getElementById('form-cadastro').style.display = tab === 'cadastro' ? '' : 'none';
    hideMessages();
  }

  function showError(msg) {
    const el = document.getElementById('error-msg');
    el.textContent = msg;
    el.classList.add('visible');
    document.getElementById('success-msg').classList.remove('visible');
  }

  function showSuccess(msg) {
    const el = document.getElementById('success-msg');
    el.textContent = msg;
    el.classList.add('visible');
    document.getElementById('error-msg').classList.remove('visible');
  }

  function hideMessages() {
    document.getElementById('error-msg').classList.remove('visible');
    document.getElementById('success-msg').classList.remove('visible');
  }

  async function handleLogin(e) {
    e.preventDefault();
    const btn = document.getElementById('btn-login');
    btn.disabled = true;
    btn.textContent = 'Entrando...';
    hideMessages();

    const email = document.getElementById('login-email').value;
    const password = document.getElementById('login-senha').value;

    const { error } = await supabase.auth.signInWithPassword({ email, password });

    if (error) {
      const msgs = {
        'Invalid login credentials': 'Email ou senha incorretos.',
        'Email not confirmed': 'Confirme seu email antes de entrar.',
      };
      showError(msgs[error.message] || error.message);
      btn.disabled = false;
      btn.textContent = 'Entrar';
    } else {
      window.location.href = 'index.html';
    }
  }

  async function handleCadastro(e) {
    e.preventDefault();
    const btn = document.getElementById('btn-cadastro');
    btn.disabled = true;
    btn.textContent = 'Criando conta...';
    hideMessages();

    const email = document.getElementById('cad-email').value;
    const password = document.getElementById('cad-senha').value;

    const { error } = await supabase.auth.signUp({ email, password });

    if (error) {
      const msgs = {
        'User already registered': 'Este email já está cadastrado.',
        'Password should be at least 6 characters': 'A senha precisa ter pelo menos 6 caracteres.',
      };
      showError(msgs[error.message] || error.message);
      btn.disabled = false;
      btn.textContent = 'Criar conta';
    } else {
      // signUp faz login automático quando confirmação de email está desabilitada
      window.location.href = 'index.html';
    }
  }
</script>

</body>
</html>
```

- [ ] **Step 2: Verificar manualmente no browser**

Abrir `login.html` no browser:
1. Aba "Entrar": tentar login com email inválido → mensagem de erro aparece em vermelho
2. Aba "Criar conta": cadastrar com email novo → redireciona para `index.html` (vai falhar na sessão porque index.html ainda não tem guard — ok nesta task)
3. Verificar no Supabase Dashboard → Authentication → Users que o usuário foi criado
4. Verificar no Table Editor → `profiles` que uma linha foi criada com `role = 'user'`

- [ ] **Step 3: Commit**

```bash
git add login.html
git commit -m "feat: login.html com Supabase Auth email/senha"
```

---

## Task 4: Atualizar `index.html` — Session Guard + Header + carregarTaxas

**Files:**
- Modify: `index.html`

**Interfaces:**
- Consome: `js/auth.js` (supabase, checkSession, logout, carregarTaxas)
- Produz: calculadora acessível apenas com sessão; header com email + botão Sair; taxas carregadas do Supabase

**O que muda em `index.html`:**
1. Adicionar `<script>` do Supabase CDN e `js/auth.js` (antes do script inline)
2. Adicionar área de usuário no `<header>`
3. Substituir o `DOMContentLoaded` por versão async com checkSession + carregarTaxas

- [ ] **Step 1: Adicionar scripts Supabase antes do `<script>` inline existente**

Encontrar no `index.html` o trecho:
```html
<script>
  const MARKETPLACES_DATA = {
```

Inserir ANTES dessas duas linhas:
```html
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script src="js/auth.js"></script>
```

- [ ] **Step 2: Adicionar área de usuário no header**

Encontrar:
```html
<header>
  <div>
    <h1>Calculadora de Marketplace</h1>
    <span>Taxas atualizadas 2026 · Amazon · Mercado Livre · Shopee · Magalu · Netshoes</span>
  </div>
</header>
```

Substituir por:
```html
<header>
  <div>
    <h1>Calculadora de Marketplace</h1>
    <span>Taxas atualizadas 2026 · Amazon · Mercado Livre · Shopee · Magalu · Netshoes</span>
  </div>
  <div style="margin-left:auto;display:flex;align-items:center;gap:12px;flex-shrink:0">
    <span id="user-email" style="font-size:13px;opacity:0.75;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap"></span>
    <button onclick="logout()" style="background:rgba(255,255,255,0.15);border:1px solid rgba(255,255,255,0.25);color:#fff;padding:6px 14px;border-radius:8px;cursor:pointer;font-size:13px;font-weight:600">Sair</button>
  </div>
</header>
```

- [ ] **Step 3: Substituir o `DOMContentLoaded` por versão async**

Encontrar o bloco existente (no final do script inline):
```javascript
document.addEventListener('DOMContentLoaded', () => {
  initAccordion();
  renderTabela();

  document.getElementById('categoria').addEventListener('change', () => {
    initAccordion();
    renderTabela();
  });

  document.getElementById('regime').addEventListener('change', function() {
    document.getElementById('campo-simples').style.display =
      this.value === 'simples' ? 'block' : 'none';
    renderTabela();
  });

  document.getElementById('aliq-simples').addEventListener('input', function() {
    ALIQUOTAS.simples = (parseFloat(this.value) || 0) / 100;
    renderTabela();
  });
});
```

Substituir por:
```javascript
document.addEventListener('DOMContentLoaded', async () => {
  // Verificar sessão — redireciona para login.html se não logado
  const session = await checkSession();
  if (!session) return;

  // Exibir email do usuário no header
  document.getElementById('user-email').textContent = session.user.email;

  // Mostrar loading enquanto carrega taxas
  document.getElementById('mp-grid').innerHTML = `
    <div class="empty-state" style="grid-column:span 5">
      <div class="icon">⏳</div>
      <p>Carregando taxas do banco de dados...</p>
    </div>`;

  // Carregar taxas do Supabase (fallback para hardcoded se offline)
  const taxasRemota = await carregarTaxas();
  if (taxasRemota) {
    Object.keys(taxasRemota).forEach(k => {
      MARKETPLACES_DATA[k] = taxasRemota[k];
    });
  }

  initAccordion();
  renderTabela();

  document.getElementById('categoria').addEventListener('change', () => {
    initAccordion();
    renderTabela();
  });

  document.getElementById('regime').addEventListener('change', function() {
    document.getElementById('campo-simples').style.display =
      this.value === 'simples' ? 'block' : 'none';
    renderTabela();
  });

  document.getElementById('aliq-simples').addEventListener('input', function() {
    ALIQUOTAS.simples = (parseFloat(this.value) || 0) / 100;
    renderTabela();
  });
});
```

- [ ] **Step 4: Verificar manualmente no browser**

1. Abrir `index.html` **sem estar logado** → deve redirecionar para `login.html`
2. Fazer login em `login.html` → volta para `index.html`
3. `index.html` deve mostrar email do usuário no header
4. Calculadora deve funcionar normalmente com taxas carregadas do Supabase
5. Clicar "Sair" → redireciona para `login.html`

- [ ] **Step 5: Commit**

```bash
git add index.html
git commit -m "feat: index.html com session guard, header de usuário e carregarTaxas"
```

---

## Task 5: `admin.html` — Painel de Edição de Taxas

**Files:**
- Create: `admin.html`

**Interfaces:**
- Consome: `js/auth.js` (supabase, checkSession, checkAdmin, logout)
- Produz: interface para editar `marketplace_rates` e `shopee_faixas` no Supabase

- [ ] **Step 1: Criar `admin.html`**

```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin — Taxas dos Marketplaces</title>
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

    header h1 { font-size: 18px; font-weight: 700; }

    .header-actions {
      margin-left: auto;
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .header-actions span {
      font-size: 13px;
      opacity: 0.75;
    }

    .btn-ghost {
      background: rgba(255,255,255,0.15);
      border: 1px solid rgba(255,255,255,0.25);
      color: #fff;
      padding: 6px 14px;
      border-radius: 8px;
      cursor: pointer;
      font-size: 13px;
      font-weight: 600;
      text-decoration: none;
    }

    .btn-ghost:hover { background: rgba(255,255,255,0.25); }

    .container {
      max-width: 1100px;
      margin: 0 auto;
      padding: 24px 16px;
    }

    .section {
      background: #fff;
      border-radius: 12px;
      padding: 24px;
      box-shadow: 0 1px 4px rgba(0,0,0,.08);
      margin-bottom: 24px;
    }

    .section h2 {
      font-size: 15px;
      font-weight: 700;
      margin-bottom: 16px;
      display: flex;
      align-items: center;
      gap: 8px;
    }

    .dot {
      width: 12px;
      height: 12px;
      border-radius: 50%;
      display: inline-block;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      font-size: 13px;
    }

    th {
      text-align: left;
      padding: 8px 10px;
      background: #f8f9fa;
      color: #555;
      font-weight: 700;
      font-size: 11px;
      text-transform: uppercase;
      letter-spacing: .04em;
      border-bottom: 1px solid #e0e0e0;
    }

    td {
      padding: 8px 10px;
      border-bottom: 1px solid #f0f0f0;
    }

    tr:last-child td { border-bottom: none; }
    tr:hover td { background: #fafafa; }

    .td-input {
      width: 80px;
      padding: 5px 8px;
      border: 1.5px solid #e0e0e0;
      border-radius: 6px;
      font-size: 13px;
      text-align: right;
    }

    .td-input:focus {
      outline: none;
      border-color: #4361ee;
    }

    .btn-save {
      background: #4361ee;
      color: #fff;
      border: none;
      padding: 5px 12px;
      border-radius: 6px;
      cursor: pointer;
      font-size: 12px;
      font-weight: 600;
      transition: background .15s;
    }

    .btn-save:hover { background: #3451d1; }
    .btn-save:disabled { background: #a0aec0; cursor: default; }

    .save-status {
      font-size: 11px;
      margin-left: 6px;
    }

    .save-status.ok  { color: #166534; }
    .save-status.err { color: #c53030; }

    .loading {
      text-align: center;
      padding: 40px;
      color: #aaa;
    }
  </style>
</head>
<body>

<header>
  <div>
    <h1>Painel Admin — Taxas dos Marketplaces</h1>
  </div>
  <div class="header-actions">
    <span id="user-email"></span>
    <a href="index.html" class="btn-ghost">Calculadora</a>
    <button onclick="logout()" class="btn-ghost">Sair</button>
  </div>
</header>

<div class="container">
  <div id="loading" class="loading">Verificando permissões...</div>
  <div id="content" style="display:none"></div>
</div>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script src="js/auth.js"></script>
<script>

const CATEGORIAS = [
  'Eletrônicos','Celulares','Informática','Eletrodomésticos',
  'Casa e Decoração','Moda e Vestuário','Calçados','Esporte e Lazer',
  'Brinquedos','Livros','Beleza e Saúde','Alimentos e Bebidas',
  'Ferramentas','Automotivo'
];

const MP_META = {
  amazon:       { nome: 'Amazon',        cor: '#FF9900' },
  mercadolivre: { nome: 'Mercado Livre', cor: '#FFE600' },
  magalu:       { nome: 'Magalu',        cor: '#0086FF' },
  netshoes:     { nome: 'Netshoes',      cor: '#009BDE' },
};

async function salvarRate(mpId, categoria, campos) {
  const { error } = await supabase
    .from('marketplace_rates')
    .update(campos)
    .eq('id', mpId)
    .eq('categoria', categoria);
  return error;
}

async function salvarFaixa(id, campos) {
  const { error } = await supabase
    .from('shopee_faixas')
    .update(campos)
    .eq('id', id);
  return error;
}

function setStatus(el, ok) {
  el.textContent = ok ? '✓ Salvo' : '✗ Erro';
  el.className = 'save-status ' + (ok ? 'ok' : 'err');
  setTimeout(() => { el.textContent = ''; el.className = 'save-status'; }, 2000);
}

function buildMpSection(mpId, rows) {
  const meta = MP_META[mpId];
  const isML = mpId === 'mercadolivre';
  const isAmazon = mpId === 'amazon';

  const headers = isML
    ? '<th>Categoria</th><th>Clássico %</th><th>Premium %</th><th>Custo Fixo R$</th><th></th>'
    : '<th>Categoria</th><th>Comissão %</th><th>Custo Fixo R$</th>' + (isAmazon ? '<th>Taxa Plano R$</th>' : '') + '<th></th>';

  const rowsHTML = CATEGORIAS.map(cat => {
    const r = rows.find(x => x.categoria === cat) || {};
    const statusId = `status-${mpId}-${cat.replace(/\s/g,'_')}`;

    if (isML) {
      return `<tr>
        <td>${cat}</td>
        <td><input class="td-input" type="number" step="0.1" value="${r.classico ?? ''}" id="ml-cl-${cat.replace(/\s/g,'_')}"></td>
        <td><input class="td-input" type="number" step="0.1" value="${r.premium ?? ''}" id="ml-pr-${cat.replace(/\s/g,'_')}"></td>
        <td><input class="td-input" type="number" step="0.01" value="${r.custo_fixo ?? ''}" id="ml-cf-${cat.replace(/\s/g,'_')}"></td>
        <td>
          <button class="btn-save" onclick="saveML('${cat}','${statusId}')">Salvar</button>
          <span class="save-status" id="${statusId}"></span>
        </td>
      </tr>`;
    }

    if (isAmazon) {
      return `<tr>
        <td>${cat}</td>
        <td><input class="td-input" type="number" step="0.1" value="${r.comissao ?? ''}" id="amz-co-${cat.replace(/\s/g,'_')}"></td>
        <td><input class="td-input" type="number" step="0.01" value="${r.custo_fixo ?? ''}" id="amz-cf-${cat.replace(/\s/g,'_')}"></td>
        <td><input class="td-input" type="number" step="0.01" value="${r.taxa_plano ?? ''}" id="amz-tp-${cat.replace(/\s/g,'_')}"></td>
        <td>
          <button class="btn-save" onclick="saveSimple('amazon','${cat}','${statusId}',true)">Salvar</button>
          <span class="save-status" id="${statusId}"></span>
        </td>
      </tr>`;
    }

    return `<tr>
      <td>${cat}</td>
      <td><input class="td-input" type="number" step="0.1" value="${r.comissao ?? ''}" id="${mpId}-co-${cat.replace(/\s/g,'_')}"></td>
      <td><input class="td-input" type="number" step="0.01" value="${r.custo_fixo ?? ''}" id="${mpId}-cf-${cat.replace(/\s/g,'_')}"></td>
      <td>
        <button class="btn-save" onclick="saveSimple('${mpId}','${cat}','${statusId}',false)">Salvar</button>
        <span class="save-status" id="${statusId}"></span>
      </td>
    </tr>`;
  }).join('');

  return `
    <div class="section">
      <h2><span class="dot" style="background:${meta.cor}"></span>${meta.nome}</h2>
      <table>
        <thead><tr>${headers}</tr></thead>
        <tbody>${rowsHTML}</tbody>
      </table>
    </div>`;
}

async function saveSimple(mpId, cat, statusId, isAmazon) {
  const key = cat.replace(/\s/g,'_');
  const btn = event.target;
  btn.disabled = true;
  const campos = {
    comissao:   parseFloat(document.getElementById(`${mpId}-co-${key}`)?.value) || 0,
    custo_fixo: parseFloat(document.getElementById(`${mpId}-cf-${key}`)?.value) || 0,
  };
  if (isAmazon) campos.taxa_plano = parseFloat(document.getElementById(`amz-tp-${key}`)?.value) || 0;
  const error = await salvarRate(mpId, cat, campos);
  setStatus(document.getElementById(statusId), !error);
  btn.disabled = false;
}

async function saveML(cat, statusId) {
  const key = cat.replace(/\s/g,'_');
  const btn = event.target;
  btn.disabled = true;
  const campos = {
    classico:   parseFloat(document.getElementById(`ml-cl-${key}`)?.value) || 0,
    premium:    parseFloat(document.getElementById(`ml-pr-${key}`)?.value) || 0,
    custo_fixo: parseFloat(document.getElementById(`ml-cf-${key}`)?.value) || 0,
  };
  const error = await salvarRate('mercadolivre', cat, campos);
  setStatus(document.getElementById(statusId), !error);
  btn.disabled = false;
}

async function saveFaixa(id, statusId) {
  const btn = event.target;
  btn.disabled = true;
  const campos = {
    ate:      parseFloat(document.getElementById(`faixa-ate-${id}`)?.value) || 0,
    comissao: parseFloat(document.getElementById(`faixa-co-${id}`)?.value) || 0,
    fixo:     parseFloat(document.getElementById(`faixa-fx-${id}`)?.value) || 0,
  };
  const error = await salvarFaixa(id, campos);
  setStatus(document.getElementById(`status-faixa-${id}`), !error);
  btn.disabled = false;
}

function buildShopeeSection(faixas) {
  const rows = faixas.map(f => {
    const ateDisplay = f.ate >= 9999999 ? '∞' : f.ate;
    return `<tr>
      <td><input class="td-input" type="number" step="0.01" value="${f.ate >= 9999999 ? 9999999 : f.ate}" id="faixa-ate-${f.id}" style="width:100px"></td>
      <td><input class="td-input" type="number" step="0.1" value="${f.comissao}" id="faixa-co-${f.id}"></td>
      <td><input class="td-input" type="number" step="0.01" value="${f.fixo}" id="faixa-fx-${f.id}"></td>
      <td>
        <button class="btn-save" onclick="saveFaixa(${f.id},'status-faixa-${f.id}')">Salvar</button>
        <span class="save-status" id="status-faixa-${f.id}"></span>
      </td>
    </tr>`;
  }).join('');

  return `
    <div class="section">
      <h2><span class="dot" style="background:#EE4D2D"></span>Shopee — Faixas de Preço</h2>
      <table>
        <thead><tr><th>Até R$</th><th>Comissão %</th><th>Fixo R$</th><th></th></tr></thead>
        <tbody>${rows}</tbody>
      </table>
    </div>`;
}

document.addEventListener('DOMContentLoaded', async () => {
  const session = await checkSession();
  if (!session) return;

  const isAdmin = await checkAdmin(session);
  if (!isAdmin) {
    window.location.href = 'index.html';
    return;
  }

  document.getElementById('user-email').textContent = session.user.email;

  // Carregar todos os dados
  const [ratesRes, faixasRes] = await Promise.all([
    supabase.from('marketplace_rates').select('*').order('id').order('categoria'),
    supabase.from('shopee_faixas').select('*').order('ate')
  ]);

  const loading = document.getElementById('loading');
  const content = document.getElementById('content');

  if (ratesRes.error || faixasRes.error) {
    loading.textContent = 'Erro ao carregar dados: ' + (ratesRes.error?.message || faixasRes.error?.message);
    return;
  }

  const rates = ratesRes.data;
  const faixas = faixasRes.data;

  let html = '';
  ['amazon', 'mercadolivre', 'magalu', 'netshoes'].forEach(mpId => {
    const rows = rates.filter(r => r.id === mpId);
    html += buildMpSection(mpId, rows);
  });
  html += buildShopeeSection(faixas);

  content.innerHTML = html;
  loading.style.display = 'none';
  content.style.display = '';
});
</script>

</body>
</html>
```

- [ ] **Step 2: Verificar manualmente no browser**

1. Abrir `admin.html` sem estar logado → redireciona para `login.html`
2. Fazer login com usuário normal (role='user') → redireciona para `index.html`
3. No Supabase Dashboard → Table Editor → `profiles` → editar o seu usuário para `role = 'admin'`
4. Abrir `admin.html` logado como admin → deve mostrar as tabelas editáveis
5. Alterar uma comissão → clicar "Salvar" → aparece "✓ Salvo" em verde
6. Verificar no Supabase → Table Editor → `marketplace_rates` que o valor foi atualizado
7. Abrir `index.html` → a calculadora deve usar o novo valor

- [ ] **Step 3: Commit**

```bash
git add admin.html
git commit -m "feat: admin.html painel de edição de taxas com RLS admin"
```

---

## Self-Review do Plano

**Cobertura do spec:**
- ✅ `login.html` — cadastro aberto + login (email/senha) + redirect após login
- ✅ `index.html` — guard de sessão + redirect se não logado + header com usuário + botão Sair + carregarTaxas()
- ✅ `admin.html` — verificação de role + redirect se não admin + edição de taxas
- ✅ Supabase SQL — profiles + trigger + RLS + dados iniciais
- ✅ `js/auth.js` — cliente centralizado + helpers compartilhados
- ✅ Admin promovido manualmente no Supabase (sem interface)
- ✅ Sem recuperação de senha, histórico, gerenciamento de usuários (fora do escopo)

**Sem placeholders:** todos os steps têm código completo ✅

**Consistência de tipos:**
- `checkSession()` retorna `Session | null` — usado em Task 3, 4, 5 ✅
- `checkAdmin(session)` retorna `boolean` — usado em Task 5 ✅
- `carregarTaxas()` retorna objeto no formato `MARKETPLACES_DATA` ou `null` — usado em Task 4 ✅
- `salvarRate(mpId, categoria, campos)` e `salvarFaixa(id, campos)` definidos e usados em Task 5 ✅
