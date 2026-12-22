# Look lab

One page where the owner chooses how the app looks and works, before any app code is written.
Open `index.html` in a browser: options on the left, the app on the right. It works offline.
"Copy my choice" gives one line (`Learner look: colours=… · font=… · …`) that says exactly what was picked.

- Everything in it is sample content. **This repo is public: no real cards here.**
- Change a file in `src/`, then `node build.mjs` writes `index.html` again.
- Colours are in `src/palettes.js`; `node check.cjs` checks that every text is readable on its ground.
- Fonts (SIL Open Font License) and icons (Lucide, ISC) are built in. All can be used in the real app.

## The owner's pick so far (2026-12-22)

"The closest thing I can come with", so not final yet:

`Learner look: colours=firuza · night=yes · font=mplusrounded · words=book · corners=soft · depth=raised · cat=full · icon=emoji · today=plan · open=flip · grade=swipe · library=tree · menu=bar · motion=lively`
