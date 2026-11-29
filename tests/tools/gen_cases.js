// Génère les cas de test (entrées seulement) : cas écrits à la main + cas aléatoires à graine fixe.
const fs = require('fs');
let seed = 20261129;
const rnd = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
const ri = (a, b) => a + Math.floor(rnd() * (b - a + 1));
const pick = a => a[Math.floor(rnd() * a.length)];
const DIR = ['row', 'row-reverse', 'column', 'column-reverse'];
const WRAP = ['nowrap', 'wrap', 'wrap-reverse'];
const JC = ['flex-start', 'flex-end', 'center', 'space-between', 'space-around', 'space-evenly'];
const AI = ['stretch', 'flex-start', 'flex-end', 'center'];
const AC = ['stretch', 'flex-start', 'flex-end', 'center', 'space-between', 'space-around', 'space-evenly'];
const cases = [];
const box = (l, t, w, h) => ({ left: l, top: t, width: w, height: h });
const it = (id, w, h, extra = {}) => Object.assign({ id, width: w, height: h }, extra);

// --- cas manuels, une propriété à la fois
const three = () => [it('a', 50, 20), it('b', 80, 30), it('c', 40, 25)];
for (const d of DIR) cases.push({ name: `direction ${d}`, container: box(10, 20, 300, 200), style: { direction: d }, items: three() });
for (const j of JC) for (const d of ['row', 'column-reverse'])
  cases.push({ name: `justify ${j} ${d}`, container: box(0, 0, 320, 240), style: { direction: d, justifyContent: j, gap: 8 }, items: three() });
for (const a of AI) cases.push({ name: `alignItems ${a}`, container: box(0, 0, 300, 100), style: { alignItems: a }, items: three() });
for (const a of AC) for (const w of ['wrap', 'wrap-reverse'])
  cases.push({ name: `alignContent ${a} ${w}`, container: box(0, 0, 200, 300), style: { wrap: w, alignContent: a, rowGap: 6, columnGap: 4 },
    items: [it('a', 90, 30), it('b', 90, 40), it('c', 90, 20), it('d', 120, 25), it('e', 60, 35)] });
cases.push({ name: 'grow 1/2/0', container: box(0, 0, 400, 50), style: {}, items: [it('a', 50, 20, { grow: 1 }), it('b', 50, 20, { grow: 2 }), it('c', 50, 20)] });
cases.push({ name: 'grow + maxWidth (gel)', container: box(0, 0, 400, 50), style: {}, items: [it('a', 50, 20, { grow: 1, maxWidth: 80 }), it('b', 50, 20, { grow: 1 }), it('c', 50, 20, { grow: 1 })] });
cases.push({ name: 'shrink pondéré par basis', container: box(0, 0, 200, 50), style: {}, items: [it('a', 200, 20), it('b', 100, 20, { shrink: 2 }), it('c', 100, 20, { shrink: 0 })] });
cases.push({ name: 'shrink + minWidth (gel)', container: box(0, 0, 150, 50), style: {}, items: [it('a', 100, 20, { minWidth: 90 }), it('b', 100, 20), it('c', 100, 20)] });
cases.push({ name: 'basis 0 + grow (colonnes égales)', container: box(0, 0, 300, 50), style: { gap: 10 }, items: [it('a', 120, 20, { basis: 0, grow: 1 }), it('b', 20, 20, { basis: 0, grow: 1 }), it('c', 60, 20, { basis: 0, grow: 1 })] });
cases.push({ name: 'somme grow < 1', container: box(0, 0, 300, 50), style: {}, items: [it('a', 50, 20, { grow: 0.25 }), it('b', 50, 20, { grow: 0.25 })] });
cases.push({ name: 'somme shrink < 1', container: box(0, 0, 100, 50), style: {}, items: [it('a', 100, 20, { shrink: 0.2 }), it('b', 100, 20, { shrink: 0.2 })] });
cases.push({ name: 'order', container: box(0, 0, 300, 50), style: {}, items: [it('a', 50, 20, { order: 2 }), it('b', 50, 20, { order: -1 }), it('c', 50, 20), it('d', 50, 20, { order: 2 })] });
cases.push({ name: 'padding + marges', container: box(5, 5, 300, 120), style: { padding: { top: 10, right: 20, bottom: 5, left: 15 }, alignItems: 'center' },
  items: [it('a', 50, 20, { margin: { top: 4, right: 6, bottom: 0, left: 2 } }), it('b', 50, 30, { margin: 10 })] });
