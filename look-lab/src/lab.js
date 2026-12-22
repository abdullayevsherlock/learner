/* Learner look lab: the owner switches options on the left, the app on the right changes. */
const FONTS = {
  mplusrounded: {name: 'M PLUS Rounded', trk: '-.012em', trk0: '0'},
  nunito: {name: 'Nunito', trk: '-.018em', trk0: '0'},
  figtree: {name: 'Figtree', trk: '-.028em', trk0: '-.004em'},
  onest: {name: 'Onest', trk: '-.028em', trk0: '-.006em'},
  manrope: {name: 'Manrope', trk: '-.035em', trk0: '-.01em'},
  lexend: {name: 'Lexend', trk: '-.035em', trk0: '-.012em'},
  bricolage: {name: 'Bricolage', trk: '-.022em', trk0: '0'},
  literata: {name: 'Literata', trk: '-.02em', trk0: '0'},
};
const CORNERS = {
  round: {r: 34, rk: 999, rk2: 28, rb: 999, rb2: 999}, soft: {r: 24, rk: 20, rk2: 18, rb: 15, rb2: 14},
  medium: {r: 14, rk: 12, rk2: 11, rb: 10, rb2: 9}, sharp: {r: 4, rk: 4, rk2: 4, rb: 4, rb2: 4},
};
/* every option: its values with their labels. [value, label, small line] */
const OPT = {
  screen: {t: 'Screen', n: 3, v: [['today', 'Today'], ['card', 'A card'], ['library', 'Library'], ['inbox', 'Inbox'], ['progress', 'Progress'], ['all', 'All five', 'side by side']]},
  kind: {t: 'Kind of card', on: 'card', n: 4, v: [['word', 'Word'], ['picture', 'Picture'], ['say', 'Say it'], ['thought', 'Thought']]},
  night: {t: 'Day or night', n: 2, v: [['no', 'Day'], ['yes', 'Night']]},
  colours: {t: 'Colours', n: 4, v: Object.keys(PALETTES).map((k) => [k, PALETTES[k].name])},
  font: {t: 'Letters', n: 2, v: Object.keys(FONTS).map((k) => [k, FONTS[k].name])},
  words: {t: 'Letters on a card', to: 'card', n: 3, v: [['same', 'Same'], ['book', 'Book', 'words, quotes'], ['bookq', 'Book', 'questions too']]},
  corners: {t: 'Corners', n: 4, v: [['round', 'Round'], ['soft', 'Soft'], ['medium', 'Medium'], ['sharp', 'Sharp']]},
  depth: {t: 'Depth', n: 4, v: [['flat', 'Flat'], ['soft', 'Shadow'], ['raised', 'Raised'], ['lines', 'Lines']]},
  cat: {t: 'Category colours', n: 4, v: [['off', 'None'], ['hint', 'A little'], ['band', 'Band'], ['full', 'Whole card']]},
  icon: {t: 'Category pictures', n: 3, v: [['emoji', 'Emoji'], ['line', 'Icons'], ['letter', 'Letters']]},
  today: {t: 'Today', to: 'today', n: 2, v: [['button', 'One button', 'and a thought'], ['pile', 'The pile', 'tap the top card'], ['plan', 'The plan', 'what is inside'], ['planweek', 'The plan and the week', 'seven days on top']]},
  open: {t: 'How a card opens', to: 'card', n: 3, v: [['flip', 'Flip', 'turns over'], ['unfold', 'Unfold', 'both visible'], ['lift', 'Lift', 'front flies off']]},
  grade: {t: 'How you answer', to: 'card', n: 3, v: [['two', 'Two keys', 'forgot, got it'], ['four', 'Four keys', 'like Anki'], ['swipe', 'Swipe', 'left or right']]},
  library: {t: 'Library', to: 'library', n: 3, v: [['tiles', 'Tiles'], ['tree', 'Tree', 'opens in place'], ['shelves', 'Shelves', 'all at once']]},
  menu: {t: 'Menu at the bottom', n: 3, v: [['bar', 'Bar'], ['pill', 'Floating'], ['words', 'Only words']]},
  motion: {t: 'Movement', to: 'card', n: 2, v: [['lively', 'Lively'], ['calm', 'Calm']]},
};
const LOOK = ['colours', 'night', 'font', 'words', 'corners', 'depth', 'cat', 'icon', 'today', 'open', 'grade', 'library', 'menu', 'motion'];
const look = (s) => Object.fromEntries(LOOK.filter((k) => k !== 'night').map((k, i) => [k, s.split(' ')[i]]));
/* colours font words corners depth cat icon today open grade library menu motion */
const READY = [
  {name: 'Your pick', why: 'What you sent on 22 December.', s: look('firuza mplusrounded book soft raised full emoji plan flip swipe tree bar lively')},
  {name: 'Round two', why: 'Your pick with the band, book questions and your week.', s: look('firuza mplusrounded bookq soft raised band emoji planweek flip swipe tree bar lively')},
  {name: 'Milk & ink', why: 'Warm paper, round letters, keys you want to press.', s: look('milk mplusrounded same soft raised hint emoji button flip two tiles bar lively')},
  {name: 'Turquoise', why: 'GeoShafaq’s sister. The pile, and swiping.', s: look('firuza mplusrounded same soft raised full emoji pile flip swipe shelves bar lively')},
  {name: 'Dawn', why: 'Soft sky, floating menu, big round shapes.', s: look('dawn figtree same round soft full line pile lift swipe tiles pill lively')},
  {name: 'Reading room', why: 'Book letters and thin lines. The calm one.', s: look('sand literata same medium lines off letter plan unfold two tree words calm')},
  {name: 'Garden', why: 'Flat, green, colour on every card.', s: look('moss bricolage same round flat full line button unfold two tiles pill lively')},
  {name: 'Black & paper', why: 'No colour but your categories. Black at night.', s: look('mono onest book soft flat full line plan lift four shelves bar calm')},
];
const DEF = {screen: 'today', kind: 'word', night: 'yes', ...READY[0].s};
const S = {...DEF};
const A = {};                                    // what happens inside the app
function resetApp() {
  Object.assign(A, {i: 0, open: false, res: [], text: {}, rec: null, pts: {}, cat: null, sub: null, tree: {backend: true}, inbox: NEWCARDS.slice(), kept: 0, raw: RAW.slice(), sheet: null,
    parents: Object.fromEntries(Object.keys(SUBS).map((k) => [k, CATS.filter((c) => c.kids.includes(k)).map((c) => c.id)]))});
}
resetApp();

