# Diwan-e-Asif — Supabase (SQL files only)

The database for Diwan-e-Asif is delivered as SQL files in
`supabase/migrations/`. **Nothing has been applied to Supabase yet, and no
API call was made while producing these files** — the vault secret-key
connector currently returns HTTP 401, so no API-side verification was
possible. The data enters Supabase only when you run the SQL below in the
dashboard SQL editor. Until then the app keeps using its bundled
`assets/data/catalogue.json` and works exactly as before. No APK was built
as part of this work.

## Easier: one file, one run

`supabase/run-all-at-once.sql` is 001 + 002 + 003 concatenated in the same
order (byte-exact, verified). Paste that one file into the SQL Editor and
run it once — no need to run three files separately. If any part errors,
the tables from 001 are the usual cause: run 001 on its own first, then
002, then 003 (see below).

## Run this (in order)

Project: **mwwunkplseukvnwnnchr** — open it in the Supabase dashboard,
then **SQL Editor → New query**, and run each file in order, waiting for
each one to finish before the next:

1. `supabase/migrations/001_schema.sql` — tables, indexes, the
   `normalize_urdu()` function, search triggers, RLS policies, GRANTs.
   Run once. (Re-running it is safe: it uses `IF NOT EXISTS` /
   `DROP ... IF EXISTS` for the repeatable objects.)
2. `supabase/migrations/002_seed_catalogue.sql` — authors (1) + qists (4) +
   kalam (132). Idempotent: re-running updates the same rows.
3. `supabase/migrations/003_seed_verses.sql` — kalam_verses (910 shers).
   Idempotent: re-running updates the same rows.

Paste each file's full contents into the editor and press Run. The editor
reports success per file; if any file errors, stop and fix that file before
running the next one — 002 needs the tables from 001, and 003 needs the
kalam rows from 002 (foreign keys).

## What success looks like

Row counts after all three files:

| Table | Rows |
|---|---|
| authors | 1 |
| qists | 4 |
| kalam | 132 |
| kalam_verses | 910 |

## Verify with these queries (SQL Editor, after all three files)

```sql
SELECT (SELECT count(*) FROM public.authors) AS authors,
       (SELECT count(*) FROM public.qists) AS qists,
       (SELECT count(*) FROM public.kalam) AS kalam,
       (SELECT count(*) FROM public.kalam_verses) AS kalam_verses;
-- Expected: 1 | 4 | 132 | 910

SELECT slug, kalam_count, locked FROM public.qists ORDER BY sort_order;
-- Expected: qist-awwal 44, qist-dom 21, qist-chaharum NULL, khatm-e-nabuwwat 13;
-- locked is false for all four. Chaharum's count is deliberately NULL: its
-- 54 Kalam are transcribed from INP runs with no PDF to verify against, so
-- the app does not show a count for it.

SELECT count(*) FROM public.kalam WHERE verification_status = 'in_review';
-- Expected: 132 (the whole corpus is still in_review — see the RLS note).

SELECT count(*) FROM public.kalam_verses WHERE misra2 IS NULL;
-- Expected: 56 (single-misra shers).

SELECT slug FROM public.kalam WHERE is_incomplete ORDER BY slug;
-- Expected: chaharum-30, chaharum-34, chaharum-50.

SELECT slug FROM public.kalam WHERE slug IN ('chaharum-20', 'khatm-04');
-- Expected: both rows — La Nabi Ba'di is kept as TWO editions (real lexical
-- variants), never merged.

SELECT slug FROM public.kalam WHERE title_ur = 'منقبت سیدنا امام حسین';
-- Expected: awwal-08 and awwal-16 (the duplicate title kept twice).
```

Spot-check search normalisation (the trigger recomputes `*_search` from the
verbatim columns, so these must match what the seed files carry):

```sql
SELECT title_ur, title_search FROM public.kalam WHERE slug = 'dom-01';
SELECT normalize_urdu('پَاکِسْتَان'), normalize_urdu('ي ك ھ أ ؤ ئ ۱۲۳');
-- Expected: 'پاکستان' and 'ی ک ہ ا و ی 123'.
```

## RLS note — a documented deviation from 04-database-schema.md §3

