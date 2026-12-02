# Diwan-e-Asif — Developer Handoff (v0.2.1+3, debug)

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
- `test/` — 32 tests (`flutter test`, all passing at handoff), including
  7 Supabase tests (`test/supabase_config_test.dart`).
- `lib/config/supabase_config.dart` — Supabase project URL + publishable
  (anon) key ONLY. `lib/services/supabase_service.dart` — connection-only
  wiring: init with an 8 s cap (never throws), `GET /auth/v1/health`
  check with a 5 s cap, status shown in Settings. See "Supabase" below.
- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/` — standard
  `flutter create` scaffolding. Package: `com.talhagohar.diwaneasif`.
- Design docs (not in this zip): `~/workspace/diwan-e-asif/design/`
  — v6 master design (`07-v6-master-design.md`, authoritative on structure)
  and v7 lib-reference design (`08-v7-lib-reference-design.md`).

## Build and run

```sh
flutter pub get
flutter analyze        # clean at handoff
flutter test           # 32/32 passing at handoff
flutter build apk --debug
```

Sandbox notes (if you build in the same sandbox): `JAVA_HOME=/home/hatch/.jdk21`,
`GRADLE_USER_HOME=/home/hatch/.gradle`,
`JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true`. Debug APK at handoff:
see "Supabase" section below for the v0.2.1 build record (previous v0.2.0
APK: 165,307,747 B, SHA-256
`09fddefed9ff66c60405d76b8d459d6af35674804031fd307eecd723c5a930e8`,
versionCode 2, versionName 0.2.0, aapt-verified).

## Supabase — connection-only wiring (v0.2.1+3)

- Project: `mwwunkplseukvnwnnchr` —
  `https://mwwunkplseukvnwnnchr.supabase.co` (project "Diwan e Asif").
  Publishable key verified working 2026-12-02 (GET /auth/v1/health → 200).
- Packages: `supabase_flutter` 2.18.3 + `http` (health check only).
- `lib/config/supabase_config.dart` holds ONLY the URL and the publishable
  key. The secret / service_role key is NEVER in this repo, the app, any
  test, or any log. A test enforces this: it reads the key from the config
  file at runtime and asserts no other `.dart` file under `lib/` contains
  it, and that no file under `lib/` or `test/` contains the secret-key
  material. NOTE: the stored secret-key connector value was invalid at
  setup time (401 "Invalid API key" on both keys; the user is re-entering
  it separately) — do not touch the secret key from here.
- `SupabaseService.init()` (called from `AppState.init()`, i.e. from
  main.dart's startup path) initialises the client with an 8 s cap and
  runs one health check (5 s cap). It NEVER throws: offline, the app
  starts exactly as before, fully offline from its bundled catalogue.
- Settings has a "سپابیس" row showing منسلک / آف لائن — دوبارہ کوشش کی جائے
  گی / ترتیب نہیں دی گئی; tapping it re-runs the health check.
- Test note: supabase_flutter subscribes to the app_links deep-link
  stream on init, and SharedPreferences is used for auth storage — both
  need platform-channel mocks in tests
  (`test/supabase_test_mocks.dart`), otherwise widget tests fail with a
  MissingPluginException from the services library.
- NOT done: no tables, no migrations, no catalogue sync, no auth, no
  storage. The 12-table schema in `~/workspace/diwan-e-asif/04-database-schema.md`
  is still unapplied; schema changes go through the Supabase dashboard
  SQL editor (the service_role key cannot run DDL).
- Debug APK at handoff (v0.2.1+3): 167,935,392 B, SHA-256
  `da670638050efc39086234a8d0fdbd8894c38a7ced3e8bd6d065e2513c8b8d64`,
  versionCode 3, versionName 0.2.1, aapt-verified (MainActivity,
  INTERNET permission, catalogue + logo inside). Build note: the first
  build failed on duplicate `androidx.activity` classes
  (activity-ktx 1.8.1 vs activity 1.9.0); fixed by forcing
  `androidx.activity:activity-ktx:1.9.0` in
  `android/app/build.gradle.kts` — see the comment there.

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

Supabase tables / sync / auth (connection-only wiring for now), audio
(future phase), admin CMS (Maqbool card currently falls back to the most
recent eligible Kalam), author photo (emblem used instead; monogram is the
fallback), Library/Downloads tabs, bookmarks / continue-reading.

## Known notes

- `share_plus` applies the Kotlin Gradle Plugin; a future Flutter version will
  require the built-in-Kotlin variant — upgrade `share_plus` before a release
  build. Not a debug blocker.
- At 36dp in the AppBar the emblem is small: dome + globe are recognisable,
  the banner calligraphy is not legible at that size. That is the accepted
  compromise (full emblem, never redrawn or simplified).
- No keystore, no `.env`, no secret credentials in this project. The only
  credential present is the Supabase publishable (anon) key in
  `lib/config/supabase_config.dart`, which is public by design. Debug-signed only.