const $ = (q, r = document) => r.querySelector(q), $$ = (q, r = document) => [...r.querySelectorAll(q)];
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]));
const I = (n, st = '') => `<svg class="i" viewBox="0 0 24 24" aria-hidden="true"${st && ` style="${st}"`}>${ICONS[n]}</svg>`;
const store = {
  get(k, d) { try { return JSON.parse(localStorage.getItem('learner-lab-' + k)) ?? d; } catch (e) { return d; } },
  set(k, v) { try { localStorage.setItem('learner-lab-' + k, JSON.stringify(v)); } catch (e) { /* private window */ } },
};
const isPhone = () => innerWidth <= 760;

/* ---------- small pieces ---------- */
const catOf = (id) => CATS.findIndex((c) => c.id === id);
const icon = (ci, z) => `<span class="ic c${ci}"${z ? ` style="--z:${z}px"` : ''}><span class="e">${CATS[ci].emoji}</span>${I(CATS[ci].icon)}<span class="a">${CATS[ci].name.slice(0, 2)}</span></span>`;
const chip = (c, extra = '') => `<div class="chip">${icon(c.c)}<span>${CATS[c.c].name}, ${c.sub}</span>${extra}</div>`;
const kidsOf = (id) => Object.keys(SUBS).filter((k) => A.parents[k].includes(id));
const sum = (ids, f) => ids.reduce((a, k) => a + (SUBS[k][f] || 0), 0);
const plural = (n, w) => `${n} ${w}${n === 1 ? '' : 's'}`;
const ib = (a, ic, label, cls = '') => `<button class="ib ${cls}" data-a="${a}" aria-label="${label}">${I(ic)}</button>`;
const DUE = sum(Object.keys(SUBS), 'due'), MIN = PLAN.reduce((a, p) => a + p.min, 0);

