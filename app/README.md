# Learner, the app

Flutter, for Android (8.0 and newer). The look comes from [../look-lab](../look-lab/README.md).

## Where it is

| Step | What | State |
|---|---|---|
| 1 | The final look with sample cards: Today, a review with flipping and swiping, Library | **done**, 2026-12-22; gestures, sound and SWE from the owner's feedback, 2026-12-23 |
| 2 | Real cards: saved on the phone, FSRS decides when they come back, the "+" button, Inbox | next |
| 3 | Sync with the monoblock | |
| 4 | "Add this to Learner": Claude makes the card | |
| 5 | Progress, and backups to Telegram | |

Step 2 saves things the way the contract with the backend says (`lrn.md`, see [../CLAUDE.md](../CLAUDE.md)):
the ids, the times, and what is not sent yet. Then step 3 only adds the sending.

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

Saying an answer out loud, search and a Mnemonics category come after step 5. In the lab they are only
pictures, so the app has no buttons for them yet.

## Run it

```bash
flutter test                                                  # every card on two screen sizes, day and night
flutter build apk --release --target-platform android-arm64   # build/app/outputs/flutter-apk/app-release.apk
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
| `lib/data/` | what a card is (`models.dart`), the sample cards, and what was done today (`deck.dart`) |
| `lib/screens/` | one file per screen |
| `lib/widgets/` | the shared pieces, the card that flips and swipes, the two sides of each kind of card |

- Gradle is 9.4.1, newer than Flutter's default, because this Mac's Android Studio has Java 25.
- **Before real cards are on a phone (step 2), give the app its own signing key.** Now it uses this
  Mac's debug key. A new key later means removing the app first, and its cards with it.
- The fonts are cut down to Latin, Cyrillic and pronunciation signs. Both are under the SIL Open Font
  License, next to the files.