cases.push({ name: 'alignSelf mixte', container: box(0, 0, 300, 100), style: { alignItems: 'center' }, items: [it('a', 50, 20, { alignSelf: 'flex-start' }), it('b', 50, 20, { alignSelf: 'stretch', maxHeight: 60 }), it('c', 50, 20, { alignSelf: 'flex-end' }), it('d', 50, 20)] });
cases.push({ name: 'débordement center', container: box(0, 0, 100, 50), style: { justifyContent: 'center' }, items: [it('a', 80, 20, { shrink: 0 }), it('b', 80, 20, { shrink: 0 })] });
cases.push({ name: 'débordement space-around', container: box(0, 0, 100, 50), style: { justifyContent: 'space-around' }, items: [it('a', 80, 20, { shrink: 0 }), it('b', 80, 20, { shrink: 0 })] });
cases.push({ name: 'débordement space-between', container: box(0, 0, 100, 50), style: { justifyContent: 'space-between' }, items: [it('a', 80, 20, { shrink: 0 }), it('b', 80, 20, { shrink: 0 })] });
cases.push({ name: 'un seul item space-between', container: box(0, 0, 200, 50), style: { justifyContent: 'space-between' }, items: [it('a', 50, 20)] });
cases.push({ name: 'wrap + grow par ligne', container: box(0, 0, 250, 200), style: { wrap: 'wrap', gap: 10 }, items: [it('a', 100, 20, { grow: 1 }), it('b', 100, 30, { grow: 1 }), it('c', 100, 20, { grow: 1 }), it('d', 50, 20)] });
cases.push({ name: 'align-content overflow center', container: box(0, 0, 100, 60), style: { wrap: 'wrap', alignContent: 'center' }, items: [it('a', 80, 40), it('b', 80, 40)] });
cases.push({ name: 'align-content overflow space-around', container: box(0, 0, 100, 60), style: { wrap: 'wrap', alignContent: 'space-around' }, items: [it('a', 80, 40), it('b', 80, 40)] });
cases.push({ name: 'stretch + min/max cross', container: box(0, 0, 200, 100), style: {}, items: [it('a', 50, 20, { minHeight: 120 }), it('b', 50, 20, { maxHeight: 40 })] });
cases.push({ name: 'column wrap', container: box(0, 0, 300, 100), style: { direction: 'column', wrap: 'wrap', gap: 5, alignItems: 'flex-start' }, items: [it('a', 60, 40), it('b', 80, 40), it('c', 40, 40), it('d', 70, 40)] });

// --- débordements (espace libre négatif) : justify-content et align-content, sens normal et inversé
for (const d of DIR) for (const j of JC)
  cases.push({ name: `overflow justify ${j} ${d}`, container: box(0, 0, 100, 100), style: { direction: d, justifyContent: j }, items: [it('a', 80, 70, { shrink: 0 }), it('b', 60, 50, { shrink: 0 })] });
for (const w of ['wrap', 'wrap-reverse']) for (const a of AC) for (const d of ['row', 'column'])
  cases.push({ name: `overflow alignContent ${a} ${w} ${d}`, container: box(0, 0, 100, 100), style: { direction: d, wrap: w, alignContent: a, gap: 4 }, items: [it('a', 80, 70), it('b', 80, 70)] });