/* ---------- Today ---------- */
function week() {
  const d = [['W', 1], ['T', 1], ['F', 0], ['S', 1], ['S', 1], ['M', 1], ['T', 2]];
  return `<div class="days" role="img" aria-label="Five of the last six days done">${d.map(([l, v]) => `<div class="${['', 'y', 'now'][v]}"><i>${I('check')}</i>${l}</div>`).join('')}</div>`;
}
const VIEWS = {
  today() {
    const start = `<button class="key" data-a="start">Start</button>`;
    if (S.today === 'pile') return `
      <div><div class="t1">${plural(DUE, 'card')} today</div><p class="q" style="margin-top:6px">About ${MIN} minutes. Tap the pile to start.</p></div>
      <button class="pile" data-a="start" aria-label="Start with the word articulate">
        <span class="sf under c2"></span><span class="sf under c4"></span><span class="sf under c3"></span>
        <span class="sf tint top c0">${chip(SESSION[0])}<span class="mid" style="align-items:center;text-align:center"><span class="hero w">articulate</span><span class="q">${SESSION[0].say}</span></span></span>
      </button><div class="grow"></div>${week()}`;
    if (S.today === 'plan' || S.today === 'planweek') return `
      <div><div class="t1">Today’s plan</div><p class="q" style="margin-top:6px">${plural(DUE, 'card')}, about ${MIN} minutes</p></div>
      ${S.today === 'planweek' ? week() : ''}
      <div class="plan">${PLAN.map((p) => `<div class="sf tint row c${p.c}">${icon(p.c)}<div class="x"><div class="t3">${p.name}</div><div class="q s">${p.sub}</div></div><span class="big num">${p.n}</span></div>`).join('')}
      <div class="sf tint row c1">${icon(1)}<div class="x"><div class="t3">One thought</div><div class="q s">To read again, no answer needed</div></div></div></div>
      <div class="grow"></div>${start}`;
    return `
      <div><div class="t1">${plural(DUE, 'card')} today</div><p class="q" style="margin-top:6px">About ${MIN} minutes</p></div>
      ${week()}
      <div class="sf tint quote c1"><div class="chip">${icon(1)}<span>A thought for today</span></div><div class="mid"><p class="w">${QUOTE.text}</p><p class="q">${QUOTE.by}</p></div></div>
      ${start}`;
  },

  /* ---------- A card ---------- */
  card() {
    const c = SESSION[A.i];
    const head = `<div class="rv-h">${ib('leave', 'x', 'Stop and go back')}<div class="segs">${SESSION.map((_, i) => `<i class="${i < A.i ? 'f' : i === A.i ? 'n' : ''}"></i>`).join('')}</div><span class="num s" style="font-weight:700">${Math.min(A.i + 1, SESSION.length)} of ${SESSION.length}</span></div>`;
    if (!c) {
      const ok = A.res.filter((r) => r === 'good').length, no = A.res.filter((r) => r === 'bad').length;
      return `${head}<div class="grow" style="display:flex;flex-direction:column"><div class="endd" style="display:flex;flex-direction:column;gap:18px"><div class="t1">Done for today</div>
        <p class="q" style="font-size:18px">${no ? `${no === 1 ? '1 card comes' : `${no} cards come`} back soon. The rest can wait a few days.` : 'Nothing slipped. These cards can wait a few days.'}</p>
        <div class="res"><span class="sf"><b class="good">${I('check')}</b>${ok} remembered</span>${no ? `<span class="sf"><b class="bad">${I('undo-2')}</b>${no} forgotten</span>` : ''}</div></div></div>
        <button class="key" data-a="go" data-v="today">Back to Today</button><button class="key quiet mini" data-a="again">Do these five again</button>`;
    }
    const demo = `<div class="demo" aria-hidden="true"><div class="ln"></div><div class="ln gone"></div><div class="ln"></div><div class="sn"><span>Message deleted</span><b>Undo</b></div></div>`;
    const write = (ph) => `<div class="box write"><textarea data-t="${A.i}" placeholder="${ph}" aria-label="${ph}">${esc(A.text[A.i] || '')}</textarea>
      <button class="mic" data-a="mic">${I('mic')}<span class="waves"><i></i><i></i><i></i><i></i></span><span class="ml">${A.rec === A.i ? 'Recorded, tap to redo' : 'Say it instead'}</span></button></div>`;
    let front, back = '';
    if (c.kind === 'word') {
      front = `<div class="mid"><div class="hero w">${c.word}</div><div class="say"><button class="ib" data-a="hear" aria-label="Hear the word">${I('volume-2')}</button><span class="q" style="font-size:17px">${c.say}</span></div></div><p class="q hint">Say what it means, then check yourself.</p>`;
      back = `${chip(c)}<div class="mid"><div class="t2 w rep" style="font-size:26px">${c.word} <span class="q s" style="font-family:var(--font);letter-spacing:0;font-weight:500">${c.part}</span></div><p class="mean">${c.mean}</p><p class="box">${c.ex}</p><p class="t3">${c.uz}</p></div><p class="q s">${c.from}</p>`;
    } else if (c.kind === 'picture') {
      front = `<div class="mid">${demo}<div class="ask">${c.ask}</div></div><p class="q hint">Watch the bottom of the little screen.</p>`;
      back = `${chip(c)}<div class="mid"><div class="hero w" style="font-size:40px">${c.word}</div><p class="mean">${c.mean}</p><div class="box"><p class="q s">In a prompt</p><p style="margin-top:2px">${c.use}</p></div></div><p class="q s">${c.from}</p>`;
    } else if (c.kind === 'say') {
      front = `<div class="ask" style="margin-top:6px">${c.ask}</div>${write('Write it in your own words')}`;
      const mine = A.text[A.i] ? esc(A.text[A.i]) : A.rec === A.i ? 'Your recording' : 'You said it in your head';
      back = `${chip(c)}<div class="mid" style="justify-content:flex-start"><div><p class="q s">You</p><p class="mine" style="max-height:92px;overflow:hidden">${mine}</p></div><div class="box"><p class="q s">A good answer</p><p style="margin-top:2px">${c.mean}</p></div><div><p class="t3">Did you say these?</p><div class="pts">${c.points.map((p, i) => `<button data-a="pt" data-v="${i}" class="${A.pts[i] ? 'on' : ''}" aria-pressed="${!!A.pts[i]}"><i>${I('check')}</i>${p}</button>`).join('')}</div></div></div>`;
    } else {
      front = `<div class="mid" style="flex:0 1 auto;margin-top:8px"><p class="w" style="font-size:25px;line-height:1.34">${c.word}</p><p class="q s">${c.by}</p></div>${write(c.ask)}`;
    }
    const one = c.kind === 'thought';
    return `${head}<div class="hold ${one ? 'one' : ''} ${A.open ? 'open' : ''}">
      ${one ? '' : `<article class="sf tint face back c${c.c}"${A.open ? '' : ' inert'}>${back}</article>`}
      <article class="sf tint face front c${c.c}"${A.open ? ' inert' : ''}>${chip(c)}${front}</article>
      <span class="stamp l">Forgot</span><span class="stamp r">Got it</span></div>
      <div class="foot">${foot(c)}</div>`;
  },

  /* ---------- Library ---------- */
  library() {
    if (A.cat) return categoryPage();
    const cs = CATS.map((c, i) => ({...c, i, ks: kidsOf(c.id)}));
    const all = sum(Object.keys(SUBS), 'n');
    const top = `<div class="hd"><div><div class="t1">Library</div><p class="q" style="margin-top:4px">${all} cards</p></div>${ib('soon', 'search', 'Search')}</div>`;
    const newCat = `<button class="newc" data-a="soon">${I('plus')}New category</button>`;
    const due = (n) => n ? `<span class="due num">${n} today</span>` : '';
    if (S.library === 'tree') return top + `<div class="tree">${cs.map((c) => `<div class="sf tint c${c.i} ${A.tree[c.id] ? 'o' : ''}"><button class="hd2" data-a="tree" data-v="${c.id}" aria-expanded="${!!A.tree[c.id]}">${icon(c.i)}<span class="x" style="flex:1"><span class="t3" style="display:block">${c.name}</span><span class="q s">${sum(c.ks, 'n')} cards</span></span>${due(sum(c.ks, 'due'))}${I('chevron-down').replace('class="i"', 'class="i chev"')}</button>
      <div class="kids"><div${A.tree[c.id] ? '' : ' inert'}>${c.ks.map((k) => `<button class="kid" data-a="sub" data-v="${k}" data-c="${c.id}"><span style="flex:1">${SUBS[k].name}</span><span class="q s num">${SUBS[k].n}</span></button>`).join('')}</div></div></div>`).join('')}${newCat}</div>`;
    if (S.library === 'shelves') return top + cs.map((c) => `<div class="shelf"><button class="ti" data-a="cat" data-v="${c.id}">${icon(c.i)}<span class="t2" style="flex:1">${c.name}</span><span class="q s num">${sum(c.ks, 'n')}</span>${I('chevron-right')}</button>
      <div class="rail">${c.ks.map((k) => `<button class="sf tint book c${c.i}" data-a="sub" data-v="${k}" data-c="${c.id}"><span class="t3">${SUBS[k].name}</span><span class="q s num">${plural(SUBS[k].n, 'card')}</span></button>`).join('')}</div></div>`).join('') + newCat;
    return top + `<div class="tiles">${cs.map((c) => `<button class="sf tint tile c${c.i}" data-a="cat" data-v="${c.id}"><span class="tp">${icon(c.i)}${due(sum(c.ks, 'due'))}</span><span><span class="t2" style="display:block">${c.name}</span><span class="q s num">${sum(c.ks, 'n')} cards</span></span></button>`).join('')}${newCat}</div>`;
  },

  /* ---------- Inbox ---------- */
  inbox() {
    const [c] = A.inbox, n = A.inbox.length;
    const deck = c ? `<div class="bin">${A.inbox.slice(1, 3).map((x, i) => `<div class="sf tint c${x.c} b${i + 1}"></div>`).reverse().join('')}
      <div class="sf tint c${c.c} live">${chip(c)}<div class="t2 askq" style="font-size:22px">${c.q}</div><p class="box" style="flex:1">${c.a}</p><p class="q s">${c.from}</p><span class="stamp l">Drop</span><span class="stamp r">Keep</span></div></div>
      <div class="two" style="margin-top:8px"><button class="gk sf bad" data-a="drop">Drop</button><button class="gk sf good" data-a="keep">Keep</button></div>`
      : `<div class="sf pad"><div class="t2">All sorted</div><p class="q">${A.kept ? `${plural(A.kept, 'card')} went to your library.` : 'Nothing was kept.'} New ones land here when you tell Claude “make this a flashcard”.</p><button class="key quiet mini" data-a="refill">Bring the four back</button></div>`;
    return `<div><div class="t1">${n ? `${plural(n, 'new card')}` : 'Inbox'}</div>${n ? '<p class="q" style="margin-top:4px">Claude made these. Keep the good ones.</p>' : ''}</div>${deck}
      <div style="display:flex;flex-direction:column;gap:10px;margin-top:4px"><div><div class="t2">Rough notes</div><p class="q s">Claude turns these into cards later</p></div>
      <div class="sf lst">${A.raw.map((r) => `<div>${I(r.icon)}<span class="x">${esc(r.t)}</span></div>`).join('')}</div></div>`;
  },

  /* ---------- Progress ---------- */
  progress() {
    const graded = Object.values(SUBS).filter((s) => s.know != null), tot = graded.reduce((a, s) => a + s.n, 0), kn = Math.round(graded.reduce((a, s) => a + s.n * s.know, 0));
    const bars = CATS.map((c, i) => { const g = kidsOf(c.id).map((k) => SUBS[k]).filter((s) => s.know != null), t = g.reduce((a, s) => a + s.n, 0); return {i, name: c.name, p: Math.round(100 * g.reduce((a, s) => a + s.n * s.know, 0) / t)}; });
    return `<div><div class="t1">You remember ${kn} of ${tot} cards</div></div>
      <div class="sf pad"><div class="t2">By category</div><div style="display:flex;flex-direction:column;gap:10px">${bars.map((b) => `<div class="str" style="grid-template-columns:34px 82px 1fr 40px">${icon(b.i, 34)}<span class="t3" style="font-size:15px">${b.name}</span><div class="meter" role="img" aria-label="${b.p} percent remembered"><i style="width:${b.p}%"></i></div><span class="num s" style="text-align:right;font-weight:700">${b.p}%</span></div>`).join('')}</div></div>
      <div class="sf pad"><div><div class="t2">Last 15 weeks</div><p class="q s heatcap" style="min-height:20px">Touch a day to see it</p></div>${heat()}</div>
      <div class="sf pad" style="gap:4px"><div class="t2">These keep slipping</div><p class="q s">Claude looked at what you forget</p><div class="lst" style="margin:4px -16px -10px">${SLIPS.map((s) => `<div style="align-items:flex-start">${icon(s.c, 38)}<span class="x"><span class="t3" style="display:block">${s.t}</span><span class="q s">Forgotten ${s.times} times. ${s.tip}</span></span></div>`).join('')}</div></div>`;
  },
};
function heat() {
  let r = 7, out = ''; const rnd = () => (r = (r * 16807) % 2147483647) / 2147483647;
  const end = new Date(2026, 11, 22), days = 14 * 7 + 2;                                  // 22 Dec 2026 is a Tuesday
  for (let i = 0; i < 105; i++) {
    if (i >= days) { out += '<i class="no"></i>'; continue; }
    const d = new Date(end); d.setDate(d.getDate() - (days - 1 - i));
    const n = rnd() < .2 - i / 900 ? 0 : Math.round(8 + rnd() * 24), h = n === 0 ? 0 : n < 15 ? 1 : n < 24 ? 2 : 3;
    out += `<i class="h${h}" data-h="${d.toLocaleDateString('en-GB', {weekday: 'long', day: 'numeric', month: 'long'})}: ${n ? plural(n, 'card') : 'a day off'}"></i>`;
  }
  return `<div class="heat" role="img" aria-label="Cards reviewed each day, last 15 weeks">${out}</div>`;
}
function foot(c) {
  if (c.kind === 'thought') return `<button class="key" data-a="grade" data-v="seen">Next</button>`;
  if (!A.open) return `<button class="key" data-a="show">${c.kind === 'say' ? 'Compare' : 'Show answer'}</button>`;
  if (S.grade === 'four') return [['bad', 'Forgot', '10 min', 'bad'], ['good', 'Hard', '2 days', ''], ['good', 'Good', '6 days', 'good'], ['good', 'Easy', '15 days', '']].map(([v, l, t, k]) => `<button class="gk sf ${k}" data-a="grade" data-v="${v}">${l}<small>${t}</small></button>`).join('');
  if (S.grade === 'swipe') return `<div class="swh"><button data-a="grade" data-v="bad">${I('arrow-left')}Forgot</button><span class="q s">Swipe the card</span><button data-a="grade" data-v="good">Got it${I('arrow-left', 'transform:scaleX(-1)')}</button></div>`;
  return `<button class="gk sf bad" data-a="grade" data-v="bad">Forgot<small>again in 10 min</small></button><button class="gk sf good" data-a="grade" data-v="good">Got it<small>again in 6 days</small></button>`;
}
function categoryPage() {
  const ci = catOf(A.cat), c = CATS[ci], ks = kidsOf(c.id);
  if (A.sub) {
    const s = SUBS[A.sub], other = A.parents[A.sub].filter((p) => p !== c.id).map((p) => CATS[catOf(p)].name);
    return `<div class="rv-h">${ib('back', 'arrow-left', 'Back')}<span class="q" style="flex:1;font-weight:600">${c.name}</span>${ib('more', 'ellipsis', 'More', 'bare')}</div>
      <div><div class="t1">${s.name}</div><p class="q" style="margin-top:4px">${plural(s.n, 'card')}${s.due ? `, ${s.due} today` : ''}${other.length ? `. Also in ${other.join(' and ')}` : ''}</p></div>
      <div class="sf lst">${s.cards.map((x) => `<button data-a="soon"><span class="x">${x}</span>${I('chevron-right')}</button>`).join('')}</div>
      <p class="q s">and ${s.n - s.cards.length} more</p><div class="grow"></div>${s.know == null ? '' : '<button class="key" data-a="start">Practise these</button>'}`;
  }
  return `<div class="rv-h">${ib('back', 'arrow-left', 'Back')}<span class="q" style="flex:1;font-weight:600">Library</span>${ib('soon', 'ellipsis', 'More', 'bare')}</div>
    <div style="display:flex;align-items:center;gap:14px">${icon(ci, 58)}<div><div class="t1">${c.name}</div><p class="q">${sum(ks, 'n')} cards</p></div></div>
    <div class="plan">${ks.map((k) => `<button class="sf tint row c${ci}" style="background:var(--sf);padding:16px 16px 16px 20px!important;min-height:72px" data-a="sub" data-v="${k}" data-c="${c.id}"><span class="x"><span class="t3" style="display:block">${SUBS[k].name}</span><span class="q s num">${plural(SUBS[k].n, 'card')}</span></span>${SUBS[k].due ? `<span class="due num">${SUBS[k].due} today</span>` : ''}${I('chevron-right')}</button>`).join('')}</div>
    <div class="grow"></div><button class="key" data-a="start">Practise ${c.name}</button>`;
}
function sheet() {
  if (A.sheet === 'add') return `<div class="scrim" data-a="shut"></div><div class="sf sheet" role="dialog" aria-label="Save a thought"><div class="t2">What did you learn?</div><div class="box" style="height:128px;display:flex"><textarea class="addt" placeholder="A word, a thought or a link. Rough is fine." aria-label="Your note" style="font-size:17px"></textarea></div><button class="key" data-a="save">Save to inbox</button></div>`;
  if (!A.sheet || !A.sub) return '';
  const nm = SUBS[A.sub].name;
  if (A.sheet === 'more') return `<div class="scrim" data-a="shut"></div><div class="sf sheet" role="dialog" aria-label="${nm}"><div class="t2">${nm}</div><div class="lst"><button data-a="soon">${I('pencil')}<span class="x">Rename</span></button><button data-a="soon">${I('folder-input')}<span class="x">Move to another category</span></button><button data-a="places">${I('folder-plus')}<span class="x">Show in a second category<span class="q s" style="display:block;font-weight:500">Rarely needed. The cards stay the same ones.</span></span>${I('chevron-right')}</button></div></div>`;
  return `<div class="scrim" data-a="shut"></div><div class="sf sheet" role="dialog" aria-label="Where ${nm} shows"><div><div class="t2">${nm} shows in</div><p class="q s">You still review each card once.</p></div><div class="lst">${CATS.map((c, i) => { const on = A.parents[A.sub].includes(c.id); return `<button data-a="parent" data-v="${c.id}" class="${on ? 'on' : ''}" aria-pressed="${on}">${icon(i, 34)}<span class="x">${c.name}</span><span class="sq">${I('check')}</span></button>`; }).join('')}</div><button class="key mini" data-a="shut">Done</button></div>`;
}

