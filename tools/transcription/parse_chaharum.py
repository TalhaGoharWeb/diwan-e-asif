#!/usr/bin/env python3
"""Transcribe Qist Chaharum (Milad / Yaad-e-Harmain / Aasar-e-Rasool) from the
INP 01 raw runs into chaharum.json (same Kalam schema as the catalogue).

SOURCES (nothing invented):
- Runs: ~/workspace/diwan-e-asif/source/kanz-ul-ulama/extracted/01-qist-04-runs-raw.txt
  (1,128 runs decoded from 01.inp, InPage 3, UTF-16LE; raw, unedited)
- Method: ~/workspace/diwan-e-asif/source/kanz-ul-ulama/INP-AUDIT-01-03.md
  (file 01 = Qist Chaharum, ~54 Kalam, 2 source-incomplete Kalam, silsila 12)
- Parsing pattern: ~/workspace/diwan-e-asif-app/tools/parse_catalogue.py
  (band markers are digit-only runs; shers pair consecutive lines within a
  band; odd leftover line = single-misra sher; occasion notes are runs
  before/after a title naming a dated conference)
- Cross-duplicate: ~/workspace/diwan-e-asif/source/kanz-ul-ulama/
  PDF-VERIFICATION.md section 6.3 (La Nabi Ba'di also a full 5-band Kalam
  in the Khatm-e-Nabuwwat PDF).

PARSING RULES (mechanical, documented; every judgement is logged in
chaharum-notes.md):
- Runs are 0-based list positions in the raw file (NOT the stream byte
  offsets printed in square brackets in that file).
- Kalam boundaries are set by title runs and the '٭٭٭٭٭' (5-star) /
  '٭٭٭٭' (4-star) separator runs. Some separator blocks hold 2-5 Kalam
  with no separator between them; those are split on title runs.
- Where a Kalam has no separate title run, its first line is the title
  and the line stays in the body (same convention as parse_catalogue.py
  for Dom Kalam 9).
- A single misra split across consecutive runs by a formatting/font
  change is rejoined with a single space (the audit: "joining runs in
  byte order reconstructs the text"). Each such join is listed in
  JOINS below and in chaharum-notes.md. Nothing is reordered.
- Digit-only runs inside a body that match a footnote number in the
  leading footnote block (runs 0-65, stored BEFORE the main text) are
  footnote markers, not verse lines: they are dropped from the verse
  text. The footnote text they point to is re-attached as the Kalam's
  note / occasionNote where it is clearly that Kalam's prose note
  (see FN_NOTES below); other footnote texts are only logged in
  chaharum-notes.md, never silently attached.
- Footnote texts in the leading block systematically start with "۔  "
  (a full stop + spaces) — a block artifact, not part of the sentence.
  fn_text() strips that leading dot before use; the sentence itself is
  copied verbatim.
- Band markers ('01'..'05') start a new band; shers pair consecutive
  lines WITHIN a band (or within the whole Kalam when unbanded).
- Verse text is copied VERBATIM from the runs (no spelling fixes).
- Verification status for all 54 Kalam is 'in_review': no PDF exists
  for Qist Chaharum, so verse-by-verse proofreading against rendered
  pages is still open. The count 54 is a transcription count, not a
  verified count (see chaharum-notes.md).
"""
import json
import re
from pathlib import Path

RUNS = Path.home() / "workspace/diwan-e-asif/source/kanz-ul-ulama/extracted/01-qist-04-runs-raw.txt"
OUT = Path(__file__).resolve().parent / "chaharum.json"

