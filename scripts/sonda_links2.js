// Sonda homepages para achar links de modelo. Uso: node scripts\sonda_links2.js <base> <palavra> [palavra2...]
const base = process.argv[2];
const palavras = process.argv.slice(3).map((p) => p.toLowerCase());
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36';
(async () => {
  const r = await fetch(base, { headers: { 'user-agent': UA } });
  console.log(r.status, base, '->', r.headers.get('location') || '');
  const t = await r.text();
  const links = new Set();
  for (const m of t.matchAll(/href=["']([^"']+)["']/gi)) links.add(m[1]);
  const ok = [...links].filter((l) => palavras.some((p) => l.toLowerCase().includes(p)));
  for (const l of ok.slice(0, 40)) console.log(l);
})();
