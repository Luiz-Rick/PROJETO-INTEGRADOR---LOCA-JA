// Extrai links de modelo de páginas Honda/Yamaha p/ calibrar a sonda.
const url = process.argv[2] || 'https://www.honda.com.br/motos/';
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36';
(async () => {
  const r = await fetch(url, { headers: { 'user-agent': UA } });
  console.log(r.status, url, r.headers.get('location') || '');
  const t = await r.text();
  const links = new Set();
  for (const m of t.matchAll(/href=["']([^"']+)["']/g)) {
    const h = m[1];
    if (/moto|scooter|bicicleta/i.test(h) && h.length < 120) links.add(h);
  }
  for (const l of links) console.log(l);
})();
