// node video.js <device iphone|ipad> <lang> <out.mp4>
const L = require('./lib.js');
const fs = require('fs'); const { execFileSync } = require('child_process');
const [dev, lang, out] = process.argv.slice(2);
const V = { iphone: { w: 443, h: 960 }, ipad: { w: 600, h: 800 } }[dev];
const de = lang === 'de';
const t = (d, e) => new RegExp(de ? d : e);
(async () => {
  const { b, p } = await L.open('http://localhost:8101/', lang, { width: V.w, height: V.h }, 2);
  // Aufwärmen: alle Szenenbilder einmal laden (Browser-Cache), dann neu starten
  for (const st of [['^Mehr$','^More$'],['^Küche','^Kitchen'],['^Zurück$','^Back$'],['^Mehr$','^More$'],['^Draußen','^Outside'],['^Auto$','^Car$'],['In den Wald','Drive into the forest']]) await L.click(p, t(...st), { wait: 2500 });
  await p.evaluate(() => { sessionStorage.removeItem('init'); });
  await p.reload(); await p.waitForTimeout(5000);
  await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await p.waitForTimeout(800);
  // Tipp-Anzeige: Kreis an der Klickstelle
  await p.evaluate(() => {
    const st = document.createElement('style');
    st.textContent = '.tap{position:fixed;width:44px;height:44px;margin:-22px 0 0 -22px;border-radius:50%;background:rgba(255,255,255,.55);border:2px solid rgba(40,60,40,.5);pointer-events:none;z-index:99999;animation:tp .6s ease-out forwards}@keyframes tp{0%{transform:scale(.4);opacity:1}100%{transform:scale(1.3);opacity:0}}';
    document.head.appendChild(st);
    window.__tap = (x, y) => { const d = document.createElement('div'); d.className = 'tap'; d.style.left = x + 'px'; d.style.top = y + 'px'; document.body.appendChild(d); setTimeout(() => d.remove(), 700); };
  });
  const origClick = p.mouse.click.bind(p.mouse);
  p.mouse.click = async (x, y, o) => { await p.evaluate(([x, y]) => window.__tap(x, y), [x, y]); await p.waitForTimeout(180); return origClick(x, y, o); };
  const dir = `frames-${dev}-${lang}`; fs.rmSync(dir, { recursive: true, force: true }); fs.mkdirSync(dir);
  const cdp = await p.context().newCDPSession(p);
  const frames = [];
  cdp.on('Page.screencastFrame', async (f) => {
    const n = frames.length; fs.writeFileSync(`${dir}/${String(n).padStart(5, '0')}.jpg`, Buffer.from(f.data, 'base64'));
    frames.push(f.metadata.timestamp); cdp.send('Page.screencastFrameAck', { sessionId: f.sessionId }).catch(() => {});
  });
  await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 95, maxWidth: V.w * 2, maxHeight: V.h * 2, everyNthFrame: 1 });
  const w = (ms) => p.waitForTimeout(ms);
  const c = async (d, e, ms = 1600) => L.click(p, t(d, e), { wait: ms });
  const scroll = async (dy, steps = 12) => { await p.mouse.move(V.w / 2, V.h * 0.6); for (let i = 0; i < steps; i++) { await p.mouse.wheel(0, dy / steps); await w(30); } await w(700); };
  await w(dev === 'ipad' ? 700 : 1800);
  await c('^Stromausfall', '^Power outage', 2200);
  await c('^Standard', '^Standard', 700);
  await c('Was für 10 Tage', 'Still missing for', 900);
  await scroll(420); await w(300);
  await c('^Mehr$', '^More$', 600); await c('^Küche', '^Kitchen', 2000);
  await c('^Zurück$', '^Back$', 700);
  await c('^Mehr$', '^More$', 600); await c('^Draußen', '^Outside', 1800);
  await c('^Auto$', '^Car$', 1600);
  await c('In den Wald', 'Drive into the forest', 2000);
  await c('Zum Ausprobieren', 'Try it yourself', 1200);
  await c('^Knoten', '^Knots', 1000);
  await c('^Achterknoten', '^Figure-eight', 1200);
  for (let i = 0; i < 3; i++) { try { await c('^Weiter', '^Next', 1000); } catch (e) { break; } }
  await w(600);
  await cdp.send('Page.stopScreencast');
  await b.close();
  // concat-Liste mit echten Frame-Dauern
  let list = '';
  for (let i = 0; i < frames.length; i++) {
    const d = i + 1 < frames.length ? frames[i + 1] - frames[i] : 1.5;
    list += `file '${String(i).padStart(5, '0')}.jpg'\nduration ${d.toFixed(4)}\n`;
  }
  list += `file '${String(frames.length - 1).padStart(5, '0')}.jpg'\n`;
  fs.writeFileSync(`${dir}/list.txt`, list);
  const total = frames[frames.length - 1] - frames[0] + 1.5;
  console.log(dev, lang, 'frames', frames.length, 'dauer', total.toFixed(1));
  execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', `${dir}/list.txt`,
    '-f', 'lavfi', '-i', 'anullsrc=channel_layout=stereo:sample_rate=44100',
    '-vf', `scale=${V.w * 2}:${V.h * 2}:flags=lanczos,fps=30,format=yuv420p`,
    '-c:v', 'libx264', '-profile:v', 'high', '-level', '4.0', '-preset', 'slow', '-crf', '16', '-maxrate', '10M', '-bufsize', '20M',
    '-c:a', 'aac', '-b:a', '256k', '-shortest', '-movflags', '+faststart', '-r', '30', '-t', '29.5', out]);
})().catch(e => { console.error(e); process.exit(1); });
