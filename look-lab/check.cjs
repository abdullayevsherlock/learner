/* Contrast of every pair of words and ground, in every colour set. node check.cjs */
const {PALETTES, catColours} = require('./src/palettes.js');
const lum = (h) => { const v = [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16) / 255).map((x) => x <= .03928 ? x / 12.92 : ((x + .055) / 1.055) ** 2.4); return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]; };
const cr = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + .05) / (y + .05); };
let bad = 0, n = 0;
const need = (who, a, b, min) => { n++; const c = cr(a, b); if (c < min) { bad++; console.log(`LOW ${c.toFixed(2)} (needs ${min})  ${who}  ${a} on ${b}`); } };
const STATE = {day: {good: '#1C6E40', bad: '#AC3227'}, night: {good: '#86DBA0', bad: '#FFA598'}};
for (const p in PALETTES) for (const m of ['day', 'night']) {
  const t = PALETTES[p][m], w = `${p}/${m}`;
  for (const g of t.bgs) { need(w + ' ink', t.ink, g, 4.5); need(w + ' ink2', t.ink2, g, 4.5); }
  for (const c of [t.card, t.card2]) { need(w + ' cink', t.cink, c, 4.5); need(w + ' cink2', t.cink2, c, 4.5); need(w + ' acct', t.acct, c, 4.5); }
  need(w + ' button', t.accink, t.acc, 4.5);
  need(w + ' good', STATE[m].good, t.card, 4.5); need(w + ' bad', STATE[m].bad, t.card, 4.5);
  catColours(p, m === 'night').forEach((c, i) => { need(`${w} cat${i} i`, c.i, c.f, 4.5); need(`${w} cat${i} i2`, c.i2, c.f, 4.5); need(`${w} cat${i} mark`, c.d, t.card, 3); });
}
console.log(`${n} pairs checked, ${bad} too low`);
