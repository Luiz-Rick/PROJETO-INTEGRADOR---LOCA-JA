/* Baixa uma foto real de cada modelo do catálogo (Wikipedia/Wikimedia Commons)
 * e salva em assets/images/<id>.jpg (ou .png).
 * Uso: node scripts/baixar_fotos.js [id opcional para baixar só um]
 */
const fs = require('fs');
const path = require('path');
const https = require('https');

const UA = 'LocaJaCatalogDownloader/1.0 (catalogo editorial de locacao de motos)';
const DEST = path.join(__dirname, '..', 'assets', 'images');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function http(url, tries) {
  tries = tries || 4;
  for (let t = 0; ; t++) {
    await sleep(1200);
    try {
      return await new Promise((resolve, reject) => {
        const req = https.get(
          url,
          { headers: { 'User-Agent': UA, Accept: '*/*' } },
          (res) => {
            if ([301, 302, 307, 308].includes(res.statusCode) && res.headers.location) {
              res.resume();
              resolve(http(new URL(res.headers.location, url).toString(), t + 1));
              return;
            }
            if (res.statusCode !== 200) {
              res.resume();
              reject(new Error('HTTP ' + res.statusCode));
              return;
            }
            const chunks = [];
            res.on('data', (c) => chunks.push(c));
            res.on('end', () => resolve(Buffer.concat(chunks)));
            res.on('error', reject);
          }
        );
        req.on('error', reject);
        req.setTimeout(45000, () => req.destroy(new Error('timeout')));
      });
    } catch (e) {
      if (e.message === 'HTTP 429' && t < tries - 1) {
        await sleep(8000 * (t + 1));
        continue;
      }
      throw e;
    }
  }
}

// Nome do arquivo (File:) da imagem principal de um artigo da Wikipedia.
async function arquivoDoArtigo(lang, titulo) {
  const url =
    'https://' + lang + '.wikipedia.org/w/index.php?title=' + encodeURIComponent(titulo) + '&action=raw';
  const txt = (await http(url)).toString('utf8');
  if (!txt || txt.length < 40 || /^#(REDIRECT|NOARTICLE)/m.test(txt.slice(0, 200))) {
    return null;
  }
  let nome = null;
  const mInfo = txt.match(/\|\s*(?:image|imagem)\s*=\s*([^\n]*)/i);
  if (mInfo) {
    const mFile = mInfo[1].match(/(?:File|Imagem|Ficheiro)\s*[:=]\s*([^\n|{}]+?\.(?:jpe?g|png))/i);
    if (mFile) nome = mFile[1];
  }
  if (!nome) {
    const m = txt.match(/(?:File|Imagem|Ficheiro)\s*[:=]\s*([^\n|{}]+?\.(?:jpe?g|png))/i);
    if (m) nome = m[1];
  }
  if (!nome) return null;
  nome = nome.trim().replace(/\{\{[^{}]*\}\}/g, '').replace(/^\d+x\d+(\s*px)?\s*/i, '').trim();
  return /\.(jpe?g|png)$/i.test(nome) ? nome : null;
}

async function download(arquivo) {
  const url =
    'https://commons.wikimedia.org/wiki/Special:FilePath/' + encodeURIComponent(arquivo) + '?width=1600';
  const buf = await http(url);
  const tipo =
    buf.length > 3 && buf[0] === 0xff && buf[1] === 0xd8
      ? 'jpg'
      : buf.length > 4 && buf[0] === 0x89 && buf[1] === 0x50
        ? 'png'
        : null;
  if (!tipo) throw new Error('conteudo nao e imagem (' + buf.slice(0, 40).toString() + ')');
  return { buf, tipo };
}

async function buscaCommons(q) {
  const api =
    'https://commons.wikimedia.org/w/api.php?action=query&format=json&generator=search' +
    '&gsrnamespace=6&gsrlimit=10&gsrsearch=' + encodeURIComponent(q + ' filetype:bitmap') +
    '&prop=imageinfo&iiprop=size|mime';
  const j = JSON.parse((await http(api)).toString('utf8'));
  const pages = Object.values((j.query && j.query.pages) || {});
  const candidatas = pages
    .filter((p) => p.imageinfo && p.imageinfo[0] && ['image/jpeg', 'image/png'].includes(p.imageinfo[0].mime))
    .map((p) => ({ nome: p.title, largura: p.imageinfo[0].width || 0 }))
    .filter((c) => c.largura >= 700)
    .sort((a, b) => b.largura - a.largura);
  // Descarta nomes que nao citam o modelo (ex.: "Lambreta" na busca de "Biz").
  const palavras = q
    .toLowerCase()
    .split(/[^a-z0-9]+/)
    .filter((w) => w.length >= 3 && !['honda', 'yamaha', 'kawasaki', 'piaggio', 'suzuki', 'bmw', 'the'].includes(w));
  return candidatas.filter((c) => palavras.some((w) => c.nome.toLowerCase().includes(w))).map((c) => c.nome);
}

