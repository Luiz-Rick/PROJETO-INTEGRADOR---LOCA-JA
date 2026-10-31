// Lista URLs de imagem de produto embutidas no HTML (galerias via JS/JSON).
// Uso: node scripts/sonda_galeria.js <url> [palavra]
const url = process.argv[2];
const palavra = (process.argv[3] || '').toLowerCase();
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36';
(async () => {
  const r = await fetch(url, { headers: { 'user-agent': UA } });
  const t = await r.text();
  const urls = new Set();
  for (const m of t.matchAll(/https?:[^"'\s\\]+?\.(?:webp|jpg|jpeg|png)/gi)) {
    let u = m[0].replace(/\\u0026/g, '&').replace(/\\\//g, '/');
    if (/icon|logo|favicon|banner|share|50TH|kuromi|\.svg/i.test(u)) continue;
    if (palavra && !u.toLowerCase().includes(palavra)) continue;
    urls.add(u);
  }
  console.log(r.status, url, urls.size + ' imgs');
  for (const u of urls) console.log(u);
})();
