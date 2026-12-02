# Diwan-e-Asif — Developer Handoff (v0.1.0+1, debug)

A Flutter app (offline-first Urdu literary library) featuring ONLY the Naats/Kalam of
Dr Muhammad Ashraf Asif Jalali Sahib. Built 2026-12-02. This is a **debug build**,
not a release.

## What is inside

- `lib/` — original app code (no copied code from any reference project):
  `main.dart`, `core/`, `data/`, `screens/` (Home, Kalam list, Reader, Search,
  Favourites, About Author, Settings), `widgets/`.
- `assets/data/catalogue.json` — the bundled catalogue (see Data below).
  `assets/data/README.md` — catalogue notes. `tools/parse_catalogue.py` — the
  script that built the catalogue from the source extraction.
- `assets/fonts/` — Nafees Nastaleeq (bundled default) + Noto Nastaliq Urdu
  (fallback). **Jameel Noori Nastaleeq is NOT bundled** (personal-use-only,
  licence contested) — do not add it without written permission.
- `test/` — 21 tests (`flutter test`, all passing at handoff).
- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/` — standard
  `flutter create` scaffolding. Package: `com.talhagohar.diwaneasif`.
- Design docs (not in this zip): `~/workspace/diwan-e-asif/design/`
  — v6 master design (`07-v6-master-design.md`, authoritative on structure)
  and v7 lib-reference design (`08-v7-lib-reference-design.md`).

## Build and run

```sh
flutter pub get
flutter analyze        # clean at handoff
flutter test           # 21/21 passing at handoff
flutter build apk --debug
```

Sandbox notes (if you build in the same sandbox): `JAVA_HOME=/home/hatch/.jdk21`,
`GRADLE_USER_HOME=/home/hatch/.gradle`,
`JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true`. Debug APK at handoff:
161,822,883 B, SHA-256
`e0f4b252cfe5ad12b1114b8808f154312f394ceabb323e4f01ca4643dc6e2ed7`.

## Data — verified corpus only

- Qist Dom Pakistan: **21 Kalam, 136 shers, full text**, each marked
  «تصدیق جاری ہے» (titles verified 21/21 against the source PDF;
  verse-by-verse proofreading still open). Source: InPage 3 files supplied by
  Mufti Muhammad Ibrahim Jalali Sahib (Idara Sirat-e-Mustaqeem IT head).
- **57 locked «جلد آ رہا ہے» titles** (44 Qist Awwal + 13 Khatm-e-Nabuwwat),
  titles only, no verse text.
- Qist Chaharum: locked qist row only — no count, no titles, no text.
- The two distinct "Qist 4" collections (Milad Chaharum vs Khatm-e-Nabuwwat)
  are kept separate and must never be merged.
- Never invent a Kalam, title, verse, or count. Two Kalam are incomplete in
  the source itself and must show «نامکمل کلام — بقیہ اشعار دستیاب نہیں».

## Deliberately NOT in this build

Supabase / any network call / secrets, audio (future phase), admin CMS
(Maqbool card currently falls back to the most recent eligible Kalam),
author photo (monogram only until permission is confirmed), Library/Downloads
tabs, bookmarks / continue-reading, Qist Awwal / Chaharum / Khatm verse text.

## Known notes

- `share_plus` applies the Kotlin Gradle Plugin; a future Flutter version will
  require the built-in-Kotlin variant — upgrade `share_plus` before a release
  build. Not a debug blocker.
- No keystore, no `.env`, no credentials in this project. Debug-signed only.