// [idArquivo, titulos wikipedia pt, titulos wikipedia en, busca commons]
const jobs = [
  ['cg-160', ['Honda CG 160'], ['Honda CG160'], 'Honda CG 160'],
  ['cg-160-2021', [], [], 'cg-160-copia'],
  ['biz-125', ['Honda Biz 125', 'Honda Biz'], ['Honda Biz 125'], 'Honda Biz 125'],
  ['fazer-250', ['FZ25', 'Yamaha Fazer 250'], ['Yamaha FZ25'], 'Yamaha FZ25'],
  ['pcx-160', ['Honda PCX 160'], ['Honda PCX 160'], 'Honda PCX 160'],
  ['lander-250', ['XRE 190'], ['Honda XRE 190'], 'Honda XRE 190'],
  ['sahara-500', ['Honda XRE 300 Sahara', 'Honda XRE 300'], ['Honda XRE 300 Sahara'], 'Honda XRE 300'],
  ['pop-110i', ['Honda Pop 110i'], ['Honda Pop 110i'], 'Honda Pop 110i'],
  ['elite-125', ['Honda Elite 125'], ['Honda Elite 125'], 'Honda Elite 125'],
  ['nmax-160', ['Yamaha NMAX'], ['Yamaha NMAX'], 'Yamaha NMAX'],
  ['cb650r', ['Honda CB650R'], ['Honda CB650R'], 'Honda CB650R'],
  ['xmax-300', ['Yamaha XMAX'], ['Yamaha XMAX'], 'Yamaha XMAX 300'],
  ['mt-03', ['Yamaha MT-03'], ['Yamaha MT-03'], 'Yamaha MT-03'],
  ['cb-600f', ['Honda CB600F'], ['Honda CB600F Hornet', 'Honda CB600F'], 'Honda CB600F'],
  ['xr-300', ['Honda XR 300'], ['Honda XR300'], 'Honda XR300'],
  ['cb-500x', ['Honda CB 500X'], ['Honda CB500X'], 'Honda CB500X'],
  ['cb-300r', ['Honda CB 300R'], ['Honda CB300R'], 'Honda CB300R'],
  ['xsr-155', ['Yamaha XSR 155'], ['Yamaha XSR155'], 'Yamaha XSR155'],
  ['mt-07', ['Yamaha MT-07'], ['Yamaha MT-07'], 'Yamaha MT-07'],
  ['ninja-400', ['Kawasaki Ninja 400'], ['Kawasaki Ninja 400'], 'Kawasaki Ninja 400'],
  ['z400', ['Kawasaki Z400'], ['Kawasaki Z400'], 'Kawasaki Z400'],
  ['lead-125', ['Honda Lead 125'], ['Honda Lead 125'], 'Honda Lead 125'],
  ['freego-125', ['Yamaha FreeGo 125'], ['Yamaha Freego'], 'Yamaha FreeGo'],
  ['liberty-150', ['Piaggio Liberty 150'], ['Piaggio Liberty 150'], 'Piaggio Liberty 150'],
  ['enkyn-125', ['Suzuki Enkyn 125'], ['Suzuki Enkyn 125'], 'Suzuki Enkyn 125'],
  ['bmw-c-400-gt', ['BMW C 400 GT'], ['BMW C400GT', 'BMW C 400 GT'], 'BMW C 400 GT'],
];

(async () => {
  const somente = process.argv[2];
  const falhas = [];
  for (const [id, pts, ens, busca] of jobs) {
    if (somente && id !== somente) continue;
    console.log('... ' + id);
    try {
      let alvo = null;
      let origem = '';
      if (busca.endsWith('-copia')) {
        const base = busca.slice(0, -6);
        const origemArquivo = ['.jpg', '.png'].map((e) => path.join(DEST, base + e)).find(fs.existsSync);
        if (!origemArquivo) throw new Error('nao achei ' + base);
        fs.copyFileSync(origemArquivo, path.join(DEST, id + path.extname(origemArquivo)));
        console.log('OK    ' + id + ' (copia de ' + base + ')');
        continue;
      }
      for (const t of [...pts.map((x) => ['pt', x]), ...ens.map((x) => ['en', x])]) {
        try {
          const nome = await arquivoDoArtigo(t[0], t[1]);
          if (nome) {
            alvo = nome;
            origem = 'wikipedia ' + t[0] + ': ' + t[1];
            break;
          }
        } catch (e) {
          console.log('      artigo ' + t[0] + '/' + t[1] + ': ' + e.message);
        }
      }
      if (!alvo) {
        const cands = await buscaCommons(busca);
        if (cands.length) {
          alvo = cands[0];
          origem = 'commons buscou "' + busca + '" (' + cands.length + ' candidatas)';
        }
      }
      if (!alvo) throw new Error('nenhum candidato');
      const { buf, tipo } = await download(alvo);
      const destino = path.join(DEST, id + '.' + tipo);
      fs.writeFileSync(destino, buf);
      console.log('OK    ' + id + '  [' + origem + ']  ' + alvo + ' -> ' + (buf.length / 1024).toFixed(0) + ' KB (' + tipo + ')');
    } catch (e) {
      console.log('FALHA   ' + id + ': ' + e.message);
      falhas.push(id);
    }
  }
  console.log(falhas.length ? '\nFalhas: ' + falhas.join(', ') : '\nTudo baixado.');
  process.exit(0);
})();
