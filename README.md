# Awaaz (آواز): a multilingual interface for low-literacy users

A visual-first Flutter app that can be used without reading. Every action is a
large picture, every phrase is spoken aloud, and Urdu and English can be
switched from any screen.

<p>
  <img src="docs/home-ur.jpg" width="230" alt="Home screen in Urdu">
  <img src="docs/guide-ur.jpg" width="230" alt="Guide step showing six spoons of sugar">
  <img src="docs/quiz-en.jpg" width="230" alt="Listen-and-find quiz">
</p>

## What it does

- **Picture guides** for health, money, farming and phone use. Each step is one picture and one short spoken sentence.
- **Emergency calls** to 1122, 15 and 115, with a second press to avoid accidental calls.
- **Listen and find**: hear a word, touch its picture, then see how it is written.
- **Urdu / English switch** on every screen after the first, with full right-to-left layout.
- **Slow voice** option, saved with the language choice.

## Design decisions

| Problem | Decision |
| --- | --- |
| Users may not read labels | Each tile has a speaker button that says its name without opening it |
| Getting stuck in the wrong language | Both languages are always visible, each in its own script |
| Amounts are hard to convey | Six spoons are drawn as six spoons; half a spoon is drawn half full |
| Fear of pressing the wrong thing | Back, language and replay stay in the same place on every screen |
| Small or shaky taps | Touch targets are at least 48 px, and main buttons are 72 to 96 px |

## Run it

Needs Flutter 3.50 or newer.

```sh
flutter pub get
flutter run -d edge      # or chrome, or a connected phone
flutter test
```

## Urdu voice

Speech uses the voices installed on the device, through `flutter_tts`.

- **Android:** install the Urdu voice in the settings of your text-to-speech engine.
- **Web:** it depends on the browser. Microsoft Edge has Pakistani Urdu voices and is the browser this was tested in; they need an internet connection.
- If there is no voice for the chosen language, the app shows a yellow bar with a muted-speaker icon.

## Figma

`design/` holds files for Figma, not a finished Figma project:

- `wireframes.svg`: drag it onto a Figma canvas to get editable layers.
- `tokens.json`: colours, type and sizes in the Tokens Studio plugin format. They match `lib/core/theme.dart`.

## Code map

```
lib/core/      language, speech, app state, theme
lib/data/      all topics, guides and phrases in both languages
lib/screens/   language, home and topic, guide, emergency, quiz
lib/widgets/   shared frame, tiles, speaker button, spoon picture
test/          runs every guide in both languages on a small phone
```

To add a guide, add one entry to `lib/data/content.dart`.

## Status

This is a prototype. It has not yet been tested with low-literacy users, and
the health and farming content should be reviewed by a professional before real
use. The diarrhoea drink uses the common home recipe of 1 litre of water, 6 level
teaspoons of sugar and half a level teaspoon of salt.