# (title_run, body_start, body_end, occasion_range, note_range, drops,
#  joins, bands, is_incomplete, silsila, extra_consumed, fn_note)
# - title_run: run holding the title; None means title = first body line
#   (the line stays in the body). body ranges are inclusive.
# - occasion_range / note_range: (start, end) inclusive run ranges joined
#   with a single space; None when absent.
# - drops: footnote-marker runs inside the body range, skipped.
# - joins: [(a, b)] inclusive ranges of consecutive runs forming ONE
#   misra (footnote markers inside a join range are skipped).
# - bands: {marker_run: band_number} for digit-only band markers.
# - extra_consumed: runs belonging to this Kalam outside title/body/note
#   ranges (e.g. the silsila colophon, a dropped marker after the title,
#   a second heading line) — used only for the coverage assertion.
# - fn_note: (start, end) range in the LEADING footnote block (runs 0-65)
#   whose text becomes this Kalam's "note" (leading "۔" stripped).
SPEC = [
    # title, body, occasion, note, drops, joins, bands, incomplete, silsila, extra, fn_note
    (114, 116, 119, None, (115, 115), set(), [], {}, False, None, [], None),          # 01 درود و سلام
    (121, 122, 125, None, None, set(), [], {}, False, None, [], None),                 # 02 مقامِ مصطفیٰ کریم ﷺ
    (127, 128, 133, None, None, set(), [], {}, False, None, [], None),                 # 03 صاحبِ شفاعتِ کبریٰ ﷺ
    (135, 136, 143, None, None, set(), [], {}, False, None, [], None),                 # 04 روزِ محشر کی عنایات
    (145, 146, 155, None, None, set(), [], {}, False, None, [], None),                 # 05 علومِ مصطفی ﷺ
    (156, 157, 166, None, None, set(), [], {}, False, None, [], None),                 # 06 جشن میلاد النبی ﷺ
    (168, 169, 181, None, None, set(), [(170, 171)], {}, False, None, [], None),       # 07 شب میلاد النبی ﷺ
    (183, 184, 195, None, None, set(), [], {}, False, None, [], None),                 # 08 کیفیاتِ محفلِ میلاد
    (196, 197, 216, None, None, set(), [], {}, False, None, [], None),                 # 09 سرورِ کائنات ﷺ کی ضیاء باریاں
    (218, 219, 231, None, None, set(), [(229, 230)], {}, False, None, [], None),       # 10 ذکرِ میلاد
    (233, 235, 256, (234, 234), None, set(), [(242, 244)], {}, False, "سلسلہ 12", [257, 258], None),  # 11 جیل، جلالی اور عید
    (260, 265, 284, (261, 264), None, set(), [(277, 279)], {}, False, None, [], None), # 12 بعد از خدا میں سب سے معظم کہوں تجھے
    (285, 288, 301, None, (286, 287), set(), [], {}, False, None, [], None),           # 13 لبیک یا رسول ﷺ
    (302, 303, 306, None, None, set(), [], {}, False, None, [], None),                 # 14 پیغام جلالیؔ
    (307, 308, 323, None, None, set(), [], {}, False, None, [], None),                 # 15 نظامِ مصطفی ﷺ
    (325, 326, 353, None, None, set(), [(346, 348)], {}, False, None, [], None),       # 16 زاغوں نے بلبل کی بولی چرا لی
    (355, 357, 374, (356, 356), None, set(), [], {}, False, None, [], None),           # 17 میرا ہے سب کچھ آپ پہ قربان یا رسول ﷺ
    (376, 380, 397, None, (377, 379), {396}, [(395, 397)], {}, False, None, [], None), # 18 ریاض الجنۃ میں لکھا گیا کلام
    (399, 401, 423, (400, 400), None, {414, 418, 421}, [(413, 415), (417, 419)], {}, False, None, [], (8, 9)),  # 19 آستاں پہ چند لمحے (FN 5142)
    (425, 427, 451, (426, 426), None, set(), [], {427: 1, 432: 2, 437: 3, 442: 4, 447: 5}, False, None, [], None),  # 20 لَا نَبِیَّ بَعْدِیْ
    (452, 454, 480, (453, 453), None, {463}, [(462, 464), (479, 480)], {}, False, None, [], (6, 6)),  # 21 عروجِ زندگانی (FN 5245)
    (481, 482, 505, None, None, {487, 495}, [(486, 488), (489, 491), (494, 496), (503, 505)], {}, False, None, [], (63, 63)),  # 22 جَآؤُوكَ (FN 4510)
    (506, 508, 528, (507, 507), None, set(), [(526, 527)], {}, False, None, [], None), # 23 کعبے کا کعبہ ﷺ
    (529, 530, 537, None, None, set(), [], {}, False, None, [], None),                 # 24 مدینہ سے واپسی
    (539, 540, 551, None, None, set(), [], {}, False, None, [], None),                 # 25 طیبہ دارُ الشِفاء
    (552, 554, 573, (553, 553), None, {564}, [(563, 565), (568, 570)], {}, False, None, [], (55, 56)),  # 26 قربِ مکانی (FN 4566)
    (575, 576, 592, None, None, set(), [(590, 591)], {}, False, None, [], None),       # 27 فیضِ مدینہ
    (593, 594, 613, None, None, set(), [], {}, False, None, [], None),                 # 28 روضے کی جالی
    (615, 616, 631, None, None, set(), [], {}, False, None, [], None),                 # 29 اصحاب و عترت رضی اللہ عنہم کی وفائیں
    (None, 634, 635, None, (633, 633), set(), [], {}, True, None, [], None),           # 30 untitled incomplete #1 (title = first line)
    (637, 638, 651, None, None, set(), [], {}, False, None, [], None),                 # 31 قسمت جگانے کا مہینہ
    (653, 654, 683, None, None, set(), [], {}, False, None, [], None),                 # 32 میں نے طیبہ کی خاک چھانی ہے
    (685, 687, 701, (686, 686), None, set(), [(699, 700)], {}, False, None, [], None), # 33 ہرا گنبد ہے نظروں میں
    (None, 704, 705, (706, 706), (703, 703), set(), [], {}, True, None, [], None),     # 34 untitled incomplete #2 (title = first line)
    (708, 709, 722, None, None, set(), [], {}, False, None, [], None),                 # 35 یادِ طیبہ
    (724, 726, 739, (725, 725), None, set(), [], {}, False, None, [], None),           # 36 مقامِ گنبِد خضریٰ
    (741, 743, 758, (742, 742), None, set(), [], {}, False, None, [], None),           # 37 تمنائے مدینہ
    (760, 761, 784, None, None, set(), [], {}, False, None, [], None),                 # 38 گلشنِ طیبہ
    (786, 788, 805, (787, 787), None, set(), [], {}, False, None, [], None),           # 39 مدینے کا سفر
    (807, 808, 839, None, None, set(), [(826, 828)], {}, False, None, [], None),       # 40 مناظرِ حج
    (841, 842, 863, None, None, set(), [], {}, False, None, [], None),                 # 41 سفرِ حرمین شریفین
    (865, 866, 879, None, None, set(), [], {}, False, None, [], None),                 # 42 طیبہ کی بہاریں
    (881, 882, 895, None, None, set(), [], {}, False, None, [], None),                 # 43 دیدارِ مدینۃ الرسول ﷺ
    (897, 898, 916, None, None, set(), [(910, 911)], {}, False, None, [], None),       # 44 صحابہ کرام رضی اللہ تعالیٰ عنہم
    (918, 919, 932, None, None, set(), [], {}, False, None, [], None),                 # 45 سنہری جالیاں
    (934, 935, 947, None, None, set(), [(946, 947)], {}, False, None, [], None),       # 46 غارِ ثور
    (949, 950, 977, None, None, set(), [], {}, False, None, [], None),                 # 47 غارِ حراء
    (979, 981, 998, (980, 980), None, set(), [], {}, False, None, [], None),           # 48 آشنائے مدینہ
    (1000, 1001, 1020, None, None, set(), [], {}, False, None, [], None),              # 49 دعائے مسلم
    (1023, 1025, 1037, None, (1022, 1022), set(), [(1033, 1035), (1036, 1037)], {}, True, None, [1024], None),  # 50 سبز گنبد (3rd incomplete; 1024 = 2nd heading line)
    (1039, 1040, 1063, None, None, set(), [(1042, 1044)], {}, False, None, [], None),  # 51 نبی ﷺ کے شہر میں آنا، مبارک ہو
    (1065, 1066, 1075, None, None, set(), [], {}, False, None, [], None),              # 52 فراقِ طیبہ
    (1077, 1078, 1095, None, None, set(), [], {}, False, None, [], None),              # 53 دسواں حج
    (1097, 1099, 1127, None, None, {1098}, [(1099, 1101), (1103, 1107), (1108, 1109), (1111, 1112), (1114, 1117), (1118, 1119), (1120, 1121), (1125, 1127)], {}, False, None, [1098], None),  # 54 فراقِ مدینہ منورہ (FN 5308 = occasionNote via FN_OCCASION)
]

