# HTML cards, and an app without its own cards

Talked through with the owner, 2026-12-25. **Part 1 is built** (0.5.0, the same day), and the owner tries it on their phone.
**Part 2 is not: wait for their word.**

## What the owner wants

- **Everything comes from the database.** Claude saves a card on the monoblock, the sync brings it to the Inbox, the
  owner keeps it, drops it or gives feedback. A new card or a new design must never need a new APK.
- **A card can look like anything**: its own animations, fonts, headers, layout. This was the idea from the start
  ([idea.md](idea.md)), and 0.4.0 can't do it: a card is one of five kinds, text only, drawn by the app
  (`app/lib/widgets/card_faces.dart`), with two built-in animations (`demos.dart`).

## 1. A new kind, `html`: built, not judged yet

What a card can use is in the contract ("An `html` card"), and the app's side of it is `app/lib/widgets/html_side.dart`.
The five kinds stay for everyday cards. The first `html` card is "Cache stampede".

- **Next: the owner says if it feels right on their phone.** On the test phone (0.5.0) a flip is as smooth as on a plain
  card, about 17 ms a frame. Only their phone can say the rest.
- **Known and not solved:** a page needs a moment to load, so the card is empty for about half a second on the test
  phone when it comes in. If it bothers the owner: load the next card's pages ahead.
- **Two things that made it work.** The hidden side is really drawn, under the other one; without that the card turned to an
  empty side. And a page stands still while its card moves; with both at once a flip was 2 to 5 times slower.
- To check it again, record the test phone and look at the frames. The frame times alone looked fine while the back was empty.

## 2. The app's own cards and categories go

Decided by the owner: **delete them from the app's code only. Never from the monoblock or the phone**: they like these
cards.

- Checked 2026-12-25: the monoblock has all 20 cards, the 4 categories and the 15 subcategories. Check again before.
- So: no `starter.dart`, and no `addMissing` in `Deck.open`. Do not send `deleted_at` for any of them. What is on the
  phone stays there, and a new phone gets it all with its first sync.
- An app that has not synced yet is then empty. The screens need to look right without any category.
- The tests use the starter things (`test/helpers.dart`, `data_test.dart`, `sync_test.dart`): move them into `test/`.
- The contract has a rule about "the categories it starts with". It goes too.

## Flutter or a JavaScript framework?

The owner asked, since HTML will be used a lot. They are not against Flutter. **Claude's advice: stay with Flutter.** They left
it to Claude whether to build a small Capacitor app to compare; Claude chose not to for now.

- The HTML cards look the same either way: on Android both show them with the same Chromium. React Native
  needs a web view for them too.
- What is around the cards works already: gestures, sync, FSRS, offline, tests. A rebuild would only bring it back to here.
- The real gain of a web app (Capacitor): the app itself could change without a new APK, and a card would not be a
  web view inside another app.
- **Look at it again if** part 1 feels bad on the owner's phone, or if nearly every card becomes HTML.
  The cards and the backend do not depend on Flutter, so moving later loses no cards.
