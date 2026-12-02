-- ============================================================================
-- Diwan-e-Asif — 001_schema.sql
-- Supabase project: mwwunkplseukvnwnnchr
--
-- Creates the corpus-only schema (authors, qists, kalam, kalam_verses),
-- the Urdu search normaliser + triggers, RLS policies and GRANTs.
--
-- Run FIRST in the Supabase dashboard SQL editor, then
-- 002_seed_catalogue.sql, then 003_seed_verses.sql (see supabase/README.md).
--
-- Scope: corpus tables ONLY. Deliberately NOT created here (see README):
-- categories/tags, audio_recordings, source_editions, featured_items,
-- kalam_covers, admin_users, audit_log, analytics_events, cloud library
-- tables, search_vector / pg_trgm. The v1 app is text-first and offline;
-- those tables belong to later phases and need their own decisions.
--
-- No extensions are required: IDs are uuid (gen_random_uuid() is built-in)
-- and seed UUIDs are deterministic uuid5 values computed by the generator
-- (tools/generate_supabase_seed.py) and emitted as literals, so no
-- uuid-ossp / pgcrypto extension is needed.
--
-- RLS DEVIATION (documented, deliberate): 04-database-schema.md §3 admits
-- anon reads only where verification_status = 'published'. The ENTIRE
-- current corpus is 'in_review', so a published-only policy would return
-- zero rows and the app would load nothing. The policies below therefore
-- admit verification_status IN ('in_review', 'verified', 'published') for
-- kalam, and for kalam_verses admit rows whose kalam has such a status.
-- 'draft' / 'rejected' / 'withdrawn' stay hidden. When the corpus is
-- verified and rows move to 'published', the policy can be tightened back
-- to published-only without any app change.
--
-- Normalisation: public.normalize_urdu() mirrors lib/core/normalize_urdu.dart
-- (same letter maps, same stripped ranges) PLUS digit normalisation per
-- schema §5.2 (Arabic-Indic / Urdu digits -> 0-9), which the Dart version
-- does not do. Punctuation is NOT stripped, to stay identical to Dart.
-- Display columns (title_ur, misra1, misra2) are NEVER normalised; only
-- the *_search columns are. The triggers below recompute *_search on every
-- INSERT/UPDATE, so a hand-edited title can never desync from its search
-- column. The seed files also carry precomputed *_search values (computed
-- in Python by the same map) so a bulk load is exact even before triggers.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.authors (
  id uuid PRIMARY KEY,
  name_ur text NOT NULL,
  name_en text,
  takhallus text,
  bio_ur text,
  bio_en text,
  birth_date date,
  birth_place_ur text,
  photo_storage_path text,
  website_url text,
  youtube_handle text,
  contact_email text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.qists (
  id uuid PRIMARY KEY,
  slug text UNIQUE NOT NULL,
  title_ur text NOT NULL,
  theme_ur text,
  state text NOT NULL DEFAULT 'in_review',
  kalam_count int,
  locked boolean NOT NULL DEFAULT false,
  compiler text,
  sort_order int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.kalam (
  id uuid PRIMARY KEY,
  slug text UNIQUE NOT NULL,
  qist_id uuid NOT NULL REFERENCES public.qists (id),
  author_id uuid NOT NULL DEFAULT '00000000-0000-0000-0000-000000000001'
    REFERENCES public.authors (id),
  title_ur text NOT NULL,
  title_search text NOT NULL,
  language text NOT NULL DEFAULT 'ur',
  occasion_note text,
  note text,
  source_book text,
  source_silsila text,
  verification_status text NOT NULL DEFAULT 'in_review'
    CHECK (verification_status IN
      ('draft', 'in_review', 'verified', 'published', 'rejected', 'withdrawn')),
  is_incomplete boolean NOT NULL DEFAULT false,
  title_uncertain boolean NOT NULL DEFAULT false,
  opening_verse text,
  published_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.kalam_verses (
  id uuid PRIMARY KEY,
  kalam_id uuid NOT NULL REFERENCES public.kalam (id) ON DELETE CASCADE,
  sher_order int NOT NULL,
  band int,
  misra1 text NOT NULL,
  misra2 text,
  misra1_search text NOT NULL,
  misra2_search text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (kalam_id, sher_order)
);

-- ---------------------------------------------------------------------------
-- Indexes
-- (slug uniqueness and (kalam_id, sher_order) uniqueness are enforced by the
-- UNIQUE constraints above, which create their own indexes.)
-- ---------------------------------------------------------------------------

CREATE INDEX IF NOT EXISTS kalam_qist_id_idx
  ON public.kalam (qist_id);
CREATE INDEX IF NOT EXISTS kalam_verification_status_idx
  ON public.kalam (verification_status);
CREATE INDEX IF NOT EXISTS kalam_verses_kalam_order_idx
  ON public.kalam_verses (kalam_id, sher_order);

-- ---------------------------------------------------------------------------
-- normalize_urdu(text) — schema §5.2, mirroring lib/core/normalize_urdu.dart
--
-- Maps (codepoints listed so the function can be audited without rendering):
--   U+064A, U+06D2, U+0649, U+06D3  -> U+06CC (yeh forms -> Urdu yeh)
--   U+0643                          -> U+06A9 (Arabic kaf -> Urdu kaf)
--   U+06BE, U+0629, U+06C3          -> U+06C1 (heh forms -> gol heh)
--   U+0622, U+0623, U+0625, U+0671  -> U+0627 (alef forms -> bare alef)
--   U+0624                          -> U+0648 (waw-hamza -> waw)
--   U+0626                          -> U+06CC (yeh-hamza -> yeh; search-only
--                                      trade-off, display text untouched)
-- Strips: diacritics U+064B-U+065F (Dart range; a superset of the schema's
--   U+064B-U+0652), superscript alef U+0670, tatweel U+0640,
--   ZWNJ U+200C, ZWJ U+200D, BOM U+FEFF.
-- Digits: Arabic-Indic U+0660-U+0669 and Urdu U+06F0-U+06F9 -> 0-9
--   (schema §5.2; the Dart normaliser does not do this — the Postgres
--   function is the reference for server-side search).
-- Whitespace: collapsed to single spaces, trimmed.
-- Punctuation is NOT stripped, matching the Dart normaliser.
-- Returns NULL for NULL input. IMMUTABLE so it can be used in indexes.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.normalize_urdu(p_input text)
RETURNS text
LANGUAGE plpgsql
IMMUTABLE
AS $func$
DECLARE
  v text;
BEGIN
  IF p_input IS NULL THEN
    RETURN NULL;
  END IF;
  v := p_input;
  -- Strip diacritics / tatweel / zero-width chars (see header for ranges).
  v := regexp_replace(
    v,
    '[' || chr(1611) || '-' || chr(1631)   -- U+064B-U+065F diacritics
      || chr(1648)                          -- U+0670 superscript alef
      || chr(1600)                          -- U+0640 tatweel
      || chr(8204) || chr(8205)             -- U+200C ZWNJ, U+200D ZWJ
      || chr(65279)                         -- U+FEFF BOM
      || ']',
    '', 'g');
  -- Letter-form mapping (translate() is positional: nth source -> nth target).
  v := translate(
    v,
    chr(1610) || chr(1746) || chr(1609) || chr(1747)  -- U+064A U+06D2 U+0649 U+06D3
    || chr(1603)                                       -- U+0643
    || chr(1726) || chr(1577) || chr(1731)             -- U+06BE U+0629 U+06C3
    || chr(1570) || chr(1571) || chr(1573) || chr(1649) -- U+0622 U+0623 U+0625 U+0671
    || chr(1572)                                       -- U+0624
    || chr(1574),                                      -- U+0626
    chr(1740) || chr(1740) || chr(1740) || chr(1740)  -- -> U+06CC x4
    || chr(1705)                                       -- -> U+06A9
    || chr(1729) || chr(1729) || chr(1729)             -- -> U+06C1 x3
    || chr(1575) || chr(1575) || chr(1575) || chr(1575) -- -> U+0627 x4
    || chr(1608)                                       -- -> U+0648
    || chr(1740));                                     -- -> U+06CC
  -- Digit normalisation: U+0660-U+0669 and U+06F0-U+06F9 -> 0-9.
  v := translate(
    v,
    chr(1632) || chr(1633) || chr(1634) || chr(1635) || chr(1636)
    || chr(1637) || chr(1638) || chr(1639) || chr(1640) || chr(1641)
    || chr(1776) || chr(1777) || chr(1778) || chr(1779) || chr(1780)
    || chr(1781) || chr(1782) || chr(1783) || chr(1784) || chr(1785),
    '0123456789' || '0123456789');
  -- Collapse whitespace and trim.
  v := btrim(regexp_replace(v, '\s+', ' ', 'g'));
  RETURN v;
END;
$func$;

-- ---------------------------------------------------------------------------
-- Triggers: keep *_search columns in sync with the verbatim display columns,
-- and maintain updated_at. Display columns are never normalised.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.set_kalam_search()
RETURNS trigger
LANGUAGE plpgsql
AS $func$
BEGIN
  NEW.title_search := public.normalize_urdu(NEW.title_ur);
  RETURN NEW;
END;
$func$;

CREATE OR REPLACE FUNCTION public.set_kalam_verses_search()
RETURNS trigger
LANGUAGE plpgsql
AS $func$
BEGIN
  NEW.misra1_search := public.normalize_urdu(NEW.misra1);
  NEW.misra2_search := public.normalize_urdu(NEW.misra2);
  RETURN NEW;
END;
$func$;

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $func$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$func$;

DROP TRIGGER IF EXISTS trg_kalam_search ON public.kalam;
CREATE TRIGGER trg_kalam_search
  BEFORE INSERT OR UPDATE ON public.kalam
  FOR EACH ROW EXECUTE FUNCTION public.set_kalam_search();

DROP TRIGGER IF EXISTS trg_kalam_verses_search ON public.kalam_verses;
CREATE TRIGGER trg_kalam_verses_search
  BEFORE INSERT OR UPDATE ON public.kalam_verses
  FOR EACH ROW EXECUTE FUNCTION public.set_kalam_verses_search();

DROP TRIGGER IF EXISTS trg_authors_updated_at ON public.authors;
CREATE TRIGGER trg_authors_updated_at
  BEFORE UPDATE ON public.authors
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_qists_updated_at ON public.qists;
CREATE TRIGGER trg_qists_updated_at
  BEFORE UPDATE ON public.qists
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_kalam_updated_at ON public.kalam;
CREATE TRIGGER trg_kalam_updated_at
  BEFORE UPDATE ON public.kalam
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_kalam_verses_updated_at ON public.kalam_verses;
CREATE TRIGGER trg_kalam_verses_updated_at
  BEFORE UPDATE ON public.kalam_verses
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Row Level Security
-- anon / authenticated: SELECT only, and only rows the app may show.
-- No INSERT / UPDATE / DELETE policy exists for anon or authenticated on any
-- table, so all writes are denied at the RLS layer for those roles.
-- service_role bypasses RLS (admin / server-side writes only, never in-app).
-- ---------------------------------------------------------------------------

ALTER TABLE public.authors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kalam ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kalam_verses ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS authors_select ON public.authors;
CREATE POLICY authors_select ON public.authors
  FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS qists_select ON public.qists;
CREATE POLICY qists_select ON public.qists
  FOR SELECT TO anon, authenticated USING (true);

-- Deviation from 04 §3 (see header): in_review rows are readable because the
-- whole current corpus is in_review; draft / rejected / withdrawn stay hidden.
DROP POLICY IF EXISTS kalam_select ON public.kalam;
CREATE POLICY kalam_select ON public.kalam
  FOR SELECT TO anon, authenticated
  USING (verification_status IN ('in_review', 'verified', 'published'));

DROP POLICY IF EXISTS kalam_verses_select ON public.kalam_verses;
CREATE POLICY kalam_verses_select ON public.kalam_verses
  FOR SELECT TO anon, authenticated
  USING (EXISTS (
    SELECT 1 FROM public.kalam k
    WHERE k.id = kalam_verses.kalam_id
      AND k.verification_status IN ('in_review', 'verified', 'published')
  ));

-- ---------------------------------------------------------------------------
-- GRANTs (post-2026-10-30 rule: explicit GRANTs in the same migration, or
-- the Data API returns "permission denied". RLS above still enforces the
-- row rules; GRANTs alone open nothing.)
-- ---------------------------------------------------------------------------

GRANT SELECT ON public.authors TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.authors TO authenticated;
GRANT ALL ON public.authors TO service_role;

GRANT SELECT ON public.qists TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.qists TO authenticated;
GRANT ALL ON public.qists TO service_role;

GRANT SELECT ON public.kalam TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.kalam TO authenticated;
GRANT ALL ON public.kalam TO service_role;

GRANT SELECT ON public.kalam_verses TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.kalam_verses TO authenticated;
GRANT ALL ON public.kalam_verses TO service_role;
