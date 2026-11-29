// Mesure les rects attendus dans un vrai moteur flexbox (Google Chrome headless, via puppeteer-core).
// v2 : marges auto, pourcentages, conteneurs imbriqués (items avec children), min-width:auto.
const fs = require('fs');
const puppeteer = require('puppeteer-core');
const [, , inFile, outFile] = process.argv;
const cases = JSON.parse(fs.readFileSync(inFile, 'utf8'));
const len = (v, d = '0px') => (v == null ? d : typeof v === 'number' ? v + 'px' : v); // "NN%", "auto"
const box = v => (v == null ? '0px' : typeof v === 'object' ? [v.top, v.right, v.bottom, v.left].map(x => len(x)).join(' ') : len(v));
const isPct = v => typeof v === 'string' && v.endsWith('%');
const containerCss = s => [`display:flex`, `flex-direction:${s.direction || 'row'}`, `flex-wrap:${s.wrap || 'nowrap'}`,
  `justify-content:${s.justifyContent || 'flex-start'}`, `align-items:${s.alignItems || 'stretch'}`, `align-content:${s.alignContent || 'normal'}`,
  `padding:${box(s.padding)}`, `row-gap:${len(s.rowGap ?? s.gap)}`, `column-gap:${len(s.columnGap ?? s.gap)}`];
function item(i) {
  const t = [`box-sizing:border-box`, `margin:${box(i.margin)}`, `flex-grow:${i.grow ?? 0}`, `flex-shrink:${i.shrink ?? 1}`,
    `flex-basis:${i.basis == null ? 'auto' : len(i.basis)}`, `min-width:${len(i.minWidth)}`, `min-height:${len(i.minHeight)}`,
    `max-width:${len(i.maxWidth, 'none')}`, `max-height:${len(i.maxHeight, 'none')}`, `order:${i.order ?? 0}`, `align-self:${i.alignSelf ?? 'auto'}`];
  if (isPct(i.width)) t.push(`width:${i.width}`);
  if (isPct(i.height)) t.push(`height:${i.height}`);
  if (i.children) {
    if (typeof i.width === 'number') t.push(`width:${i.width}px`);
    return `<div id="${i.id}" style="${t.concat(containerCss(i.style || {})).join(';')}">${i.children.map(item).join('')}</div>`;
  }
  const w = typeof i.width === 'number' ? i.width : 0, h = typeof i.height === 'number' ? i.height : 0;
  return `<div id="${i.id}" style="${t.join(';')}"><div style="width:${w}px;height:${h}px;flex:none"></div></div>`;
}
const ids = items => items.flatMap(i => [i.id, ...(i.children ? ids(i.children) : [])]);
function html(c) {
  const k = c.container;
  return `<div style="position:absolute;left:${k.left}px;top:${k.top}px;width:${k.width}px;height:${k.height}px">` +
    `<div id="flexbox" style="${['box-sizing:border-box', 'width:100%', 'height:100%'].concat(containerCss(c.style)).join(';')}">${c.items.map(item).join('')}</div></div>`;
}
(async () => {
  const b = await puppeteer.launch({ executablePath: process.env.CHROME_PATH || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox'] });
  const p = await b.newPage();
  await p.setContent('<!doctype html><html><body style="margin:0"><div id="root" style="position:relative"></div></body></html>');
  const out = [];
  for (const c of cases) {
    const rects = await p.evaluate((h, ids) => {
      const root = document.getElementById('root'); root.innerHTML = h;
      return ids.map(id => { const r = document.getElementById(id).getBoundingClientRect(); return { id, left: r.left, top: r.top, width: r.width, height: r.height }; });
    }, html(c), ids(c.items));
    out.push(Object.assign({}, c, { expected: rects }));
  }
  fs.writeFileSync(outFile, JSON.stringify({ engine: 'Google Chrome ' + (await b.version()), generated: new Date().toISOString(), cases: out }, null, 1));
  console.log('ok', out.length, await b.version());
  await b.close();
})();