// --- cas aléatoires
for (let n = 0; n < 1000; n++) {
  const style = { direction: pick(DIR), wrap: pick(WRAP), justifyContent: pick(JC), alignItems: pick(AI), alignContent: pick(AC) };
  if (rnd() < 0.5) style.gap = ri(0, 12); else { if (rnd() < 0.5) style.rowGap = ri(0, 10); if (rnd() < 0.5) style.columnGap = ri(0, 10); }
  if (rnd() < 0.4) style.padding = rnd() < 0.5 ? ri(0, 15) : { top: ri(0, 10), right: ri(0, 10), bottom: ri(0, 10), left: ri(0, 10) };
  const items = [];
  const k = ri(1, 7);
  for (let i = 0; i < k; i++) {
    const x = it('i' + i, ri(10, 120), ri(10, 80));
    if (rnd() < 0.4) x.grow = pick([0, 1, 1, 2, 3, 0.5]);
    if (rnd() < 0.3) x.shrink = pick([0, 1, 2, 3, 0.5]);
    if (rnd() < 0.25) x.basis = pick([0, ri(10, 150), 'auto']);
    if (rnd() < 0.15) x.minWidth = ri(0, 90);
    if (rnd() < 0.15) x.maxWidth = ri(20, 160);
    if (rnd() < 0.15) x.minHeight = ri(0, 70);
    if (rnd() < 0.15) x.maxHeight = ri(15, 120);
    if (rnd() < 0.25) x.margin = rnd() < 0.5 ? ri(0, 8) : { top: ri(0, 8), right: ri(0, 8), bottom: ri(0, 8), left: ri(0, 8) };
    if (rnd() < 0.2) x.order = ri(-2, 2);
    if (rnd() < 0.2) x.alignSelf = pick(['auto', ...AI]);
    items.push(x);
  }
  cases.push({ name: `random ${n}`, container: box(ri(0, 50), ri(0, 50), ri(60, 420), ri(40, 320)), style, items });
}
// ======================= v2 =======================
const v2 = [];
const add = c => v2.push(Object.assign(c, { v2: true }));
// marges auto, axe principal
add({ name: 'auto margin-left pousse à droite', container: box(0, 0, 300, 60), style: {}, items: [it('a', 50, 20), it('b', 50, 20, { margin: { left: 'auto' } }), it('c', 50, 20)] });
add({ name: 'auto margins centrent (main)', container: box(0, 0, 300, 60), style: { justifyContent: 'flex-end' }, items: [it('a', 50, 20, { margin: { left: 'auto', right: 'auto' } })] });
add({ name: 'auto margins partagées', container: box(0, 0, 300, 60), style: { gap: 10 }, items: [it('a', 50, 20, { margin: { right: 'auto' } }), it('b', 50, 20, { margin: 'auto' }), it('c', 50, 20)] });
add({ name: 'auto margin + grow (grow gagne)', container: box(0, 0, 300, 60), style: {}, items: [it('a', 50, 20, { margin: { left: 'auto' } }), it('b', 50, 20, { grow: 1 })] });
add({ name: 'auto margin débordement', container: box(0, 0, 100, 60), style: { justifyContent: 'center' }, items: [it('a', 80, 20, { shrink: 0, margin: { left: 'auto' } }), it('b', 80, 20, { shrink: 0 })] });
for (const d of DIR) add({ name: `auto margins ${d}`, container: box(0, 0, 260, 200), style: { direction: d }, items: [it('a', 50, 20, { margin: { left: 'auto', top: 'auto' } }), it('b', 40, 30, { margin: { right: 'auto', bottom: 'auto' } }), it('c', 30, 20, { margin: 'auto' })] });
// marges auto, axe transversal
add({ name: 'auto margin-top pousse en bas', container: box(0, 0, 300, 100), style: { alignItems: 'flex-start' }, items: [it('a', 50, 20, { margin: { top: 'auto' } }), it('b', 50, 20, { margin: { top: 'auto', bottom: 'auto' } }), it('c', 50, 20, { margin: { bottom: 'auto' } })] });
add({ name: 'auto margin cross empêche stretch', container: box(0, 0, 300, 100), style: {}, items: [it('a', 50, 20, { margin: { top: 'auto' } }), it('b', 50, 20)] });
add({ name: 'auto margin cross débordement', container: box(0, 0, 300, 40), style: { wrap: 'nowrap' }, items: [it('a', 50, 80, { margin: { top: 'auto', bottom: 10 } }), it('b', 50, 80, { margin: { bottom: 'auto' } })] });
for (const w of ['wrap', 'wrap-reverse']) add({ name: `auto margin cross ${w}`, container: box(0, 0, 150, 200), style: { wrap: w, alignContent: 'flex-start' }, items: [it('a', 60, 30, { margin: { top: 'auto' } }), it('b', 60, 60), it('c', 60, 20, { margin: { bottom: 'auto', top: 5 } }), it('d', 80, 40, { margin: 'auto' })] });
add({ name: 'auto margin cross débordement wrap-reverse', container: box(0, 0, 300, 40), style: { wrap: 'wrap-reverse' }, items: [it('a', 50, 80, { margin: { top: 'auto', bottom: 3 } }), it('b', 50, 80, { margin: { bottom: 'auto', top: 4 } })] });
// pourcentages
add({ name: 'basis %', container: box(0, 0, 400, 50), style: {}, items: [it('a', 10, 20, { basis: '25%' }), it('b', 10, 20, { basis: '50%' }), it('c', 10, 20, { basis: '10%', grow: 1 })] });
add({ name: 'width/height %', container: box(0, 0, 400, 200), style: {}, items: [it('a', '30%', 20), it('b', 40, '50%'), it('c', '20%', '25%', { alignSelf: 'center' })] });
add({ name: 'min/max %', container: box(0, 0, 400, 200), style: {}, items: [it('a', 10, 20, { grow: 1, maxWidth: '20%' }), it('b', 300, 20, { minWidth: '40%', maxHeight: '30%' }), it('c', 50, 20, { minHeight: '60%', alignSelf: 'flex-start' })] });
add({ name: 'marges % (largeur)', container: box(0, 0, 400, 200), style: {}, items: [it('a', 50, 20, { margin: '5%' }), it('b', 50, 20, { margin: { top: '10%', left: '2.5%', right: 0, bottom: 0 } })] });
add({ name: 'padding % (largeur)', container: box(0, 0, 400, 200), style: { padding: '5%' }, items: [it('a', 50, 20), it('b', 50, 20)] });
add({ name: 'padding % objet', container: box(10, 10, 300, 200), style: { padding: { top: '10%', right: 5, bottom: '2%', left: '12.5%' }, alignItems: 'flex-end' }, items: [it('a', 50, 20), it('b', 50, 20)] });
add({ name: 'gap %', container: box(0, 0, 300, 200), style: { wrap: 'wrap', rowGap: '10%', columnGap: '5%' }, items: [it('a', 100, 40), it('b', 100, 40), it('c', 100, 40), it('d', 100, 40)] });
add({ name: 'gap % column', container: box(0, 0, 300, 200), style: { direction: 'column', gap: '4%' }, items: [it('a', 100, 40), it('b', 100, 40), it('c', 100, 40)] });
// min-width: auto
add({ name: 'minWidth auto empêche shrink', container: box(0, 0, 200, 50), style: {}, items: [it('a', 150, 20, { minWidth: 'auto' }), it('b', 150, 20)] });
add({ name: 'minHeight auto column', container: box(0, 0, 200, 100), style: { direction: 'column' }, items: [it('a', 50, 80, { minHeight: 'auto' }), it('b', 50, 80)] });
add({ name: 'minWidth auto + width %', container: box(0, 0, 200, 50), style: {}, items: [it('a', '40%', 20, { minWidth: 'auto', basis: 300 }), it('b', 150, 20, { minWidth: 'auto', maxWidth: 60 })] });
// imbriqués
const kids = (p, n, w = 40, h = 20) => Array.from({ length: n }, (_, k) => it(`${p}${k}`, w + 10 * k, h + 5 * k));
add({ name: 'imbriqué row dans row', container: box(0, 0, 400, 120), style: { gap: 10 }, items: [it('a', 50, 20), { id: 'g', style: { gap: 4 }, children: kids('g', 3) }, it('b', 50, 20)] });
add({ name: 'imbriqué column dans row', container: box(0, 0, 400, 200), style: { alignItems: 'flex-start' }, items: [it('a', 50, 20), { id: 'g', style: { direction: 'column', gap: 4, padding: 5 }, children: kids('g', 3) }] });
add({ name: 'imbriqué row dans column (stretch)', container: box(0, 0, 300, 300), style: { direction: 'column' }, items: [it('a', 50, 20), { id: 'g', style: { justifyContent: 'space-between' }, children: kids('g', 3) }] });
add({ name: 'imbriqué row wrap dans column', container: box(0, 0, 150, 300), style: { direction: 'column', alignItems: 'flex-start' }, items: [{ id: 'g', style: { wrap: 'wrap', gap: 3 }, children: kids('g', 5) }, it('b', 50, 20)] });
add({ name: 'imbriqué row wrap dans column stretch', container: box(0, 0, 150, 300), style: { direction: 'column' }, items: [{ id: 'g', style: { wrap: 'wrap', gap: 3 }, children: kids('g', 5) }, it('b', 50, 20)] });
add({ name: 'imbriqué grow', container: box(0, 0, 500, 100), style: {}, items: [{ id: 'g', grow: 1, style: { justifyContent: 'center', alignItems: 'center' }, children: kids('g', 2) }, { id: 'h', grow: 2, style: { direction: 'column', justifyContent: 'flex-end' }, children: kids('h', 2) }] });
add({ name: 'imbriqué shrink', container: box(0, 0, 150, 100), style: {}, items: [{ id: 'g', style: {}, children: kids('g', 3) }, { id: 'h', style: {}, children: kids('h', 3) }] });
add({ name: 'imbriqué 3 niveaux', container: box(0, 0, 500, 300), style: { padding: 8, gap: 8 }, items: [
  { id: 'side', style: { direction: 'column', gap: 4 }, children: kids('s', 4) },
  { id: 'main', grow: 1, style: { direction: 'column', gap: 6 }, children: [
    { id: 'tool', style: { gap: 4 }, children: kids('t', 3, 30, 22) },
    { id: 'body', grow: 1, style: { wrap: 'wrap', gap: 5, alignContent: 'flex-start' }, children: kids('b', 6, 60, 30) },
    { id: 'foot', style: { justifyContent: 'flex-end', gap: 4 }, children: [it('ok', 60, 24), it('cancel', 70, 24, { margin: { left: 'auto' } })] }] }] });