# Kalam 54's occasion note comes from the footnote block, not the body.
FN_OCCASION = {54: (3, 4)}  # FN 5308


def load_runs():
    runs = []
    for ln in RUNS.read_text(encoding="utf-8").splitlines():
        m = re.match(r"\[(\d+)\] (.*)$", ln)
        if m:
            runs.append(m.group(2))
    return runs


def join_runs(runs, start, end):
    return " ".join(runs[i] for i in range(start, end + 1))


def fn_text(runs, start, end):
    """Join footnote-block runs; strip the leading '۔' block artifact."""
    text = join_runs(runs, start, end)
    text = re.sub(r"^۔\s*", "", text)
    return text


def parse_kalam(runs, title_run, start, end, drops, joins, bands):
    """Build shers: join split misras, honour band markers, pair lines."""
    join_map = {}
    for (a, b) in joins:
        for i in range(a, b + 1):
            join_map[i] = (a, b)
    misras = []  # (band, text)
    band = None
    i = start
    while i <= end:
        if i in bands:
            band = bands[i]
            i += 1
            continue
        if i in drops:
            i += 1
            continue
        if i in join_map:
            a, b = join_map[i]
            parts = [runs[j] for j in range(a, b + 1) if j not in drops]
            misras.append((band, " ".join(parts)))
            i = b + 1
            continue
        misras.append((band, runs[i]))
        i += 1
    shers = []
    pending = []
    cur_band = None
    order = 0

    def flush():
        nonlocal order
        for j in range(0, len(pending), 2):
            order += 1
            shers.append({
                "order": order,
                "band": cur_band,
                "misra1": pending[j],
                "misra2": pending[j + 1] if j + 1 < len(pending) else None,
            })
        pending.clear()

    for (b, text) in misras:
        if b != cur_band:
            flush()
            cur_band = b
        pending.append(text)
    flush()
    return shers


