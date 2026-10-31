/* Sonda fontes para os modelos que faltam (categorias Commons + Wikidata). */
const H = { 'User-Agent': 'LocaJaCatalogDownloader/1.0' };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const f = async (u) => {
  for (let i = 0; ; i++) {
    await sleep(2000);
    const r = await fetch(u, { headers: H });
    if (r.status === 429 && i < 4) {
      await sleep(9000 * (i + 1));
      continue;
    }
    return r.json();
  }
};

(async () => {
  console.log('== CATEGORIAS COMMONS ==');
  for (const cat of [
    'Category:Honda CG 160',
    'Category:Honda CG160',
    'Category:Honda Pop',
    'Category:Honda Pop 110i',
    'Category:Honda XRE 190',
    'Category:Honda XRE 300',
    'Category:Honda XR 300',
    'Category:Suzuki Enkyn',
    'Category:Yamaha FZ25',
    'Category:Yamaha MT-03',
    'Category:Yamaha MT-07',
  ]) {
    try {
      const j = await f(
        'https://commons.wikimedia.org/w/api.php?action=query&format=json&generator=categorymembers' +
          '&gcmtitle=' + encodeURIComponent(cat) + '&gcmlimit=30&gcmtype=file&prop=imageinfo&iiprop=size|mime'
      );
      const ps = Object.values((j.query && j.query.pages) || {}).filter((p) => p.imageinfo);
      if (ps.length) {
        console.log(
          cat,
          '=>',
          ps
            .map((p) => p.title + ' [' + p.imageinfo[0].width + 'x' + p.imageinfo[0].height + ']')
            .slice(0, 10)
            .join(' | ')
        );
      } else {
        console.log(cat, '=> (vazia ou nao existe)');
      }
    } catch (e) {
      console.log(cat, 'ERRO', e.message);
    }
  }
  console.log('\n== WIKIDATA ==');
  for (const q of ['Honda Pop 110i', 'Honda XR 300', 'Suzuki Enkyn', 'Honda XRE 190', 'Honda CG 160', 'Yamaha FZ25']) {
    try {
      const s = await f(
        'https://www.wikidata.org/w/api.php?action=wbsearchentities&format=json&language=en&limit=4&search=' +
          encodeURIComponent(q)
      );
      const its = (s.search || []).filter((x) => x.repository === 'wikidata');
      if (!its.length) {
        console.log('BUSCA', q, '=> (nada)');
        continue;
      }
      const ids = its.slice(0, 3).map((x) => x.id).join('|');
      const g = await f(
        'https://www.wikidata.org/w/api.php?action=wbgetentities&format=json&props=sitelinks|images&ids=' + ids
      );
      for (const it of its.slice(0, 3)) {
        const e = g.entities[it.id];
        const imgs = e.images ? e.images.map((x) => x.source).join(',') : '(sem img)';
        const sl = e.sitelinks ? Object.keys(e.sitelinks).slice(0, 8).join(',') : '';
        console.log(it.id, it.label, '| img:', imgs, '| sites:', sl);
      }
    } catch (e) {
      console.log('BUSCA', q, 'ERRO', e.message);
    }
  }
  process.exit(0);
})();