The schema doc admits anon reads only where
`verification_status = 'published'`. The **entire** current corpus is
`in_review`, so a published-only policy would return zero rows and the app
would load nothing. The policies in `001_schema.sql` therefore admit
`verification_status IN ('in_review', 'verified', 'published')` for `kalam`,
and for `kalam_verses` admit rows whose kalam has such a status (via an
`EXISTS` subquery). `draft` / `rejected` / `withdrawn` stay hidden.
`qists` and `authors` are readable in full. There is **no** INSERT / UPDATE /
DELETE policy for `anon` or `authenticated` on any table — all writes are
denied for app roles; only `service_role` (server-side, never in the app)
can write. When rows are verified and move to `published`, the policy can be
tightened back to published-only without any app change.

## Deterministic UUIDs

Seed UUIDs are `uuid5` values computed by `tools/generate_supabase_seed.py`
with a fixed namespace, so re-running the seeds updates the same rows:

- qist: `uuid5(NAMESPACE_URL, 'https://diwan-e-asif/qist/<slug>')`
- kalam: `uuid5(NAMESPACE_URL, 'https://diwan-e-asif/kalam/<slug>')`
- verse: `uuid5(NAMESPACE_URL, 'https://diwan-e-asif/verse/<kalam-slug>:<order>')`

The author row keeps the fixed id `00000000-0000-0000-0000-000000000001`.
No `uuid-ossp` / `pgcrypto` extension is needed: the generator emits the
UUIDs as literals and `gen_random_uuid()` (built-in) covers any future
admin-created rows.

## Normalisation (search columns only)

`public.normalize_urdu()` in `001_schema.sql` mirrors
`lib/core/normalize_urdu.dart` (same letter maps, same stripped ranges) plus
digit normalisation per schema §5.2 (Arabic-Indic / Urdu digits → 0–9),
which the Dart version does not do. Punctuation is **not** stripped, to stay
identical to Dart. Display columns (`title_ur`, `misra1`, `misra2`) are
stored verbatim and are never normalised; only `*_search` columns are, and
`BEFORE INSERT/UPDATE` triggers recompute them from the verbatim columns.
The seed files carry precomputed `*_search` values from the same map in
Python, so a bulk load is exact even before the triggers exist.

## Regenerating the seeds

The seeds are generated from the bundled catalogue — never hand-edit them:

```sh
python3 tools/generate_supabase_seed.py   # rewrites 002 + 003, asserts counts
python3 tools/verify_supabase_seed.py    # parses the SQL back, checks every row
```

The generator asserts 4 qists, 132 Kalam, 910 shers, no duplicate ids/slugs,
1-based gapless sher order, and fails loudly on any mismatch. The verifier
checks every row, every verse verbatim, every flag, both La Nabi editions,
the duplicate Awwal title, and the NULL chaharum count — and exits non-zero
on any mismatch. (Both scripts live under `tools/` as working files; they
are not part of the committed `supabase/` delivery.)

## What is deliberately NOT in this schema (and why)

- **categories / tags / kalam_tags** — the v1 app browses by qist, not by
  the brief's 7 categories; no tag vocabulary exists yet (schema §2.5 says
  do not pre-invent one).
- **audio_recordings** — v1 is text-first; no audio files or rights exist
  yet (audio is Phase 2, and a YouTube link is never an audio source).
- **source_editions** — reprints are not modelled until a Kalam is actually
  found in a second edition; the two La Nabi editions are separate `kalam`
  rows with cross-reference notes instead (a deliberate exception, because
  their readings genuinely differ).
- **featured_items / kalam_covers** — no featured selection or cover art has
  been supplied; Home falls back to the most recent Kalam.
- **admin_users / audit_log** — no admin panel exists yet; admin writes go
  through `service_role` in the dashboard only.
- **analytics_events, cloud library tables** (`user_favourites` etc.) —
  Phase 3, gated on decisions D4/D8; v1 favourites/downloads live in local
  SQLite only.
- **`search_vector` / `pg_trgm`** — deferred: the `*_search` columns support
  the app's offline search as-is; full-text/trigram indexes can be added
  later without changing the data.

Two corpus facts the schema accommodates rather than "fixes":
`source_book` is nullable because all 13 Khatm-e-Nabuwwat rows have no book
attribution in the catalogue (their source is the Khatm PDF; the compiler,
Ibn Abdul Ghani Jalali, is recorded on the qist row). `kalam_count` on
qist-chaharum is NULL by design (see the verify query above).
