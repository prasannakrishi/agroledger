# AgroLedger fonts

AgroLedger must support English and Nepali text consistently.

## Approved font families
- **Noto Sans** — primary UI font for Latin text and numerals.
- **Noto Sans Devanagari** — Nepali/Devanagari script and mixed-language fallback.

## Official source
- Noto Sans: https://fonts.google.com/noto/specimen/Noto+Sans
- Noto Sans Devanagari: https://fonts.google.com/noto/specimen/Noto+Sans+Devanagari
- Upstream font files and OFL licenses: https://github.com/google/fonts/tree/main/ofl

Both families are distributed under the SIL Open Font License. Include the corresponding OFL license text alongside any vendored font binaries.

## Integration
When the Flutter application is added, vendor the variable TTF files in this directory and register them in `pubspec.yaml` under `flutter/fonts`. Use Noto Sans as the default family and Noto Sans Devanagari as the fallback for Nepali glyphs. Do not rely on network font loading at runtime; the app must render correctly offline.

> This documentation records the selected font families. Font binaries are not yet vendored in this commit.
