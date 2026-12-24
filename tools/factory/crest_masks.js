// The flat drawings of the crests as masks for crests.py:  node tools/factory/crest_masks.js <mask dir> [ready/gift]
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
(async () => {
  const from = path.join(__dirname, process.argv[3] || 'ready/crest'), out = process.argv[2]; fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 512, height: 512 } });
  for (const f of fs.readdirSync(from).filter(f => f.endsWith('.svg')).sort()) {
    await p.setContent('<body style="margin:0;background:transparent"><img width=512 height=512 style="display:block" src="data:image/svg+xml;base64,' + fs.readFileSync(path.join(from, f)).toString('base64') + '">');
    await p.waitForFunction(() => document.images[0].complete); await p.screenshot({ path: path.join(out, f.replace('.svg', '.png')), omitBackground: true });
  }
  await b.close();
})();
