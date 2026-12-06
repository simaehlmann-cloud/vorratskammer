// node compose.js <device> <lang> <outdir>
const { chromium } = require('playwright');
const fs = require('fs'); const path = require('path');
const [dev, lang, outdir] = process.argv.slice(2);
const C = JSON.parse(fs.readFileSync('captions.json'))[lang];
const W = dev === 'ipad' ? 2064 : 1206, H = dev === 'ipad' ? 2752 : 2622;
const shotW = Math.round(W * (dev === 'ipad' ? 0.78 : 0.80));
const top = Math.round(H * (dev === 'ipad' ? 0.205 : 0.215));
const fsH = Math.round(W * (dev === 'ipad' ? 0.05 : 0.073));
const fsS = Math.round(fsH * 0.5);
const FB = fs.readFileSync('/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf').toString('base64');
const FM = fs.readFileSync('/usr/share/fonts/opentype/inter/Inter-Medium.otf').toString('base64');
(async () => {
  fs.mkdirSync(outdir, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: W, height: H }, deviceScaleFactor: 1 });
  for (const [name, [h, s]] of Object.entries(C)) {
    const img = fs.readFileSync(`raw/${dev}-${lang}/${name}.png`).toString('base64');
    const bez = Math.round(W * 0.012), rad = Math.round(shotW * (dev === 'ipad' ? 0.035 : 0.09));
    await p.setContent(`<!doctype html><html><head><style>
      @font-face{font-family:D;src:url(data:font/otf;base64,${FB})}
      @font-face{font-family:T;src:url(data:font/otf;base64,${FM})}
      html,body{margin:0;width:${W}px;height:${H}px;overflow:hidden}
      body{background:radial-gradient(120% 70% at 50% 0%,#5E8160 0%,#3E5C42 55%,#2C4430 100%);font-family:D;color:#F6F3E8}
      .t{position:absolute;left:0;right:0;top:${Math.round(H*0.055)}px;text-align:center;padding:0 ${Math.round(W*0.07)}px}
      h1{text-wrap:balance;font-size:${fsH}px;line-height:1.12;margin:0;letter-spacing:-0.01em}
      p{text-wrap:balance;font-family:T;font-size:${fsS}px;line-height:1.3;margin:${Math.round(fsS*0.7)}px 0 0;color:#DCE6D5}
      .f{position:absolute;left:${(W-shotW)/2 - bez}px;top:${top}px;width:${shotW}px;padding:${bez}px;background:#1C261E;border-radius:${rad+bez}px;box-shadow:0 ${W*0.02}px ${W*0.06}px rgba(0,0,0,.45)}
      .f img{display:block;width:100%;border-radius:${rad}px}
    </style></head><body><div class="t"><h1>${h}</h1><p>${s}</p></div><div class="f"><img src="data:image/png;base64,${img}"></div></body></html>`, { waitUntil: 'load' });
    await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(150);
    await p.screenshot({ path: path.join(outdir, `${name}.png`) });
  }
  await b.close();
})();
