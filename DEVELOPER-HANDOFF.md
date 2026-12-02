# Diwan-e-Asif — Developer Handoff (v0.2.0+2, debug)

A Flutter app (offline-first Urdu literary library) featuring ONLY the Naats/Kalam of
Dr Muhammad Ashraf Asif Jalali Sahib. Built 2026-12-02. This is a **debug build**,
not a release.

## What is inside

- `lib/` — original app code (no copied code from any reference project):
  `main.dart`, `core/`, `data/`, `screens/` (Home, Kalam list, Reader, Search,
  Favourites, About Author, Settings), `widgets/`.
- `assets/data/catalogue.json` (version 2) — the bundled catalogue (see Data
  below). `assets/data/README.md` — catalogue notes.
  `tools/parse_catalogue.py` + `tools/assemble_catalogue.py` — the scripts
  that build the catalogue; `tools/transcription/` holds the three
  transcription JSONs, their notes, and `parse_chaharum.py`.
- `assets/fonts/` — Nafees Nastaleeq (bundled default) + Noto Nastaliq Urdu
  (fallback). **Jameel Noori Nastaleeq is NOT bundled** (personal-use-only,
  licence contested) — do not add it without written permission.
- `assets/images/app-logo.png` — the Idara Sirat-e-Mustaqeem emblem supplied
  by the user as the app icon/logo (SHA-256
  `8a77cc23d957cb05bd11b4a626419a0897274abe703f101a0c8b0430b1ad4413`).
  Used in the AppBar, Splash, About Author, and featured-card tile
  (ع monogram is the load-failure fallback only). Launcher icons generated
  from it by `tools/generate_icons.py` — Android legacy mipmaps + adaptive
  icon (emblem scaled to fit the 66dp safe zone, 0 pixels cut by circle or
  rounded-square masks) + all iOS AppIcon sizes. The emblem is never cropped.
- `test/` — 25 tests (`flutter test`, all passing at handoff).
- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/` — standard
  `flutter create` scaffolding. Package: `com.talhagohar.diwaneasif`.
- Design docs (not in this zip): `~/workspace/diwan-e-asif/design/`
  — v6 master design (`07-v6-master-design.md`, authoritative on structure)
  and v7 lib-reference design (`08-v7-lib-reference-design.md`).

## Build and run

```sh
flutter pub get
flutter analyze        # clean at handoff
flutter test           # 25/25 passing at handoff
flutter build apk --debug
```

Sandbox notes (if you build in the same sandbox): `JAVA_HOME=/home/hatch/.jdk21`,
`GRADLE_USER_HOME=/home/hatch/.gradle`,
`JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true`. Debug APK at handoff:
165,307,747 B, SHA-256
`09fddefed9ff66c60405d76b8d459d6af35674804031fd307eecd723c5a930e8`
(versionCode 2, versionName 0.2.0, aapt-verified).

## Data — all four collections now in the app (132 rows, 910 shers)

- Qist Dom Pakistan: **21 Kalam, 136 shers, full text**, each marked
  «تصدیق جاری ہے» (titles verified 21/21 against the source PDF;
  verse-by-verse proofreading still open).
- Qist Chaharum (Milad): **54 Kalam, 414 shers, full text**, parsed from
  INP 01 runs. Status «تصدیق جاری ہے»; **no count shown in the app**
  (`kalamCount: null`) — no PDF exists to verify titles/boundaries against.
  Three Kalam are incomplete in the source itself (chaharum-30, -34, -50)
  and are flagged `isIncomplete` with «نامکمل کلام — بقیہ اشعار دستیاب نہیں»
  in the Reader.
- Qist Awwal: **44 Kalam, 263 shers, full text**, transcribed verbatim from
  rendered PDF pages (their INP is still missing). 7 Punjabi Kalam, 6
  first-line titles (`titleUncertain`), duplicate «منقبت سیدنا امام حسین»
  kept twice (awwal-08, awwal-16). 38 readings flagged «نقل میں مشتبہ» —
  transcribed as read, never corrected.
- Khatm-e-Nabuwwat (the OTHER Qist 4): **13 Kalam, 97 shers, full text**,
  transcribed verbatim from rendered PDF pages. 8 first-line titles, 13
  readings flagged «نقل میں مشتبہ». No Imam Noorani section exists in the
  8 pages — nothing added.
- Distinct Kalam: **131** — «لَا نَبِیَّ بَعْدِیْ» exists as TWO editions
  (chaharum-20 + khatm-04) with real lexical variants, so both rows are kept
  verbatim and cross-referenced instead of merged.
- The two distinct "Qist 4" collections (Milad Chaharum vs Khatm-e-Nabuwwat)
  are kept separate and must never be merged.
- Never invent a Kalam, title, verse, or count.

Open proofreading items: verse-by-verse proofreading is still open for ALL
qists; 38 Awwal + 13 Khatm uncertain readings need the original INPs or a
higher-dpi render; Qist Chaharum needs its PDF for title/boundary
verification; the INPs for Awwal and Khatm are still missing.

## Deliberately NOT in this build

Supabase / any network call / secrets, audio (future phase), admin CMS
(Maqbool card currently falls back to the most recent eligible Kalam),
author photo (emblem used instead; monogram is the fallback),
Library/Downloads tabs, bookmarks / continue-reading.

## Known notes

- `share_plus` applies the Kotlin Gradle Plugin; a future Flutter version will
  require the built-in-Kotlin variant — upgrade `share_plus` before a release
  build. Not a debug blocker.
- At 36dp in the AppBar the emblem is small: dome + globe are recognisable,
  the banner calligraphy is not legible at that size. That is the accepted
  compromise (full emblem, never redrawn or simplified).
- No keystore, no `.env`, no credentials in this project. Debug-signed only.
