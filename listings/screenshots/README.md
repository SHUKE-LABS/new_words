# Store screenshots

Eight captioned scenes for each device and language, 48 PNGs in all, made by one command:

```bash
tool/listings/run.sh
```

It takes about a minute and needs Flutter, Python 3 with Pillow and fontTools, and the Noto fonts (Debian packages `fonts-noto-cjk` and `fonts-noto-core`; set `LISTING_NOTO_DIR` if they are not under `/usr/share/fonts`).

Files are named `<device>-<language>-<number>-<scene>.png`; upload them in number order.

| Device | Size | Store |
| --- | --- | --- |
| `iphone-6.9` | 1320x2868 | App Store, iPhone 6.9" |
| `ipad-13` | 2064x2752 | App Store, iPad 13" |
| `play-phone` | 1296x2304 (9:16) | Google Play, phone |

## Scenes

| # | Scene | Screen |
| --- | --- | --- |
| 1 | `add-word` | Add-word dialog over the word list |
| 2 | `word-list` | New Words tab |
| 3 | `explanation` | Word page |
| 4 | `story` | Story with the explanation of a tapped word that is not in the list yet |
| 5 | `stories` | Stories tab |
| 6 | `listen` | Listen mode, missing word answered |
| 7 | `review` | Review card with Again and Got it |
| 8 | `speak` | Speak mode with the heard text and the comparison |

## How it works

Everything is in `tool/listings/`:

1. `capture.dart` runs the real app screens in Flutter widget tests, one test file per device. It taps its way to each scene and saves the pixels. Fake services replace the backend, text-to-speech and speech recognition, so there is no login, network or device.
2. `compose_screenshots.py` puts the caption band above each capture. It never scales or crops the app pixels.
3. `validate_screenshots.py` checks the caption band, that the app content reaches the bottom edge, and that no text mentions a price or "free". `tool/validate_store_listings.dart` checks the file names, sizes and alpha channel, and the texts in `listings/ios.md` and `listings/play.md`.

Working files and a contact sheet per set go to `tool/listings/out/`, which git ignores. Look at the contact sheets after every run.

## Changing something

- **Caption**: edit `captions.json`, then run `tool/listings/run.sh --compose-only`, which reuses the last captures. Only the band of that caption changes.
- **Data**: edit `fixtures/en.json` (an English speaker learning Spanish) or `fixtures/zh.json` (a Chinese speaker learning English). All of it is made up. Every word in `wordList` needs an entry in `explanations`, which the list card and the word page share. A card shows the title and text of the first meaning and cuts them at 80 characters together, so keep them within that.
- **Size or band**: edit `profiles.json`. The band must stay under 20% of the height.
