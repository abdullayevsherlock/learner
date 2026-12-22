/* The eight colour sets, day and night. Change a colour here, then: node build.mjs
   bg = the ground (bgs = its colours, for the contrast check), ink = words on the ground,
   card = the panels, cink = words on them, acc = the main button, acct = accent-coloured words
   and chart marks on a card, chroma = how strong the category colours are. */
const PALETTES = {
  milk: {name: 'Milk & ink', chroma: .9,
    day:   {bgs: ['#F7F2E6', '#EFE6D3'], ink: '#1B2746', ink2: '#555D75', card: '#FFFDF7', card2: '#F4EDDD', cink: '#1B2746', cink2: '#5D6478', acc: '#2747A8', accink: '#FFFDF7', lip: '#182E73', acct: '#2747A8'},
    night: {bgs: ['#141E35', '#10182B'], ink: '#F4EDDD', ink2: '#A5ABBE', card: '#1F2B47', card2: '#2B3957', cink: '#F4EDDD', cink2: '#B0B7CA', acc: '#9DB7FF', accink: '#10182B', lip: '#5C76C0', acct: '#A9C0FF'}},
  firuza: {name: 'Turquoise', chroma: 1,
    day:   {bgs: ['#0B7582', '#085C68'], ink: '#FFFDF6', ink2: '#DDF1F0', card: '#FFF9EC', card2: '#F3EAD6', cink: '#0B3A42', cink2: '#4A666A', acc: '#F6BC3C', accink: '#3A2600', lip: '#B57F0C', acct: '#0A6A77'},
    night: {bgs: ['#0C3B43', '#062830'], ink: '#F7F0E0', ink2: '#A3C4C6', card: '#134852', card2: '#1D5863', cink: '#F7F0E0', cink2: '#B7D3D4', acc: '#F6BC3C', accink: '#3A2600', lip: '#A8760C', acct: '#FFD071'}},
  sky: {name: 'Soft sky', chroma: .9,
    day:   {bgs: ['#DFECF9', '#C8DDF2'], ink: '#14305C', ink2: '#435C85', card: '#FCFBF7', card2: '#EAF0F7', cink: '#14305C', cink2: '#53688A', acc: '#C8401C', accink: '#FFF8F2', lip: '#8A2A10', acct: '#B83A18'},
    night: {bgs: ['#0F1F38', '#0B172B'], ink: '#E8F0FA', ink2: '#9DB0CC', card: '#1B2F4E', card2: '#273F63', cink: '#E8F0FA', cink2: '#AEBFD7', acc: '#FF8B66', accink: '#351000', lip: '#B4532F', acct: '#FFA487'}},
  dawn: {name: 'Dawn', chroma: 1,
    day:   {bgs: ['#CFE1F3', '#F6E4D3', '#FAD2AE'], ink: '#2B2353', ink2: '#564D74', card: '#FFFAF1', card2: '#F7EADB', cink: '#2B2353', cink2: '#635B7F', acc: '#4B38A6', accink: '#FFF8EE', lip: '#2F2273', acct: '#4B38A6'},
    night: {bgs: ['#15132F', '#2B1B3F', '#45233C'], ink: '#FBEBDD', ink2: '#C6B7CC', card: '#2F2753', card2: '#3D3366', cink: '#FBEBDD', cink2: '#C5BAD5', acc: '#FFB07A', accink: '#3B1606', lip: '#B86C3C', acct: '#FFBE91'}},
  moss: {name: 'Moss', chroma: .95,
    day:   {bgs: ['#E3EADA', '#D3DEC6'], ink: '#1C3324', ink2: '#475D4C', card: '#FBFCF4', card2: '#EBF1E0', cink: '#1C3324', cink2: '#526656', acc: '#1F6B43', accink: '#F9FFF5', lip: '#10452A', acct: '#1F6B43'},
    night: {bgs: ['#11201A', '#0C1813'], ink: '#E7F0E2', ink2: '#9DB3A2', card: '#1C3128', card2: '#294238', cink: '#E7F0E2', cink2: '#ADC1B1', acc: '#9BD98A', accink: '#0E2A14', lip: '#5A9650', acct: '#A9E09A'}},
  sand: {name: 'Sand & tile', chroma: .95,
    day:   {bgs: ['#EDE0C5', '#E1CDA3'], ink: '#38230F', ink2: '#66492B', card: '#FFF8E8', card2: '#F4E8CE', cink: '#38230F', cink2: '#6F573A', acc: '#0F6670', accink: '#F4FFFD', lip: '#07434A', acct: '#0F6670'},
    night: {bgs: ['#241A11', '#1A120B'], ink: '#F5E8D0', ink2: '#C0AA8A', card: '#36291C', card2: '#483828', cink: '#F5E8D0', cink2: '#C9B699', acc: '#4FC4C6', accink: '#04292C', lip: '#23807F', acct: '#6AD3D3'}},
  plum: {name: 'Plum', chroma: .9,
    day:   {bgs: ['#F3E7EC', '#E7D3DE'], ink: '#3A1531', ink2: '#6A465E', card: '#FFFAFA', card2: '#F5E8EE', cink: '#3A1531', cink2: '#715264', acc: '#9C2A63', accink: '#FFF5F9', lip: '#661640', acct: '#9C2A63'},
    night: {bgs: ['#23101F', '#190A17'], ink: '#F8E6EF', ink2: '#C09DB3', card: '#371D31', card2: '#492A41', cink: '#F8E6EF', cink2: '#CDAEC0', acc: '#FF9CC4', accink: '#3F0A26', lip: '#B75A84', acct: '#FFADCF'}},
  mono: {name: 'Black & paper', chroma: 1.25,
    day:   {bgs: ['#EFEFEB', '#EFEFEB'], ink: '#141414', ink2: '#565653', card: '#FCFCFA', card2: '#E8E8E3', cink: '#141414', cink2: '#5A5A57', acc: '#1A1A1A', accink: '#FAFAF8', lip: '#6E6E69', acct: '#1A1A1A'},
    night: {bgs: ['#000000', '#000000'], ink: '#F4F4F1', ink2: '#A3A3A0', card: '#171717', card2: '#282828', cink: '#F4F4F1', cink2: '#B0B0AD', acc: '#F4F4F1', accink: '#111111', lip: '#8E8E8A', acct: '#F4F4F1'}},
};
const HUES = [255, 42, 153, 348, 300, 200];   // English, Books, Backend, Design, Big tech, one spare
const NIGHT_L = [.475, .495, .47, .485, .48, .47];   // at night: bright enough to stay clean, dark enough for white words

