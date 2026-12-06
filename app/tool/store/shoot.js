// node shoot.js <device iphone|ipad> <lang> [only]
const L = require('./lib.js');
const fs = require('fs');
const [dev, lang, only] = process.argv.slice(2);
const D = { iphone: { w: 402, h: 874, s: 3 }, ipad: { w: 688, h: 918, s: 3 } }[dev];
const de = lang === 'de';
const more = de ? '^Mehr$' : '^More$';
const list = de ? 'Alle Plätze als Liste' : 'All spots as a list';
const forest = [more, de ? '^Draußen' : '^Outside', de ? '^Auto$' : '^Car$', de ? 'In den Wald' : 'Drive into the forest', '~1500'];
const S = {
  '01-vorratsraum': [],
  '02-stromausfall': [de ? '^Stromausfall' : '^Power outage'],
  '03-einkaufsliste': [more, de ? '^Einkaufsliste' : '^Shopping list'],
  '04-kueche': [more, de ? '^Küche' : '^Kitchen', list],
  '05-draussen': [more, de ? '^Draußen' : '^Outside', list],
  '06-wald': [...forest, ...(dev === 'ipad' ? [list] : [])],
  '07-anleitungen': [...forest, de ? 'Zum Ausprobieren' : 'Try it', ...(dev === 'ipad' ? [] : [de ? '^Knoten' : '^Knots'])],
  '08-hausapotheke': [more, de ? '^Hausapotheke' : '^Open first aid'],
};
(async () => {
  fs.mkdirSync(`raw/${dev}-${lang}`, { recursive: true });
  for (const [name, steps] of Object.entries(S)) {
    if (only && !name.includes(only)) continue;
    const { b, p } = await L.open('http://localhost:8101/', lang, { width: D.w, height: D.h }, D.s);
    try {
      for (const s of steps) {
        if (s.startsWith('~')) await p.waitForTimeout(+s.slice(1));
        else await L.click(p, new RegExp(s), { wait: 1800 });
      }
      await p.waitForTimeout(1500);
      await p.screenshot({ path: `raw/${dev}-${lang}/${name}.png` });
      console.log('ok', dev, lang, name);
    } catch (e) { console.log('FAIL', dev, lang, name, e.message); }
    await b.close();
  }
})();