add({ name: 'imbriqué marges/padding', container: box(5, 5, 400, 200), style: { alignItems: 'center' }, items: [{ id: 'g', margin: { left: 10, right: 'auto' }, style: { padding: { top: 4, right: 6, bottom: 8, left: 10 }, gap: 2 }, children: kids('g', 2) }, it('b', 30, 30)] });
add({ name: 'imbriqué % dans enfant (largeur définie)', container: box(0, 0, 400, 200), style: { direction: 'column' }, items: [{ id: 'g', style: {}, children: [it('g0', '25%', 20), it('g1', 10, 20, { basis: '50%' }), it('g2', 30, 20, { margin: { left: '10%' } })] }] });
add({ name: 'imbriqué min/max', container: box(0, 0, 400, 200), style: {}, items: [{ id: 'g', maxWidth: 100, style: {}, children: kids('g', 3) }, { id: 'h', minHeight: 150, style: { direction: 'column', justifyContent: 'center' }, children: kids('h', 2) }] });

// v2 aléatoires : générateur mulberry32 (le LCG v1, conservé pour garder les cas v1, a une période courte)
let s2 = Number(process.env.SEED2 || 1129);
const rnd2 = () => { s2 |= 0; s2 = (s2 + 0x6D2B79F5) | 0; let t = Math.imul(s2 ^ (s2 >>> 15), 1 | s2); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const ri2 = (a, b) => a + Math.floor(rnd2() * (b - a + 1));
const pick2 = a => a[Math.floor(rnd2() * a.length)];
const lenv = (a, b, ref) => rnd2() < 0.25 ? `${ri2(1, 50)}%` : ri2(a, b);
function rndItem(id, depth) {
  if (depth < 3 && rnd2() < 0.25) {
    const st = { direction: pick2(DIR), wrap: pick2(WRAP), justifyContent: pick2(JC), alignItems: pick2(AI), alignContent: pick2(AC) };
    if (rnd2() < 0.5) st.gap = ri2(0, 8);
    if (rnd2() < 0.3) st.padding = ri2(0, 8);
    const n = { id, style: st, children: Array.from({ length: ri2(1, 4) }, (_, k) => rndItem(`${id}_${k}`, depth + 1)) };
    if (rnd2() < 0.3) n.grow = pick2([1, 2]);
    if (rnd2() < 0.2) n.shrink = pick2([0, 2]);
    if (rnd2() < 0.2) n.margin = rnd2() < 0.5 ? ri2(0, 6) : { top: pick2([0, 4, 'auto']), right: pick2([0, 3, 'auto']), bottom: pick2([0, 'auto']), left: pick2([2, 'auto']) };
    if (rnd2() < 0.2) n.alignSelf = pick2(AI);
    return n;
  }
  const pct = depth === 0; // % seulement au premier niveau (conteneur de taille définie)
  const x = it(id, pct && rnd2() < 0.15 ? `${ri2(5, 60)}%` : ri2(10, 90), pct && rnd2() < 0.15 ? `${ri2(5, 60)}%` : ri2(10, 60));
  if (rnd2() < 0.35) x.grow = pick2([0, 1, 2, 0.5]);
  if (rnd2() < 0.25) x.shrink = pick2([0, 1, 3]);
  if (rnd2() < 0.2) x.basis = pick2([0, ri2(10, 120), 'auto', ...(pct ? [`${ri2(5, 50)}%`] : [])]);
  if (rnd2() < 0.12) x.minWidth = pick2([ri2(0, 60), 'auto', ...(pct ? [`${ri2(5, 40)}%`] : [])]);
  if (rnd2() < 0.12) x.maxWidth = pct && rnd2() < 0.5 ? `${ri2(10, 60)}%` : ri2(20, 120);
  if (rnd2() < 0.1) x.minHeight = pick2([ri2(0, 50), 'auto']);
  if (rnd2() < 0.1) x.maxHeight = ri2(15, 90);
  if (rnd2() < 0.3) {
    const side = () => pick2([0, ri2(1, 8), 'auto', ...(pct ? [`${ri2(1, 10)}%`] : [])]);
    x.margin = rnd2() < 0.3 ? side() : { top: side(), right: side(), bottom: side(), left: side() };
  }
  if (rnd2() < 0.15) x.order = ri2(-1, 1);
  if (rnd2() < 0.2) x.alignSelf = pick2(['auto', ...AI]);
  return x;
}
for (let n = 0; n < 1200; n++) {
  const style = { direction: pick2(DIR), wrap: pick2(WRAP), justifyContent: pick2(JC), alignItems: pick2(AI), alignContent: pick2(AC) };
  if (rnd2() < 0.5) style.gap = rnd2() < 0.2 ? `${ri2(1, 10)}%` : ri2(0, 10);
  if (rnd2() < 0.3) style.padding = rnd2() < 0.3 ? `${ri2(1, 8)}%` : ri2(0, 12);
  add({ name: `v2 random ${n}`, container: box(ri2(0, 40), ri2(0, 40), ri2(80, 480), ri2(60, 360)), style, items: Array.from({ length: ri2(1, 6) }, (_, k) => rndItem('i' + k, 0)) });
}
cases.push(...v2);
fs.writeFileSync(process.argv[2] || 'cases.json', JSON.stringify(cases, null, 1));
console.log(cases.length, 'cas');
