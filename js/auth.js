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