/* ---------- drawing ---------- */
const MENU = [['today', 'Today', 'sun'], ['library', 'Library', 'library'], ['add', 'Add', 'plus'], ['inbox', 'Inbox', 'inbox'], ['progress', 'Progress', 'chart-no-axes-column']];
function nav(scr) {
  const b = ([k, l, ic]) => k === 'add' ? `<button class="plus" data-a="add" aria-label="Add"><i>${I(ic)}</i><span>${l}</span></button>`
    : `<button class="${k === scr ? 'on' : ''}" data-a="go" data-v="${k}" aria-label="${l}"${k === scr ? ' aria-current="page"' : ''}>${S.menu === 'words' ? '' : I(ic)}<span>${l}</span>${k === 'inbox' && A.inbox.length ? `<em class="dot num" style="font-style:normal">${A.inbox.length}</em>` : ''}</button>`;
  const [t, l, a, i, p] = MENU.map(b);
  return S.menu === 'pill' ? `<nav class="nav"><div class="grp sf">${t + l + i + p}</div>${a}</nav>` : `<nav class="nav">${t + l + a + i + p}</nav>`;
}
const STATUS = `<div class="status" aria-hidden="true"><span class="num">12:30</span><svg viewBox="0 0 46 14"><path d="M0 11h3v3H0zM5 8h3v6H5zM10 4.500h3V14h-3zM15 1h3v13h-3z"/><rect x="24.700" y="1.700" width="18" height="10.600" rx="3" fill="none" stroke="currentColor" stroke-width="1.400"/><rect x="26.800" y="3.800" width="11" height="6.400" rx="1.300"/><path d="M44 5h2v4h-2z"/></svg></div>`;
function draw(app, keep) {
  const scr = app.dataset.s, v = $('.view', app), y = keep && v ? v.scrollTop : 0;
  app.className = 'app' + (scr === 'card' ? '' : ' has-nav');
  app.innerHTML = `${STATUS}<div class="view ${scr === 'card' ? 'rv' : ''}">${VIEWS[scr]()}</div>${scr === 'card' ? '' : nav(scr)}${scr === 'card' ? '' : (A.sheetIn === scr ? sheet() : '')}<div class="gest"></div>`;
  $('.view', app).scrollTop = y;
  if (scr === 'card' && SESSION[A.i]) swipe($('.hold', app), () => A.open && S.grade === 'swipe' && SESSION[A.i].kind !== 'thought', (d) => grade(app, d < 0 ? 'bad' : 'good'));
  if (scr === 'inbox' && A.inbox.length) swipe($('.live', app), () => true, (d) => sort(app, d > 0));
}
const drawAll = (keep) => $$('.app').forEach((a) => draw(a, keep));