/* oklch → hex, pulling the chroma in until it fits sRGB */
function oklch(L, C, H) {
  const lin = (c) => {
    const h = H * Math.PI / 180, a = c * Math.cos(h), b = c * Math.sin(h);
    const l = (L + .3963377774 * a + .2158037573 * b) ** 3, m = (L - .1055613458 * a - .0638541728 * b) ** 3, s = (L - .0894841775 * a - 1.291485548 * b) ** 3;
    return [4.0767416621 * l - 3.3077115913 * m + .2309699292 * s, -1.2684380046 * l + 2.6097574011 * m - .3413193965 * s, -.0041960863 * l - .7034186147 * m + 1.707614701 * s];
  };
  let c = C, v = lin(c);
  while (c > 0 && v.some((x) => x < -.0005 || x > 1.0005)) { c -= .004; v = lin(Math.max(c, 0)); }
  return '#' + v.map((x) => { x = Math.min(1, Math.max(0, x)); x = x <= .0031308 ? 12.92 * x : 1.055 * x ** (1 / 2.4) - .055; return Math.round(x * 255).toString(16).padStart(2, '0'); }).join('').toUpperCase();
}
/* f = the fill, i = words on it, i2 = quieter words, d = a small strong mark */
function catColours(pal, night) {
  const k = PALETTES[pal].chroma;
  return HUES.map((h, n) => night
    ? {f: oklch(NIGHT_L[n], .118 * k, h), i: oklch(.97, .015 * k, h), i2: oklch(.9, .035 * k, h), d: oklch(.77, .12 * k, h)}
    : {f: oklch(.875, .072 * k, h), i: oklch(.275, .06 * k, h), i2: oklch(.42, .065 * k, h), d: oklch(.58, .14 * k, h)});
}
if (typeof module !== 'undefined') module.exports = {PALETTES, HUES, oklch, catColours};
