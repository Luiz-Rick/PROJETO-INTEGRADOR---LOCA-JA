// Captura og:image / twitter:image de uma lista de URLs.
// Uso: node scripts\sonda_og.js  (urls embutidas abaixo)
const alvos = {
  'cg-160': 'https://www.honda.com.br/motos/street/city/cg160-start/',
  'pcx-160': 'https://www.honda.com.br/motos/street/scooter/pcx/',
  'cb650r': 'https://www.honda.com.br/motos/street/naked/cb650r/',
  'cb-600f': 'https://www.honda.com.br/motos/street/naked/hornet-750/',
  'elite-125': 'https://www.honda.com.br/motos/street/scooter/elite-125/',
  'lead-125': 'https://www.honda.com.br/motos/street/scooter/adx-125/',
};
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36';
(async () => {
  for (const [id, u] of Object.entries(alvos)) {
    try {
      const r = await fetch(u, { headers: { 'user-agent': UA } });
      const t = await r.text();
      const og = t.match(/property=["']og:image["'][^>]*content=["']([^"']+)/i)
              || t.match(/content=["']([^"']+)["'][^>]*property=["']og:image["']/i);
      console.log(id, r.status, og ? og[1] : '(sem og)');
    } catch (e) { console.log(id, 'ERR', e.message); }
  }
})();
