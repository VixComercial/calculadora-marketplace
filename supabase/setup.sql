-- ============================================================
-- TABELA: profiles
-- ============================================================
CREATE TABLE IF NOT EXISTS profiles (
  id   uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin'))
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "profiles: leitura propria" ON profiles;
CREATE POLICY "profiles: leitura propria"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

-- Trigger: cria perfil com role='user' ao cadastrar
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, role)
  VALUES (NEW.id, 'user')
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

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

DROP POLICY IF EXISTS "rates: leitura autenticada" ON marketplace_rates;
CREATE POLICY "rates: leitura autenticada"
  ON marketplace_rates FOR SELECT
  USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "rates: update admin" ON marketplace_rates;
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

DROP POLICY IF EXISTS "faixas: leitura autenticada" ON shopee_faixas;
CREATE POLICY "faixas: leitura autenticada"
  ON shopee_faixas FOR SELECT
  USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "faixas: update admin" ON shopee_faixas;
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
('mercadolivre','Mercado Livre','#FFE600','Eletrônicos',       0, 6.75, 11, 16),
('mercadolivre','Mercado Livre','#FFE600','Celulares',          0, 6.75, 11, 16),
('mercadolivre','Mercado Livre','#FFE600','Informática',        0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Eletrodomésticos',   0, 6.75, 11, 16),
('mercadolivre','Mercado Livre','#FFE600','Casa e Decoração',   0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Moda e Vestuário',   0, 6.75, 14, 19),
('mercadolivre','Mercado Livre','#FFE600','Calçados',           0, 6.75, 14, 19),
('mercadolivre','Mercado Livre','#FFE600','Esporte e Lazer',    0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Brinquedos',         0, 6.75, 13, 18),
('mercadolivre','Mercado Livre','#FFE600','Livros',             0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Beleza e Saúde',     0, 6.75, 13, 18),
('mercadolivre','Mercado Livre','#FFE600','Alimentos e Bebidas',0, 6.75, 14, 19),
('mercadolivre','Mercado Livre','#FFE600','Ferramentas',        0, 6.75, 12, 17),
('mercadolivre','Mercado Livre','#FFE600','Automotivo',         0, 6.75, 12, 17)
ON CONFLICT (id, categoria) DO NOTHING;

INSERT INTO marketplace_rates (id, marketplace, cor, categoria, comissao, custo_fixo) VALUES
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
('magalu','Magalu','#0086FF','Alimentos e Bebidas',12, 0),
('magalu','Magalu','#0086FF','Ferramentas',       14, 0),
('magalu','Magalu','#0086FF','Automotivo',        14, 0),
('netshoes','Netshoes','#009BDE','Eletrônicos',       18, 2.49),
('netshoes','Netshoes','#009BDE','Celulares',          18, 2.49),
('netshoes','Netshoes','#009BDE','Informática',        18, 2.49),
('netshoes','Netshoes','#009BDE','Eletrodomésticos',   18, 2.49),
('netshoes','Netshoes','#009BDE','Casa e Decoração',   18, 2.49),
('netshoes','Netshoes','#009BDE','Moda e Vestuário',   22, 2.49),
('netshoes','Netshoes','#009BDE','Calçados',           22, 2.49),
('netshoes','Netshoes','#009BDE','Esporte e Lazer',    20, 2.49),
('netshoes','Netshoes','#009BDE','Brinquedos',         18, 2.49),
('netshoes','Netshoes','#009BDE','Livros',             15, 2.49),
('netshoes','Netshoes','#009BDE','Beleza e Saúde',     18, 2.49),
('netshoes','Netshoes','#009BDE','Alimentos e Bebidas',18, 2.49),
('netshoes','Netshoes','#009BDE','Ferramentas',        18, 2.49),
('netshoes','Netshoes','#009BDE','Automotivo',         18, 2.49)
ON CONFLICT (id, categoria) DO NOTHING;


-- ============================================================
-- DADOS: shopee_faixas
-- ============================================================
INSERT INTO shopee_faixas (ate, comissao, fixo) VALUES
  (79.99,   20, 4),
  (99.99,   14, 16),
  (199.99,  14, 20),
  (9999999, 14, 26)
ON CONFLICT DO NOTHING;
