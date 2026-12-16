# Store screenshot evidence

These images are listing drafts captured from the current Flutter UI with synthetic fixture data only. The capture harness is temporary and is intentionally not committed.

Target sets:

- `iphone-6.9-*.png`: 1320x2868, rendered from a 440x956 logical viewport at 3x device-pixel ratio.
- `ipad-13-*.png`: 2064x2752, rendered from a 1032x1376 logical viewport at 2x device-pixel ratio.
- `play-phone-*.png`: 1080x1920 (9:16) PNGs derived without scaling from the earlier 1080x2340 captures, which were rendered from a 360x780 logical Flutter Web viewport at 3x device-pixel ratio. These are pixel-preserving target-size artifacts, not a new 360x640 capture.
  - `play-phone-vocabulary.png` and `play-phone-stories.png` retain source rows 0–1919; their remaining source rows are blank background.
  - `play-phone-word-detail.png` concatenates source rows 0–999 and 1420–2339, removing only source rows 1000–1419 of blank background so the card shadow and complete `+` button remain intact.

Each set shows the same three core flows: the saved vocabulary list, a word explanation, and generated stories. No login credentials, personal data, or live backend responses are included.