function frames() {
  const list = S.screen === 'all' && !isPhone() ? ['today', 'card', 'library', 'inbox', 'progress'] : [S.screen === 'all' ? 'today' : S.screen];
  const st = $('#stage');
  st.innerHTML = list.map((s) => `<div class="slot">${list.length > 1 ? `<div class="cap">${OPT.screen.v.find((x) => x[0] === s)[1]}</div>` : ''}<div class="frame"><div class="app" data-s="${s}"></div></div></div>`).join('');
  drawAll(); fit();
}
function fit() {
  const st = $('#stage'), n = $$('.slot').length, W = st.clientWidth, H = st.clientHeight;
  if (isPhone()) return;
  let k = Math.min(1, (H - 36) / 912, (W - 40) / 432), gap = 0;
  if (n > 1) { gap = 22; k = Math.max(...[5, 3].map((c) => { const r = Math.ceil(n / c); return Math.min(1, (W - 32 - gap * (c - 1)) / (432 * c), (H - 40 - (gap + 26) * r) / (912 * r)); })); }
  st.style.setProperty('--gap', `${gap + (n > 1 ? 24 : 0)}px ${gap}px`);
  $$('.slot').forEach((s) => { s.style.width = 432 * k + 'px'; s.style.height = 912 * k + 'px'; $('.frame', s).style.transform = `scale(${k})`; });
}

