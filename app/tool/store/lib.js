const { chromium } = require('playwright');
exports.open = async (url, lang, vp, scale=1, extra={}) => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: vp, deviceScaleFactor: scale });
  const p = await ctx.newPage();
  const st = extra.state ?? require('./state.js')(lang); delete extra.state;
  await p.addInitScript((st) => { if (!sessionStorage.getItem('init')) { sessionStorage.setItem('init','1'); localStorage.setItem('vorratskammer.state', JSON.stringify(JSON.stringify(st))); } }, st);
  await p.goto(url); await p.waitForTimeout(5000);
  await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await p.waitForTimeout(800);
  return { b, ctx, p };
};
exports.labels = async (p) => {
  const l = await p.$$eval('flt-semantics', els => els.map(e => (e.getAttribute('role')||'')+':'+(e.getAttribute('aria-label')||[...e.childNodes].filter(n=>n.nodeType===3||n.tagName==='SPAN').map(n=>n.textContent).join('')||'').slice(0,70)).filter(x=>x.length>2));
  return [...new Set(l)].join('\n');
};
exports.click = async (p, re, opts={}) => {
  const els = await p.$$('flt-semantics');
  for (const e of els) {
    const t = (await e.getAttribute('aria-label')) || (await e.evaluate(n => [...n.childNodes].filter(c=>c.nodeType===3||c.tagName==='SPAN').map(c=>c.textContent).join('')));
    if (t && re.test(t)) { const bx = await e.boundingBox(); if (!bx || bx.width===0) continue; await p.mouse.click(bx.x+bx.width/2, bx.y+bx.height/2); await p.mouse.move(1,1); await p.waitForTimeout(opts.wait ?? 1200); return true; }
  }
  for (const e of await p.$$('flt-semantics')) {
    const t = await e.evaluate(n => n.textContent);
    if (t && re.test(t.trim())) { const bx = await e.boundingBox(); if (!bx || bx.width===0) continue; await p.mouse.click(bx.x+bx.width/2, bx.y+bx.height/2); await p.mouse.move(1,1); await p.waitForTimeout(opts.wait ?? 1200); return true; }
  }
  throw new Error('not found: '+re);
};
exports.click = async (p, re, opts = {}) => {
  const box = await p.evaluate(([src, flags]) => {
    const re = new RegExp(src, flags);
    const own = (n) => n.getAttribute('aria-label') || [...n.childNodes].filter(c => c.nodeType === 3 || c.tagName === 'SPAN').map(c => c.textContent).join('');
    for (const pass of [own, (n) => (n.textContent || '').trim()]) {
      for (const e of document.querySelectorAll('flt-semantics')) {
        const t = pass(e); if (!t || !re.test(t)) continue;
        const r = e.getBoundingClientRect(); if (!r.width) continue;
        return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
      }
    }
    return null;
  }, [re.source, re.flags]);
  if (!box) throw new Error('not found: ' + re);
  await p.mouse.click(box.x, box.y); await p.mouse.move(1, 1);
  await p.waitForTimeout(opts.wait ?? 1200); return true;
};
