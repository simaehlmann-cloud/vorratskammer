// node kaufblatt.js <url> <de|en> <out.png>  – Kaufblatt für die In-App-Kauf-Prüfung (1206×2622)
const L = require('./lib.js');
(async () => {
  const [url, lang, out] = process.argv.slice(2);
  const { b, p } = await L.open(url, lang, { width: 402, height: 874 }, 3);
  await L.click(p, lang === 'de' ? /^Mehr$/ : /^More$/, { wait: 800 });
  await L.click(p, lang === 'de' ? /^Vollversion/ : /^Full version/, { wait: 2500 });
  await p.screenshot({ path: out });
  await b.close();
})().catch((e) => { console.error(e.message); process.exit(1); });
