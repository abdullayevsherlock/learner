// Puts fonts, icons, styles and scripts into one file: node build.mjs → index.html
import fs from 'node:fs';
const r = (f) => fs.readFileSync(new URL('src/' + f, import.meta.url));
const face = (fam, file, w) => `@font-face{font-family:'L ${fam}';font-weight:${w};font-style:normal;src:url(data:font/woff2;base64,${r('fonts/' + file + '.woff2').toString('base64')}) format('woff2')}`;
const fonts = [
  ...[500, 700, 800].map((w) => face('mplusrounded', 'mplusrounded-' + w, w)),
  ...[['nunito', '200 1000'], ['figtree', '300 900'], ['onest', '100 900'], ['manrope', '200 800'], ['lexend', '100 900'], ['bricolage', '200 800'], ['literata', '200 900']].map(([f, w]) => face(f, f, w)),
].join('\n');
const js = [`'use strict';\nconst ICONS = ${r('icons.json')};`, r('palettes.js'), r('content.js'), r('lab.js')].join('\n');
const put = (s, mark, v) => s.replace(mark, () => v);
let h = r('lab.html').toString();
h = put(h, '/*@FONTS@*/', fonts); h = put(h, '/*@CSS@*/', r('lab.css').toString()); h = put(h, '/*@JS@*/', js);
fs.writeFileSync(new URL('index.html', import.meta.url), h);
console.log('index.html', Math.round(h.length / 1024) + ' KB');