/* ---------- the look: only tokens change, nothing is redrawn ---------- */
function paint() {
  const el = $('#stage'), st = el.style, night = S.night === 'yes', p = PALETTES[S.colours][night ? 'night' : 'day'], f = FONTS[S.font], c = CORNERS[S.corners];
  const set = (o) => { for (const k in o) st.setProperty('--' + k, o[k]); };
  set({bg: `linear-gradient(180deg,${p.bgs.join(',')})`, bge: p.bgs[p.bgs.length - 1]});
  for (const k of ['ink', 'ink2', 'card', 'card2', 'cink', 'cink2', 'acc', 'accink', 'lip', 'acct']) set({[k]: p[k]});
  catColours(S.colours, night).forEach((x, i) => set({[`c${i}f`]: x.f, [`c${i}i`]: x.i, [`c${i}q`]: x.i2, [`c${i}d`]: x.d}));
  set(night ? {good: '#86DBA0', bad: '#FFA598', sh: 'rgba(0,0,0,.6)', sh2: 'rgba(0,0,0,.3)', lipto: '#000'} : {good: '#1C6E40', bad: '#AC3227', sh: `color-mix(in srgb,${p.cink} 42%,transparent)`, sh2: `color-mix(in srgb,${p.cink} 12%,transparent)`, lipto: p.cink});
  set({font: `'L ${S.font}'`, trk: f.trk, trk0: f.trk0});
  const book = S.words !== 'same', bookq = S.words === 'bookq';
  set({qfont: bookq ? "'L literata'" : 'var(--font)', qwt: bookq ? 650 : 800, qtrk: bookq ? '-.015em' : f.trk});
  set({wfont: book ? "'L literata'" : `'L ${S.font}'`, wwt: book ? 600 : S.font === 'literata' ? 650 : 800, wtrk: book ? '-.015em' : f.trk});
  for (const k in c) set({[k]: c[k] + 'px'});
  for (const k of ['night', 'depth', 'cat', 'icon', 'open', 'menu', 'motion']) el.dataset[k] = S[k];
}

