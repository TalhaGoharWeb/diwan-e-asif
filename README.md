# Diwan-e-Asif (دیوانِ آصف)

A dedicated digital Urdu literary library featuring **exclusively** the Naats and
poetic Kalam of **Dr Muhammad Ashraf Asif Jalali Sahib** — no other poets, no
other content.

The app is **reading-first and offline-first**: the full verified corpus ships
inside the app, so every Kalam can be read without an internet connection.
There is no audio player in v1 — audio is a future phase.

> **Status: debug build v0.2.1+3.** The app is under active development. All
> Kalam are currently marked **تصدیق جاری ہے** (verification in progress) while
> verse-by-verse proofreading against the original sources is still open.
> Nothing in the corpus has been invented, completed, or paraphrased.

---

## Features

- **Home (صفحۂ اول)** — AppBar with the Idara emblem and app title, a
  three-dot menu (About Author / Share App / Settings), and four sections:
  featured **مقبول کلام**, Book Cards per Qist, Recently Added, and Coming Soon
  (hidden automatically when nothing is locked).
- **Book / Qist cards** — one card per collection. A thumbnail is shown when
  one is uploaded; otherwise a typographic cover is generated automatically
  (collection title in large Nastaleeq on a solid cloth background) — never a
  blank or broken-image placeholder.
- **Kalam list** — every Kalam in a Qist with its title, opening Misra,
  verification badge, and favourite action.
- **Reader (مطالعۂ کلام)** — distraction-free Urdu reading: couplets as
  separate units, band numbers, a reading-progress bar, font-size steps,
  three reader themes (روشن / کتابی / تاریک), favourite, share, and source
  information at the bottom. Long-press a couplet to copy it, share it, share
  it as an image, or add it to favourites. Incomplete Kalam display
  «نامکمل کلام — بقیہ اشعار دستیاب نہیں» and are never completed by invention.
- **Search (تلاش)** — offline, Urdu-first: search by Kalam title, opening
  verse, or full text, with suggestions, recent searches, and Urdu spelling
  normalisation (common keyboard variations still find results).
- **Favourites (پسندیدہ)** — saved Kalam, sorted by most recently favourited,
  stored locally and available offline.
- **About Author (مصنف کے بارے میں)** — a dignified author profile with a
  short Urdu biography (editable through the admin system in future).
- **Settings (ترتیبات)** — reading settings (default font size, reader theme),
  appearance (light / dark / system), storage (cache info, clear cache), and
  application info (share app, privacy policy, open-source font licences,
  app version). No audio settings in v1.

Bottom navigation has exactly three tabs: **صفحۂ اول · تلاش · پسندیدہ**.
The interface is fully RTL.

---

## The corpus (what is inside the app)

All content comes from source files supplied by **Mufti Muhammad Ibrahim
Jalali Sahib** (assistant to Dr Jalali Sahib and head of the IT department of
Idara Sirat-e-Mustaqeem), with permission granted by the author. Full
provenance is in [`assets/data/README.md`](assets/data/README.md).

| Qist / collection | Kalam | Shers | Source | Status |
|---|---:|---:|---|---|
| Qist Dom — Pakistan Zinda Bad | 21 | 136 | `03.INP` (InPage 3), titles verified 21/21 against `02.pdf` | تصدیق جاری ہے |
| Qist Chaharum — Milad | 54 | 414 | `01.INP` raw runs, parsed (no PDF exists yet) | تصدیق جاری ہے |
| Qist Awwal — Fatima Zahra + Hasnain Kareemain | 44 | 263 | Transcribed verbatim from rendered PDF pages | تصدیق جاری ہے |
| Khatm-e-Nabuwwat (the *other* Qist 4) | 13 | 97 | Transcribed verbatim from rendered PDF pages | تصدیق جاری ہے |
| **Total** | **132 rows / 131 distinct Kalam** | **910** | | **0 locked** |

Notes on accuracy — read before quoting or reusing the text:

- **«لَا نَبِیَّ بَعْدِیْ» exists as two editions** (Chaharum and Khatm) with
  real lexical variants (e.g. بالیقیں / بالیقین). Both are kept verbatim and
  cross-referenced; they were not merged.
- **«منقبت سیدنا امام حسین» appears twice** in Qist Awwal (different texts),
  kept as two separate Kalam distinguished by first line.
- **Three Kalam are incomplete in the source itself** and are flagged as such;
  their missing verses are never invented.
- **51 readings are flagged «نقل میں مشتبہ»** (38 in Awwal, 13 in Khatm) in
  [`tools/transcription/awwal-notes.md`](tools/transcription/awwal-notes.md)
  and [`tools/transcription/khatm-notes.md`](tools/transcription/khatm-notes.md)
  — transcribed as read, never silently corrected.
- The Qist Chaharum count is **not shown in the app** until its titles and
  boundaries can be verified against rendered pages (no PDF of it exists yet).
- The two distinct "Qist 4" collections (Milad Chaharum vs Khatm-e-Nabuwwat)
  are kept separate and must never be merged merely because they share a
  numbering label.
- Not in the app: Majmua Qist 3 (existence unknown) and the "Imam Noorani"
  section (not found in any source received so far).

---

## Design

The visual system follows the v6 master design and the v7 reference design in
`~/workspace/diwan-e-asif/design/` (not part of this repository):

- Warm paper background, deep emerald green primary, antique gold used only
  for subtle accents and fine separators — no large gold surfaces, no
  excessive gradients.
