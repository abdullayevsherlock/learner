# Learner, the app

Flutter, for Android (8.0 and newer). The look comes from [../look-lab](../look-lab/README.md).

## Where it is

| Step | What | State |
|---|---|---|
| 1 | The final look with sample cards: Today, a review with flipping and swiping, Library | **done**, 2026-12-22; gestures, sound and SWE from the owner's feedback, 2026-12-23 |
| 2 | Real cards: saved on the phone, FSRS decides when they come back, the "+" button, Inbox | **done**, 2026-12-24 |
| 3 | Sync with the monoblock | **done**, 2026-12-25 |
| 4 | "Add this to Learner": Claude makes the card | **done**, 2026-12-25; nothing changed in the app |
| 5 | Cards in HTML: any look, any movement, and no new APK for a new design | **works**, and the owner likes it, 2026-12-25. Trying more cards, on the branch `html-cards` |
| 6 | Feedback on a card: a few words, to go through with Claude | next |
| 7 | Progress, and backups to Telegram | |

Everything is saved the way the contract with the backend says (`lrn-contract.md`, see [../CLAUDE.md](../CLAUDE.md)):
the ids, the times, and what is not sent yet (`unsent`).

## The sync

`lib/data/sync.dart`. No screen waits for it, and away from the monoblock's Wi-Fi the app works as before.

- It syncs when the app opens, about 3 seconds after a change, and when the backend says that something is new.
  When the app is closed it does nothing.
- Settings (in Progress) shows when it worked last, how many changes wait, and what is wrong. A tap syncs now.
- **The key is never in this repo.** `tool/build.sh` reads it from the monoblock and builds it in. An app built
  without it has no sync.
- **Do not open the real build on the test phone**: it would sync with the owner's real cards. Make a test build
  for a throwaway backend (`LRN_KEY` and `LRN_URL`, see `tool/build.sh`). From the test phone the Mac is `10.0.2.2`.

## How cards come and go

- **New cards wait in the Inbox**, the 20 that came with the app too. Up = keep, down = drop, sideways = look
  at the others first. A tap on a category shows only its cards. What is not decided stays there.
- **Claude's cards come with the sync.** The owner says "add this to Learner" (or `a2l`) in any Claude Code session;
  how is in the owner's brief, `skills/a2l/`. It sends them to the backend, and they are in the Inbox a moment later.
- **An `html` card** is a small web page for each side, for what is best seen moving. The app tells it about itself (day
  or night, colours, letters, category…) and **forces nothing**: the card takes what it wants. `assets/card.css` is the
  look of the other cards, for a card that asks for it. All of it is in the contract. The app keeps every touch, so it flips and swipes like the others. A page stands still while its card
  moves: with both at once a flip was 2 to 5 times slower.
- **"+"** saves a rough note. It also still takes pasted cards, but **the owner does not want to paste** (2026-12-25). `sub` is a subcategory's name; the fields of `body` are in the contract.

  ```json
  {"cards": [{"kind": "word", "sub": "New words", "body": {"title": "candid", "answer": "Honest.", "uzbek": "ochiq"}}]}
  ```

- **FSRS** gets whole days, and a day starts at 4 in the morning. At most 10 new cards a day come into
  Today (`Deck.newPerDay`). A forgotten card stays in Today until it is remembered.
- A day has its check mark when at least one card was answered.
- Not there yet: changing or removing a card that was kept, and adding or renaming categories.

## A new version

Every APK the owner gets is a new version, so they can see what they have (Progress, then Settings):

1. Raise `version` in `pubspec.yaml`: `0.3.0+3` becomes `0.4.0+4`. The number after `+` always goes up by one.
2. Put it on top of `assets/versions.json`: one line for the owner, then every change they can notice, in plain
   words. A test fails if the two files do not agree.
3. Build, send it on Telegram, and push. The app compares itself with that file **on GitHub**, so before the push
   it can't know about the new version.

## How it feels in the hand (the owner, 2026-12-23, after using step 1)

They hold the phone in the right hand and use the thumb. What is used most sits low and to the right.

- **Flipping:** tap the card, as many times as you like.
- **Answering:** swipe **up** = got it, **down** = forgot. A short flick is enough. Swiping right was hard for them.
- **Left and right only look:** right goes to older cards, left comes back. Nothing is answered there.
- **An English word:** its sound key is big, low on the right, at the same place on both sides. On the
  back: **the Uzbek translation first and biggest**, then the meaning, then the example. The meaning
  and the example have a sound key too.
- **A set of cards** can be skimmed: open any card and go left and right. Nothing is counted.

## Later

Saying an answer out loud, search and a Mnemonics category come after step 7. In the lab they are only
pictures, so the app has no buttons for them yet.

## Run it

```bash
flutter test                                                  # every card on two screen sizes, day and night
tool/see-card.sh cards.json 2 4                               # pictures of html cards, before they are sent
tool/build.sh                                                 # build/app/outputs/flutter-apk/app-release.apk, with the key
tool/test-phone.sh                                            # a test phone without a window
adb -s emulator-5580 install -r build/app/outputs/flutter-apk/app-release.apk
adb -s emulator-5580 exec-out screencap -p > screen.png
tool/test-phone.sh stop
```

`adb` is in `~/Library/Android/sdk/platform-tools/`.

## The code

| | |
|---|---|
| `lib/look.dart` | every colour, letter size, corner and movement. Change the look here |
| `lib/data/` | what a card is (`models.dart`), everything the screens show (`deck.dart`), the database (`store.dart`), the sync (`sync.dart`), when a card comes back (`schedule.dart`), pasted cards (`paste.dart`), what the app starts with (`starter.dart`), the versions (`versions.dart`) |
| `lib/screens/` | one file per screen |
| `lib/widgets/` | the shared pieces, the card that flips and swipes, the two sides of each kind of card, and the page of an `html` card (`html_side.dart`) |
| `assets/card.css` | the look of the app's own cards again, for `html` cards. Change it together with `look.dart` and `card_faces.dart` |

- Gradle is 9.4.1, newer than Flutter's default, because this Mac's Android Studio has Java 25.
- **The app has its own signing key**, in `~/.android/learner/` on the Mac, never in this repo. Without that
  key an update can't be installed over the app: it has to be removed first, and its cards with it.
- **The tables have a version** (`store.dart`). Changing them needs an `onUpgrade`, or the cards are lost.
- The fonts are cut down to Latin, Cyrillic and pronunciation signs. Both are under the SIL Open Font
  License, next to the files.