def main():
    runs = load_runs()
    assert len(runs) == 1128, f"expected 1128 runs, got {len(runs)}"

    # Separators (5-star and 4-star) where expected.
    for i in (120, 126, 134, 144, 167, 182, 217, 232, 259, 324, 354, 375,
              398, 424, 538, 574, 614, 632, 636, 652, 684, 702, 707, 723,
              740, 759, 785, 806, 840, 864, 880, 896, 917, 933, 948, 978,
              999, 1021, 1038, 1064, 1076, 1096):
        assert "٭" in runs[i], f"run {i} should be separator, got {runs[i]!r}"

    # Coverage: every run 114..1127 belongs to exactly one Kalam element
    # (title / body / occasion / note / extra) or is a separator.
    covered = {}
    for n, spec in enumerate(SPEC, 1):
        (t, bs, be, occ, note, drops, joins, bands, inc, sil, extra, fn) = spec
        elems = []
        if t is not None:
            elems.append(t)
        elems += list(range(bs, be + 1))
        if occ:
            elems += list(range(occ[0], occ[1] + 1))
        if note:
            elems += list(range(note[0], note[1] + 1))
        elems += list(extra)
        for i in elems:
            assert i not in covered, f"run {i} claimed by Kalam {covered[i]} and {n}"
            covered[i] = n
    for i in range(114, 1128):
        if "٭" in runs[i]:
            continue
        assert i in covered, f"run {i} ({runs[i]!r}) not assigned to any Kalam"

    kalam_list = []
    total_shers = 0
    single_misra = 0
    for n, spec in enumerate(SPEC, 1):
        (t, bs, be, occ, note, drops, joins, bands, inc, sil, extra, fn) = spec
        title = runs[t] if t is not None else runs[bs]
        shers = parse_kalam(runs, t, bs, be, drops, joins, bands)
        assert shers, f"Kalam {n} has no shers"
        total_shers += len(shers)
        single_misra += sum(1 for s in shers if s["misra2"] is None)
        if n in FN_OCCASION:
            occasion = fn_text(runs, *FN_OCCASION[n])
        elif occ:
            occasion = join_runs(runs, *occ)
        else:
            occasion = None
        if fn is not None:
            note_text = fn_text(runs, *fn)
        elif note:
            note_text = join_runs(runs, *note)
        else:
            note_text = None
        kalam_list.append({
            "id": f"chaharum-{n:02d}",
            "slug": f"chaharum-{n:02d}",
            "qist": "qist-chaharum",
            "title": title,
            "status": "in_review",
            "language": "ur",
            "occasionNote": occasion,
            "note": note_text,
            "sourceBook": "دیوان صدائے قفس",
            "sourceSilsila": sil,
            "isIncomplete": inc,
            "openingVerse": shers[0]["misra1"],
            "shers": shers,
        })
        print(f"chaharum-{n:02d} {title} — {len(shers)} shers, "
              f"bands={sorted({s['band'] for s in shers if s['band']}) or 'none'}"
              f"{' INCOMPLETE' if inc else ''}"
              f"{' silsila ' + sil if sil else ''}")

    assert len(kalam_list) == 54, len(kalam_list)
    print(f"\nKalam: {len(kalam_list)}, shers total: {total_shers}, "
          f"single-misra shers: {single_misra}")
    print(f"Incomplete: {[k['id'] for k in kalam_list if k['isIncomplete']]}")
    print(f"Single-misra shers (must be 0): {single_misra}")
    assert single_misra == 0, "unexpected single-misra sher — recheck joins"

    OUT.write_text(json.dumps(kalam_list, ensure_ascii=False, indent=2),
                   encoding="utf-8")
    print(f"WROTE {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
