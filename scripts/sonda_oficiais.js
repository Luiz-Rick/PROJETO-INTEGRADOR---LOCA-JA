// Sonda páginas oficiais BR em busca de fotos de estúdio (og:image / imgs do carrossel).
// Uso: node scripts/sonda_oficiais.js [grupo]  (grupos: honda, yamaha, kawasaki, suzuki, vespa, bmw)
const grupos = {
  honda: [
    ['cg-160', 'https://www.honda.com.br/motos/street/city/cg160-start/'],
    ['biz-125', 'https://www.honda.com.br/motos/street/city/biz125/'],
    ['pop-110i', 'https://www.honda.com.br/motos/street/city/pop110i-es/'],
    ['pcx-160', 'https://www.honda.com.br/motos/street/scooter/pcx/'],
    ['lead-125', 'https://www.honda.com.br/motos/street/scooter/lead-125/'],
    ['landar-250', 'https://www.honda.com.br/motos/adventure/trail/xre-190/'],
    ['sahara-500', 'https://www.honda.com.br/motos/adventure/trail/sahara-300/'],
    ['cb-300f', 'https://www.honda.com.br/motos/street/naked/cb300f-twister/'],
    ['cb650r', 'https://www.honda.com.br/motos/street/naked/cb650r/'],
    ['xr-300', 'https://www.honda.com.br/motos/adventure/trail/xr-300l-tornado/'],
    ['cb-500h', 'https://www.honda.com.br/motos/street/naked/cb500-hornet/'],
    ['cb-750h', 'https://www.honda.com.br/motos/street/naked/hornet-750/'],
    ['elite-125', 'https://www.honda.com.br/motos/street/scooter/elite-125/'],
  ],
  yamaha: [
    ['fazer-250', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/fazer-250-abs/'],
    ['nmax-160', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/nmax160/'],
    ['xmax-300', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/xmax300/'],
    ['mt-03', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/mt03/'],
    ['mt-07', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/mt07/'],
    ['xsr-155', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/xsr155/'],
    ['freego-125', 'https://www.yamaha-motor.com.br/produtos/linha-motocicletas/freego-s125/'],
  ],
  kawasaki: [
    ['ninja-400', 'https://www.kawasaki.com.br/ninja/ninja-400'],
    ['z400', 'https://www.kawasaki.com.br/naked/z400'],
    ['ninja-400', 'https://www.kawasaki.com.br/'],
    ['z400', 'https://www.kawasaki.com.br/linha'],
  ],
  suzuki: [
    ['enkyn-125', 'https://www.suzuki.com.br/linha/enkyn'],
    ['enkyn-125', 'https://www.suzuki.com.br/'],
  ],
  vespa: [
    ['liberty-150', 'https://pt-br.vespa.com/modelos/liberty'],
    ['liberty-150', 'https://it.vespa.com/liberty'],
    ['liberty-150', 'https://www.piaggio.com.br/produtos/liberty'],
  ],
  bmw: [
    ['bmw-c-400-gt', 'https://www.bmw-motorrad.com/pt-br/motos/scooters/c-400-gt.html'],
    ['bmw-c-400-gt', 'https://www.bmw-motorrad.com/pt-BR/Motors/Bikes/Scooters/C-400-GT.html'],
  ],
};

const grupo = process.argv[2];
const alvos = grupo ? [[grupo, grupos[grupo] || []]] : Object.entries(grupos);

const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36';

function extraiImagens(html, url) {
  const base = new URL(url);
  const saias = [];
  // og:image / twitter:image
  for (const m of html.matchAll(/(?:property=["']og:image|name=["']twitter:image)["'][^>]*content=["']([^"']+)["']/g)) {
    saias.push(['og', new URL(m[1], base).href]);
  }
  // <img> com src (exclui svg/data-uri e ícones)
  for (const m of html.matchAll(/<img[^>]+src=["']([^"']+)["'][^>]*>/gi)) {
    const s = m[1];
    if (!s || s.startsWith('data:') || s.includes('.svg')) continue;
    saias.push(['img', new URL(s, base).href]);
  }
  // json-ld image
  for (const m of html.matchAll(/"image"\s*:\s*"([^"]+)"/g)) {
    try { saias.push(['jsonld', new URL(m[1], base).href]); } catch {}
  }
  return saias.slice(0, 14);
}

(async () => {
  for (const [nome, lista] of alvos) {
    console.log('=== ' + nome + ' ===');
    for (const [id, url] of lista) {
      try {
        const r = await fetch(url, { headers: { 'user-agent': UA } });
        const t = await r.text();
        if (!r.ok) { console.log(' ', r.status, url); continue; }
        console.log(' ', r.status, url, '(' + t.length + ' bytes)');
        for (const [tipo, href] of extraiImagens(t, url)) {
          console.log('   [' + tipo + '] ' + href);
        }
      } catch (e) {
        console.log('  ERR', url, e.message);
      }
    }
  }
})();