- **Nafees Nastaleeq** for Urdu (bundled), Noto Nastaliq Urdu as fallback.
  Poetry is set at 20sp with 1.9 line height; Nastaleeq is never artificially
  bolded.
- App icon and in-app logo: the Idara Sirat-e-Mustaqeem emblem supplied by
  the user (`assets/images/app-logo.png`), used as the Android launcher icon
  (legacy + adaptive, all densities), the iOS app icon, the AppBar logo, the
  splash screen, and the About Author screen. The ع monogram remains only as
  the image-load fallback.

---

## Project structure

```text
lib/
  main.dart               App entry point
  core/                   Theme, Urdu text normalisation
  data/                   Catalogue model, app state
  screens/                Home, Kalam list, Reader, Search, Favourites,
                          About Author, Settings, Qists, main shell
  widgets/                Shared components
assets/
  data/catalogue.json     Bundled corpus (generated — see below)
  data/README.md          Catalogue provenance and verification notes
  fonts/                  Nafees Nastaleeq, Noto Nastaliq Urdu
  images/app-logo.png     Idara emblem (icon + logo)
tools/
  parse_catalogue.py      Qist Dom parser (INP 03 runs)
  assemble_catalogue.py   Merges Dom + transcription JSONs into catalogue.json
  transcription/          Chaharum parser + Awwal/Khatm transcription JSONs
                          and per-reading uncertainty notes
  generate_icons.py       Launcher / adaptive icon generation
test/                     Catalogue, Urdu normalisation, and widget smoke tests
```

The catalogue is **generated, not hand-edited**: change the transcription
inputs under `tools/transcription/` (or the parsers) and regenerate with
`tools/assemble_catalogue.py`; do not edit `assets/data/catalogue.json` by
hand.

---

## Getting started

### Prerequisites

- Flutter SDK **3.47.5** (or `>=3.24.0`, Dart `^3.5.0`)
- Android SDK (Android Studio or command-line tools) for Android builds
- Xcode for iOS builds (macOS only)

### Run, test, build

```sh
flutter pub get
flutter analyze        # clean at v0.2.1
flutter test           # 32/32 passing at v0.2.1
flutter run            # debug on a connected device / emulator
flutter build apk --debug
```

Sandbox build notes (if you build in the original sandbox):

```sh
export JAVA_HOME=/home/hatch/.jdk21
export GRADLE_USER_HOME=/home/hatch/.gradle
export JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true
```

### Debug APK (v0.2.1+3)

- Size: 167,935,392 B (debug builds are large — JIT kernel + all ABIs)
- SHA-256:
  `da670638050efc39086234a8d0fdbd8894c38a7ced3e8bd6d065e2513c8b8d64`
- Package: `com.talhagohar.diwaneasif`, versionCode 3, versionName 0.2.1
- Debug-signed. No keystore, no `.env`, and no secret credentials are in
  this repository.

---

## Supabase (connection-only, v0.2.1)

The app is wired to the Supabase project `mwwunkplseukvnwnnchr`
(`https://mwwunkplseukvnwnnchr.supabase.co`) with `supabase_flutter`:

- `lib/config/supabase_config.dart` holds only the project URL and the
  publishable (anon) key. The publishable key is public by design; the
  secret / service_role key is never in this repository, the app, or any
  test.
- `lib/services/supabase_service.dart` initialises the client with an 8 s
  cap and runs one health check (`GET /auth/v1/health`, 5 s cap). Init
  never throws: offline, the app starts exactly as before, fully offline
  from its bundled catalogue.
- Settings shows the Supabase status (Connected / Offline — will retry /
  Not configured); tap the row to re-check.

Not done yet: no tables, no migrations, no catalogue sync, no auth, no
storage. Those are later phases.

## Deliberately not in this build

- Supabase tables / data sync / auth (connection-only wiring for now)
- Audio playback, downloads, playlists (future phase)
- Admin CMS (the featured Maqbool card currently falls back to the most
  recently published eligible Kalam)
- Author photograph (monogram/emblem only, until photo permission is confirmed)
- Library / Downloads tabs, bookmarks, continue-reading
- Verse text for any collection not listed in the corpus table above

## Known notes

- `share_plus` applies the Kotlin Gradle Plugin; a future Flutter version
  will require the built-in-Kotlin variant — upgrade `share_plus` before a
  release build. Not a debug blocker.
- At 36dp in the AppBar, the emblem's dome and globe are recognisable but its
  banner calligraphy is not legible. The full emblem is used as supplied,
  never redrawn or simplified.

## Roadmap (summary)

1. **Phase 0 (in progress)** — verify the corpus: INP files for Qist Awwal
   and Khatm-e-Nabuwwat, PDF of Qist Chaharum, and proofreading of every verse.
2. **Phase 1** — reader MVP hardening, release signing, Play Store listing.
3. **Phase 2** — admin CMS (Maqbool list, cover uploads, biography editing),
   Supabase sync, audio.

## Licence and fonts

- App code in this repository is the author's project; no licence file is
  included yet — do not redistribute the app or its corpus without the
  author's permission.
- **Nafees Nastaleeq** is bundled under its permissive licence.
  **Jameel Noori Nastaleeq is NOT bundled** (personal-use-only, licence
  contested) — do not add it without written permission.
- The Idara Sirat-e-Mustaqeem emblem is used with the author's / Idara's
  permission for this app.

## Credits

- Author: Dr Muhammad Ashraf Asif Jalali Sahib
- Sources: Mufti Muhammad Ibrahim Jalali Sahib (Idara Sirat-e-Mustaqeem)
- Developer: Muhammad Talha Bin Fareed
