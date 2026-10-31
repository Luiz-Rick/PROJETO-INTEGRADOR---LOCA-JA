// Para cada modelo, busca a melhor foto de estúdio (galeria/og) na página oficial BR.
// Saída: JSON id -> url (o primeiro candidato; revisamos depois).
const modelos = {
  'cg-160':      ['https://www.honda.com.br/motos/street/city/cg160-start/'],
  'cg-160-2021': ['https://www.honda.com.br/motos/street/city/cg160-start/'],
  'biz-125':     ['https://www.honda.com.br/motos/street/city/biz125/'],
  'pop-110i':    ['https://www.honda.com.br/motos/street/city/pop110i-es/'],
  'pcx-160':     ['https://www.honda.com.br/motos/street/scooter/pcx/'],
  'elite-125':   ['https://www.honda.com.br/motos/street/scooter/elite-125/'],
  'lead-125':    ['https://www.honda.com.br/motos/street/scooter/lead/','https://www.honda.com.br/motos/street/scooter/lead-125/','https://www.honda.com.br/motos/street/scooter/hondalead/'],
  'lander-250':  ['https://www.honda.com.br/motos/adventure/trail/xre-190/'],
  'sahara-500':  ['https://www.honda.com.br/motos/adventure/trail/sahara-300/'],
  'cb-300r':     ['https://www.honda.com.br/motos/street/naked/cb300f-twister/'],
  'cb650r':      ['https://www.honda.com.br/motos/street/naked/cb650r/'],
  'xr-300':      ['https://www.honda.com.br/motos/adventure/trail/xr-300l-tornado/'],
  'cb-500x':     ['https://www.honda.com.br/motos/street/naked/cb500-hornet/'],
  'cb-600f':     ['https://www.honda.com.br/motos/street/naked/hornet-750/'],
};
const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36';

function candidatas(html) {
  const set = new Set();
  for (const m of html.matchAll(/https?:[^"'\s\\]+?\.(?:webp|jpe?g|png)/gi)) {
    let u = m[0].replace(/\\u0026/g, '&').replace(/\\\//g, '/');
    if (/icon|logo|favicon|banner|share|50TH|kuromi|\.svg/i.test(u)) continue;
    set.add(u);
  }
  return [...set];
}
function prioridade(u) {
  let p = 0;
  if (/galeria/i.test(u)) p += 10;         // fotos de produto
  if (/EST|studio|estudo|branco|white/i.test(u)) p += 5;
  if (/og|share/i.test(u)) p += 8;          // og:image costuma ser foto limpa
  if (/\.webp$/i.test(u)) p += 2;
  return p;
}

(async () => {
  const saida = {};
  for (const [id, urls] of Object.entries(modelos)) {
    let achadas = [];
    for (const u of urls) {
      try {
        const r = await fetch(u, { headers: { 'user-agent': UA } });
        if (!r.ok) { console.log(id, r.status, u); continue; }
        const t = await r.text();
        achadas = candidatas(t).sort((a, b) => prioridade(b) - prioridade(a));
        if (achadas.length) break;
      } catch (e) { console.log(id, 'ERR', u, e.message); }
    }
    saida[id] = achadas.slice(0, 8);
    console.log('\n### ' + id);
    achadas.slice(0, 8).forEach((x, i) => console.log(' ' + i + ' ' + x));
  }
  require('fs').writeFileSync('scripts/_candidatas_honda.json', JSON.stringify(saida, null, 2));
})();
