# Sistema de Login e Banco de Dados — Design Spec
**Data:** 2026-06-28  
**Status:** Aprovado

---

## 1. Objetivo

Adicionar autenticação com email/senha à calculadora de marketplace, usando Supabase Auth. A calculadora passa a ser acessível apenas para usuários logados. Um painel admin permite editar as taxas dos marketplaces diretamente no banco de dados.

---

## 2. Escopo

**Incluído:**
- Tela de login e cadastro (`login.html`)
- Proteção da calculadora por sessão (`index.html`)
- Painel admin para edição de taxas (`admin.html`)
- Banco de dados Supabase com tabelas de taxas e perfis de usuário
- Distinção de roles: `user` e `admin`

**Fora do escopo:**
- Recuperação de senha
- Confirmação de email
- Troca de email/senha pelo usuário
- Listagem ou gerenciamento de usuários pelo admin
- Cadastro de novos admins via interface (feito manualmente no Supabase)
- Histórico de cálculos por usuário

---

## 3. Tecnologia

- **Supabase Auth** — gerenciamento de sessões, email/senha
- **Supabase JS SDK** — carregado via CDN (`@supabase/supabase-js`)
- **HTML5 + CSS3 + JS ES6 vanilla** — sem framework, sem build
- **3 arquivos HTML estáticos** — sem backend próprio

---

## 4. Estrutura de Arquivos

```
├── login.html    — tela pública de login e cadastro
├── index.html    — calculadora (requer sessão ativa)
└── admin.html    — painel de edição de taxas (requer role = 'admin')
```

---

## 5. Banco de Dados Supabase

### Tabela `profiles`
```sql
CREATE TABLE profiles (
  id   uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin'))
);
```

Trigger automático que cria o perfil ao cadastrar:
```sql
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO profiles (id, role) VALUES (NEW.id, 'user');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();
```

### Tabela `marketplace_rates`
| Coluna | Tipo | Descrição |
|---|---|---|
| id | text | Chave do marketplace (ex: `amazon`) |
| marketplace | text | Nome legível (ex: `Amazon`) |
| cor | text | Cor hex (ex: `#FF9900`) |
| categoria | text | Nome da categoria |
| comissao | numeric | % de comissão padrão |
| custo_fixo | numeric | Custo fixo em R$ por venda |
| classico | numeric | % comissão clássico (só ML) |
| premium | numeric | % comissão premium (só ML) |
| taxa_plano | numeric | Taxa de plano em R$ (só Amazon) |

### Tabela `shopee_faixas`
| Coluna | Tipo | Descrição |
|---|---|---|
| id | serial | PK auto-increment |
| ate | numeric | Limite superior da faixa |
| comissao | numeric | % de comissão nessa faixa |
| fixo | numeric | Custo fixo em R$ nessa faixa |

---

## 6. Row Level Security (RLS)

### `profiles`
```sql
-- Usuário lê apenas seu próprio perfil
CREATE POLICY "profiles: leitura própria"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

-- Ninguém escreve via API (apenas o trigger)
```

### `marketplace_rates` e `shopee_faixas`
```sql
-- Leitura: qualquer usuário autenticado
CREATE POLICY "rates: leitura autenticada"
  ON marketplace_rates FOR SELECT
  USING (auth.role() = 'authenticated');

-- Escrita: somente admin
CREATE POLICY "rates: escrita admin"
  ON marketplace_rates FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
```
(Mesmas policies para `shopee_faixas`)

---

## 7. Fluxo de Autenticação

```
login.html
  └─► supabase.auth.signInWithPassword({ email, password })
        ├─ Erro    → exibe mensagem inline
        └─ Sucesso → redirect index.html

login.html (aba cadastro)
  └─► supabase.auth.signUp({ email, password })
        ├─ Erro    → exibe mensagem inline
        └─ Sucesso → login automático → redirect index.html

index.html (ao carregar)
  └─► supabase.auth.getSession()
        ├─ Sem sessão → redirect login.html
        └─ Com sessão → carregarTaxas() → renderTabela()

admin.html (ao carregar)
  └─► supabase.auth.getSession()
        ├─ Sem sessão → redirect login.html
        └─ Com sessão → busca profiles.role
              ├─ role !== 'admin' → redirect index.html
              └─ role === 'admin' → renderiza painel de edição
```

---

## 8. Telas

### `login.html`
- Duas abas: **Entrar** / **Criar conta**
- Campos: email + senha
- Botão de submit com loading state
- Mensagem de erro inline
- Visual consistente com a calculadora (mesmas cores e fontes)

### `index.html` (adições ao existente)
- Header ganha: nome/email do usuário logado + botão "Sair"
- Ao clicar "Sair": `supabase.auth.signOut()` → redirect login.html
- Taxas carregadas do Supabase com fallback para hardcoded

### `admin.html`
- Header: título "Painel Admin" + nome do usuário + botões "Calculadora" e "Sair"
- Tabela editável por marketplace/categoria com campos de comissão e custo fixo
- Seção separada para editar faixas da Shopee
- Botão "Salvar" por linha → UPDATE no Supabase → feedback visual de sucesso/erro
- Visual consistente com a calculadora

---

## 9. Configuração Supabase no HTML

```javascript
const SUPABASE_URL = '<URL_DO_PROJETO>';
const SUPABASE_KEY = '<ANON_KEY_PUBLICA>';
const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
```

A `anon key` é segura para expor no HTML pois o RLS protege todos os dados sensíveis.

---

## 10. Promoção de Admin

Não há interface para criar admins. O fluxo é:
1. Usuário se cadastra normalmente (role = 'user')
2. Dono do projeto acessa Supabase Dashboard → Table Editor → `profiles`
3. Edita manualmente `role` de `'user'` para `'admin'`
4. No próximo login, o usuário tem acesso ao `admin.html`

---

## 11. Critérios de Sucesso

1. Usuário não logado é redirecionado para `login.html` ao tentar acessar `index.html` ou `admin.html`
2. Cadastro cria conta e loga automaticamente
3. Login redireciona para `index.html`
4. Admin com `role = 'admin'` consegue editar taxas em `admin.html`
5. Usuário comum redirecionado para `index.html` se tentar acessar `admin.html`
6. Botão "Sair" encerra sessão e redireciona para `login.html`
