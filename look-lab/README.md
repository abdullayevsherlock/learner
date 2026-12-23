# Look lab

One page where the owner chooses how the app looks and works, before any app code is written.
Open `index.html` in a browser: options on the left, the app on the right. It works offline.
"Copy my choice" gives one line (`Learner look: colours=… · font=… · …`) that says exactly what was picked.

- Everything in it is sample content. **This repo is public: no real cards here.**
- Change a file in `src/`, then `node build.mjs` writes `index.html` again.
- Colours are in `src/palettes.js`; `node check.cjs` checks that every text is readable on its ground.
- Fonts (SIL Open Font License) and icons (Lucide, ISC) are built in. All can be used in the real app.

## Categories (the owner, 2026-12-22)

- **Design, not Frontend.** The goal is design words (components, styles, screens and flows) to
  write better prompts and know the options for future apps, not to learn frontend code. So a
  Design card shows how to use the word **in a prompt**.
- **SWE, not Backend and Big tech** (2026-12-23, after using the app). One main category for all of
  software: APIs, databases, system design, Go, network, git, tools and shortcuts (VS Code, Chrome),
  big tech. Many things belong to neither "backend" nor "big tech", and the goal is to learn widely.
  The lab still shows the old two.
- **No "Growth" category.** Maybe a Mnemonics one later. The app must make adding a category easy.

## The final look (the owner's pick, 2026-12-22)

`Learner look: colours=firuza · night=yes · font=mplusrounded · words=bookq · corners=soft · depth=raised · cat=band · icon=emoji · today=planweek · open=flip · grade=swipe · library=tree · menu=bar · motion=lively`

Build the app to match this. It is "Round two" under "Start from" in the lab. They picked it looking
at the night side; the colour set has a day side too. Their first pick, "Your pick" in the lab, was the
same but with `words=book · cat=full · today=plan`.