/* ---------- inside the app ---------- */
function flyTo(scr, app) {
  if (S.screen === 'all' && scr !== 'card') { S.screen = scr; } else if (S.screen === 'all') { draw($('.app[data-s=card]')); return; } else S.screen = scr;
  A.sheet = null; frames(); controls(); save();
}
function show(app) {
  if (A.open) return;
  A.open = true;
  const c = SESSION[A.i], h = $('.hold', app);
  if (c.kind === 'say') $('.mine', app).textContent = A.text[A.i] || (A.rec === A.i ? 'Your recording' : 'You said it in your head');
  h.classList.add('open'); $('.back', h).inert = false; $('.front', h).inert = true;
  $('.foot', app).innerHTML = foot(c);
}
let busy = false;
function leave(el, cls, then) { busy = true; el.classList.add(cls); setTimeout(() => { busy = false; then(); }, matchMedia('(prefers-reduced-motion:reduce)').matches ? 0 : 300); }
function grade(app, v) {
  if (busy) return;
  const c = SESSION[A.i]; A.res[A.i] = v;
  const seg = $$('.segs i', app)[A.i]; if (seg) seg.classList.add('f');
  leave($('.hold', app), S.grade === 'swipe' && c.kind !== 'thought' ? (v === 'bad' ? 'leave-l' : 'leave-r') : 'leave-u', () => { A.i++; A.open = false; A.pts = {}; syncKind(); draw(app); });
}
function sort(app, keep) {
  if (busy) return;
  leave($('.live', app), keep ? 'leave-r' : 'leave-l', () => { const c = A.inbox.shift(); if (keep) { A.kept++; Object.values(SUBS).find((s) => s.name === c.sub).n++; } drawAll(true); });
}
function syncKind() { const c = SESSION[A.i]; if (c && c.kind !== S.kind) { S.kind = c.kind; controls(); save(); } }
function toCard(kind) { A.i = Math.max(0, SESSION.findIndex((c) => c.kind === kind)); A.open = false; A.res = []; A.pts = {}; }
function toast(app, t) { $$('.toast', app).forEach((x) => x.remove()); const d = document.createElement('div'); d.className = 'toast'; d.setAttribute('role', 'status'); d.textContent = t; app.append(d); setTimeout(() => d.remove(), 3000); }
/* drag a card left or right; the word on it says what letting go will do */
function swipe(el, ok, done) {
  let x0 = null, y0 = 0, dx = 0, on = false;
  const L = $('.stamp.l', el), R = $('.stamp.r', el);
  const k = () => el.getBoundingClientRect().width / el.offsetWidth || 1;
  const reset = () => { x0 = null; on = false; };
  el.addEventListener('pointerdown', (e) => { if (busy || !ok() || e.target.closest('button,textarea')) return; x0 = e.clientX; y0 = e.clientY; dx = 0; });
  el.addEventListener('pointermove', (e) => {
    if (x0 == null) return;
    dx = (e.clientX - x0) / k();
    if (!on) { if (Math.abs(dx) < 8 || Math.abs(dx) < Math.abs(e.clientY - y0)) return; on = true; el.setPointerCapture(e.pointerId); el.style.transition = 'none'; }
    el.style.transform = `translateX(${dx}px) rotate(${dx / 26}deg)`;
    const t = Math.min(1, Math.abs(dx) / 100); L.style.opacity = dx < 0 ? t : 0; R.style.opacity = dx > 0 ? t : 0;
  });
  const up = () => {
    if (!on) return reset();
    reset(); el.style.transition = '';
    if (Math.abs(dx) > 100) return done(dx);
    el.style.transition = 'transform .35s cubic-bezier(.34,1.5,.64,1)'; el.style.transform = ''; L.style.opacity = R.style.opacity = 0;
  };
  el.addEventListener('pointerup', up); el.addEventListener('pointercancel', () => { dx = 0; up(); });
}
const ACT = {
  go: (app, v) => { A.cat = A.sub = null; flyTo(v); },
  start: () => { toCard('word'); S.kind = 'word'; flyTo('card'); },
  again: (app) => { toCard('word'); syncKind(); draw(app); },
  leave: () => flyTo('today'),
  show, grade, keep: (app) => sort(app, true), drop: (app) => sort(app, false),
  refill: () => { A.inbox = NEWCARDS.slice(); A.kept = 0; drawAll(true); },
  hear: (app) => { try { const u = new SpeechSynthesisUtterance(SESSION[A.i].word); u.lang = 'en-US'; u.rate = .85; speechSynthesis.cancel(); speechSynthesis.speak(u); } catch (e) { toast(app, 'This browser can’t speak'); } },
  mic: (app, v, b) => { const on = b.classList.toggle('on'); if (!on) A.rec = A.i; $('.ml', b).textContent = on ? 'Listening, tap to stop' : 'Recorded, tap to redo'; },
  pt: (app, v, b) => { A.pts[v] = !A.pts[v]; b.classList.toggle('on', A.pts[v]); b.setAttribute('aria-pressed', A.pts[v]); },
  tree: (app, v, b) => { const o = A.tree[v] = !A.tree[v], box = b.parentNode; box.classList.toggle('o', o); b.setAttribute('aria-expanded', o); $('.kids>div', box).inert = !o; },
  cat: (app, v) => { A.cat = v; A.sub = null; draw(app); },
  sub: (app, v, b) => { A.from = A.cat && !A.sub ? 'cat' : 'top'; A.cat = b.dataset.c; A.sub = v; draw(app); },
  back: (app) => { if (A.sub && A.from === 'cat') A.sub = null; else A.cat = A.sub = null; draw(app); },
  add: (app) => { A.sheet = 'add'; A.sheetIn = app.dataset.s; draw(app, true); $('.addt', app).focus({preventScroll: true}); },
  more: (app) => { A.sheet = 'more'; A.sheetIn = app.dataset.s; draw(app, true); },
  places: (app) => { A.sheet = 'places'; draw(app, true); },
  parent: (app, v, b) => {
    const ps = A.parents[A.sub], on = ps.includes(v);
    if (on && ps.length === 1) return toast(app, 'It has to live somewhere');
    A.parents[A.sub] = on ? ps.filter((x) => x !== v) : [...ps, v];
    b.classList.toggle('on', !on); b.setAttribute('aria-pressed', !on);
  },
  shut: (app) => { A.sheet = null; if (A.sub && !A.parents[A.sub].includes(A.cat)) A.cat = A.parents[A.sub][0]; draw(app, true); },
  save: (app) => { const t = $('.addt', app).value.trim(); if (!t) return $('.addt', app).focus(); A.raw.unshift({icon: /^https?:|\w\.\w{2,}\//.test(t) ? 'link' : 'pencil', t}); A.sheet = null; drawAll(true); toast(app, 'Saved. Claude makes cards from it later.'); },
  soon: (app) => toast(app, 'Only a picture in the lab'),
};
$('#stage').addEventListener('click', (e) => { const b = e.target.closest('[data-a]'), app = e.target.closest('.app'); if (b && app) ACT[b.dataset.a](app, b.dataset.v, b); });
$('#stage').addEventListener('input', (e) => { if (e.target.dataset.t) A.text[e.target.dataset.t] = e.target.value; });
$('#stage').addEventListener('pointerover', (e) => { if (e.target.dataset && e.target.dataset.h) $('.heatcap', e.target.closest('.app')).textContent = e.target.dataset.h; });

/* ---------- the options ---------- */
const lookLine = (s = S) => 'Learner look: ' + LOOK.map((k) => `${k}=${s[k]}`).join(' · ');
function optBtn(k, [v, l, sm]) {
  const on = S[k] === v, at = `data-k="${k}" data-v="${v}" aria-pressed="${on}"`;
  if (k === 'colours') { const p = PALETTES[v][S.night === 'yes' ? 'night' : 'day']; return `<button class="opt pal${on ? ' on' : ''}" ${at}><span class="sw" style="background:linear-gradient(${p.bgs.join(',')})"><i style="background:${p.card}"></i><i style="background:${p.acc}"></i></span>${l}</button>`; }
  if (k === 'font') return `<button class="opt fnt${on ? ' on' : ''}" ${at}><span>${l}</span><b style="font-family:'L ${v}'">Aa</b></button>`;
  return `<button class="opt${on ? ' on' : ''}" ${at}>${l}${sm ? `<small>${sm}</small>` : ''}</button>`;
}
function controls() {
  const el = $('#ctl'), y = el.scrollTop, f = document.activeElement, fk = f && f.dataset && f.dataset.k ? `[data-k="${f.dataset.k}"][data-v="${f.dataset.v}"]` : null;
  const sec = (k) => { const o = OPT[k]; if (o.on && S.screen !== o.on) return ''; return `<section><h2>${o.t}</h2><div class="l-row" style="--n:${o.n}">${o.v.filter((x) => x[0] !== 'all' || !isPhone()).map((x) => optBtn(k, x)).join('')}</div></section>`; };
  const same = (s) => Object.keys(s).every((k) => S[k] === s[k]);
  const keep = store.get('keep', {});
  el.innerHTML = `<div class="l-head"><h1>Learner</h1><span>look lab</span><button class="l-mini" data-l="mix">Surprise me</button><button class="l-mini l-close" data-l="close">Close</button></div>
    <section><h2>Start from <i>then change anything</i></h2><div class="l-row" style="--n:2">${READY.map((r, i) => { const p = PALETTES[r.s.colours][S.night === 'yes' ? 'night' : 'day']; return `<button class="opt ready${same(r.s) ? ' on' : ''}" data-l="ready" data-v="${i}"><span class="sw" style="background:linear-gradient(${p.bgs.join(',')})"><i style="background:${p.card}"></i><i style="background:${p.acc}"></i></span>${r.name}<small>${r.why}</small></button>`; }).join('')}</div></section>
    ${['screen', 'kind', 'night', 'colours', 'font', 'words', 'corners', 'depth', 'cat', 'icon', 'today', 'open', 'grade', 'library', 'menu', 'motion'].map(sec).join('')}
    <section><h2>Keep your favourites <i>and flip between them</i></h2><div class="l-row" style="--n:3">${['A', 'B', 'C'].map((k) => `<button class="opt${keep[k] && LOOK.every((x) => keep[k][x] === S[x]) ? ' on' : ''}" data-l="load" data-v="${k}"${keep[k] ? '' : ' disabled style="opacity:.45"'}>${k}<small>${keep[k] ? PALETTES[keep[k].colours].name : 'empty'}</small></button>`).join('')}${['A', 'B', 'C'].map((k) => `<button class="opt" style="font-weight:500;min-height:32px" data-l="keep" data-v="${k}">Keep as ${k}</button>`).join('')}</div></section>
    <section><button class="l-copy" data-l="copy">Copy my choice</button><p class="l-note" id="copied">Then paste it to Claude.</p><textarea id="line" readonly aria-label="Your choice">${lookLine()}</textarea></section>`;
  el.scrollTop = y; if (fk && $(fk, el)) $(fk, el).focus({preventScroll: true});
}
let demoT = 0;
function pick(k, v) {
  S[k] = v; clearTimeout(demoT);
  const to = OPT[k].to, all = S.screen === 'all';
  if (k === 'screen') { A.sheet = null; A.cat = A.sub = null; if (v === 'card' && !SESSION[A.i]) toCard(S.kind); frames(); }
  else if (k === 'kind') { toCard(v); drawAll(); }
  else {
    if (to && !all && S.screen !== to) { S.screen = to; A.sheet = null; if (to === 'library') A.cat = A.sub = null; paint(); frames(); }
    if (k === 'library') A.cat = A.sub = null;
    if (['open', 'grade', 'motion'].includes(k)) {
      const app = $('.app[data-s=card]');
      if (app) { if (!SESSION[A.i] || SESSION[A.i].kind === 'thought') { toCard('word'); S.kind = 'word'; } A.open = k === 'grade'; paint(); draw(app); if (k !== 'grade') demoT = setTimeout(() => show(app), 650); }
    } else if (['today', 'library', 'menu'].includes(k)) drawAll();
  }
  paint(); controls(); save();
}
function useLook(s) { Object.assign(S, s); clearTimeout(demoT); if (SESSION[A.i]) A.open = false; A.cat = A.sub = null; paint(); drawAll(); controls(); save(); }
$('#ctl').addEventListener('click', (e) => {
  const b = e.target.closest('button'); if (!b) return;
  if (b.dataset.k) return pick(b.dataset.k, b.dataset.v);
  const v = b.dataset.v;
  if (b.dataset.l === 'ready') useLook(READY[v].s);
  if (b.dataset.l === 'mix') useLook(Object.fromEntries(LOOK.filter((k) => k !== 'night').map((k) => { const o = OPT[k].v; return [k, o[Math.floor(Math.random() * o.length)][0]]; })));
  if (b.dataset.l === 'keep') { store.set('keep', {...store.get('keep', {}), [v]: Object.fromEntries(LOOK.map((k) => [k, S[k]]))}); controls(); }
  if (b.dataset.l === 'load') { const s = store.get('keep', {})[v]; if (s) useLook(s); }
  if (b.dataset.l === 'close') document.body.classList.remove('sheet');
  if (b.dataset.l === 'copy') {
    const t = $('#line'); t.focus(); t.select();
    const said = (ok) => { $('#copied').textContent = ok ? 'Copied. Paste it to Claude.' : 'Select the line below and copy it.'; };
    if (navigator.clipboard) navigator.clipboard.writeText(lookLine()).then(() => said(true), () => said(document.execCommand('copy'))); else said(document.execCommand('copy'));
  }
});
$('#fab').innerHTML = I('ellipsis'); $('#fab').onclick = () => document.body.classList.add('sheet');

/* ---------- the address keeps the state, so a reload opens the same look ---------- */
function save() { history.replaceState(null, '', '#' + ['screen', 'kind', ...LOOK].map((k) => `${k}=${S[k]}`).join('&')); }
function load() { const h = new URLSearchParams(location.hash.slice(1)); for (const k in OPT) if (h.has(k) && OPT[k].v.some((x) => x[0] === h.get(k))) S[k] = h.get(k); }
function size() { const p = isPhone(); if (document.body.classList.contains('ph') !== p) { document.body.classList.toggle('ph', p); frames(); controls(); } fit(); }
load(); toCard(S.kind);
document.body.classList.toggle('ph', isPhone());
paint(); frames(); controls(); save();
addEventListener('resize', size);
addEventListener('hashchange', () => { load(); toCard(S.kind); paint(); frames(); controls(); });
window.LAB = {S, A, pick, useLook, READY, OPT, show: () => show($('.app[data-s=card]'))};
