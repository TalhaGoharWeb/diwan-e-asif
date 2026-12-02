#!/usr/bin/env python3
"""Parse the verified Qist Dom (Pakistan) Kalam from the INP 03 raw runs
into assets/data/catalogue.json for the Diwan-e-Asif debug build.

SOURCES (nothing invented):
- Runs: ~/workspace/diwan-e-asif/source/kanz-ul-ulama/extracted/03-qist-02-runs-raw.txt
  (396 runs decoded from 03.INP, InPage 3, UTF-16LE; raw, unedited)
- Titles + order: ~/workspace/diwan-e-asif/source/kanz-ul-ulama/PDF-VERIFICATION.md
  section 2 (21/21 titles verified against rendered 02.pdf, same order).
- Qist Awwal (44) + Khatm-e-Nabuwwat (13) titles: PDF-VERIFICATION.md sections 4/5
  (PDF-only; titles only, NO verse text).

PARSING RULES (mechanical, documented):
- Runs are in stream byte order, which for file 03 matches reading order
  (footnotes are not interleaved in this file's text store).
- Kalam boundaries are set by the verified title runs and the '٭٭٭٭٭'
  separator runs, cross-checked against the PDF title list (21 titles,
  same order). Where a Kalam has no separate title run, its first line is
  the title (per PDF-VERIFICATION: Kalam 9) and the line stays in the body.
- Occasion notes are runs immediately before a title that name a dated
  conference; they are joined with a single space and stored as
  occasionNote (provenance, never verse).
- Numbered band markers ('01'..'04') start a new band; shers are formed by
  pairing consecutive lines WITHIN a band (or within the whole Kalam when
  unbanded). An odd leftover line becomes a single-misra sher (misra2 null)
  — text is never reordered, split, or padded.
- Verse text is copied VERBATIM from the runs (no spelling fixes, no
  space-join repairs). The one exception: titles use the PDF-printed form
  where the run differs only in punctuation (e.g. missing '!' — the PDF
  is the printed ground truth for titles).
- Verification status for all 21 Dom Kalam is 'in_review' (تصدیق جاری ہے):
  titles are verified 21/21, verse-by-verse proofreading is still open.
- Qist Chaharum is NOT parsed here: its ~54 Kalam are extracted but
  unverified (no PDF) — it ships as a single locked qist row, no count,
  no titles, no text. The two source-incomplete Kalam live in that file,
  so no incomplete Kalam appears in this catalogue.
"""
import json
import re
import sys
from pathlib import Path

RUNS = Path.home() / "workspace/diwan-e-asif/source/kanz-ul-ulama/extracted/03-qist-02-runs-raw.txt"
OUT = Path(__file__).resolve().parent.parent / "assets/data/catalogue.json"

# (pdf_title, run-index of title-or-first-line, first run index of body,
#  last run index of body, occasion run range or None, note run range or None)
# Body runs are inclusive. Band markers are digit-only runs inside the body.
KALAM_SPEC = [
    # title, body_start, body_end, occasion, note
    ("پاکستان اور اہل سنت کا باہمی رشتہ", 59, 66, None, None),
    ("عالمگیر دعوتِ اسلام", 69, 84, None, None),
    ("سنی آفاقیت", 87, 97, None, None),
    ("قصیدۂ اہلِ سنت", 100, 118, None, None),
    ("ترانۂ پاکستان", 121, 180, None, None),
    ("صدائے نظامِ مصطفیٰ ﷺ", 186, 201, (182, 184), None),
    ("پاکستان زندہ باد", 208, 228, (203, 206), None),
    ("غلبۂ اہلِ سنت", 233, 242, (229, 231), None),
    ("چلو اس بیس کو پرچم اٹھانے اہلِ سنت کا", 247, 260, (244, 246), (262, 266)),
    ("چلو بنائیں دیار سنّی", 270, 311, (267, 268), None),
    ("جشن آزادی یا ادائے بربادی!", 314, 317, None, None),
    ("ہاں میں پاکستان ہوں!", 320, 323, None, None),
    ("ناقابلِ تسخیر پاکستان", 326, 329, None, None),
    ("دعائے پاکستان", 332, 335, None, None),
    ("پرچمِ پاکستان", 338, 341, None, None),
    ("14 اگست کے موقع پر پیغام", 344, 347, None, None),
    ("پاکستانیت!", 350, 353, None, None),
    ("پاکستان کا مطلب کیا؟؟؟", 356, 359, None, None),
    ("پاکستان وادیٔ عشق رسول ﷺ", 362, 366, None, None),
    ("نظریۂ پاکستان", 369, 372, None, None),
    ("صبحِ اُمید", 375, 392, None, None),
]

# Qist Awwal titles (PDF-VERIFICATION.md section 4, reading order).
# punjabi=True for the 7 Punjabi Kalam (#13, #36, #39, #40, #42, #43, #44).
# uncertain=True where the PDF has no printed title (first line used as title).
AWWAL_TITLES = [
    ("سیدہ فاطمہ الزہراء (مناقب سیدہ، طیبہ، طاہرہ، ذکیہ، عابدہ، زاہدہ، صالحہ، عفیفہ، پارسا)", False, False),
    ("فیضانِ بتول کانفرنس کے موقع پر لکھا گیا کلام", False, True),
    ("فضائلِ سیدہ فاطمہ الزہراء کانفرنس", False, False),
    ("ثنائے خاتونِ جنت", False, False),
    ("اٹھے ہیں سنی جیالے سیدہ کے نام پر", False, False),
    ("ایک حادثاتی تحریک کے نام", False, False),
    ("ناصر باغ کے خطابات کا خلاصہ", False, False),
    ("منقبت سیدنا امام حسین", False, False),
    ("نوجوانانِ اسلام کے نام پیغام", False, False),
    ("باطل پرستوں کو جواب!", False, False),
    ("نذرانۂ عقیدت در بارگاہ امام عالی مقام", False, False),
    ("مولا حسن و حسین", False, False),
    ("صدیق و عمر دی ہستی دے حبدار دا نام حسین اے", True, False),
    ("کیا وصف بیاں ہو حسین ابن علی کا", False, False),
    ("مودّت اہلِ بیت", False, False),
    ("منقبت سیدنا امام حسین", False, False),  # duplicate title, different Kalam (first line: احسان مانتا ہے زمانہ حسین کا)
    ("اسلام کی متاع کو بچایا حسین نے", False, False),
    ("قرابہ و صحابہ", False, False),
    ("میں ہوں حسینی بچپن سے", False, False),
    ("شرق و غرب میں بانٹ دو پیغامِ کربلا", False, False),
    ("ہمیں جینا، ہمیں مرنا سکھا گئے کربلا والے", False, False),
    ("میرے دماغ میں تو سمایا حسین ہے", False, False),
    ("حسینی فوج کا دنیا میں اک ادنیٰ سپاہی ہوں", False, True),
    ("رہتا ہے مجھ پہ آپ کا فیضان یا حسین", False, True),
    ("عاشقانِ مصطفیٰ ﷺ ہیں عاشقانِ اہلِ بیت", False, False),
    ("اہل سنت کا ہیں اجالا آل و اصحاب نبی ﷺ", False, False),
    ("یہ ہے دل آلِ نبی ﷺ کے نام پر", False, False),
    ("ہم آلِ نبی ﷺ کے متوالے حسنین کے مشن کے وارث", False, True),
    ("آل نبی ﷺ بھی پاک ہیں، اصحاب بھی عظیم", False, False),
    ("حبِّ آل و اصحاب", False, False),
    ("ہر دم ہمارا آلِ پیمبر کو ہو سلام", False, False),
    ("سید کا مقام", False, False),
    ("بات ختم!", False, False),
    ("ہر صحابی نبی جنتی جنتی", False, False),
    ("صلح کلی اہل حق کا بے گماں فریق ہے", False, True),
    ("فرض اے پیار سب آل و اصحاب دا", True, False),
    ("مسلک احمد رضا ہے مسلک عشق و ادب", False, True),
    ("اہل بیت و صحابہ … کے محب خطباء ہر تقریر میں یہ پیغام دیں!", False, False),
    ("سیداں دے اسے ہوئے شروع توں غلام آں", True, False),
    ("کمی نہیں سنّیاں وچ آل دے پیار دی", True, False),
    ("نبی ﷺ کی آل کے بغضی سے لازم ہے بغض رکھنا", False, False),
    ("دین پنجتن، میرا ایمان پنجتن", True, False),
    ("من دا اے شان جیہڑا مصطفیٰ ﷺ دی آل دی", True, False),
    ("صحابہ، تے قرابہ دے پیار دی کی شان ایں", True, False),
]

# Khatm-e-Nabuwwat titles (PDF-VERIFICATION.md section 5, reading order).
KHATM_TITLES = [
    ("میں جب ختم نبوت کا عقیدہ یاد کرتا ہوں", True),
    ("سوائے جس کے حاصل اصل ایمان ہو نہیں سکتا", True),
    ("ایمان کی سند", False),
    ("لَا نَبِیَّ بَعْدِیْ", False),
    ("اٹھے قدم جو نبی ﷺ کی خاطر", True),
    ("ستمبر سات کے دن نے کی یہی ترجمانی ہے", True),
    ("شہیدانِ ختم نبوت کے نام", False),
    ("چھپنا مت عظمت و شان نبی ﷺ کا ضابطہ", True),
    ("ناموسِ نبی ﷺ کی خاطر ہم، ہر باطل سے ٹکرائیں گے", True),
    ("ترانۂ ختم نبوت", False),
    ("ناموسِ رسالت ﷺ", False),
    ("جب بھی ختم نبوت کا پھریرا لہراتا ہے", True),
    ("یہ خون جو پہلا مقتل میں ان اُمت کے فرزندوں کا", True),
]


def _norm_cmp(s):
    """Compare-only normalisation (diacritics/superscript-alef stripped).
    Used ONLY for asserting title identity; verse text stays verbatim."""
    return "".join(
        c for c in s
        if not (0x064B <= ord(c) <= 0x0652 or ord(c) in (0x0670, 0x0640))
    )


def load_runs():
    runs = []
    for ln in RUNS.read_text(encoding="utf-8").splitlines():
        m = re.match(r"\[(\d+)\] (.*)$", ln)
        if m:
            runs.append(m.group(2))
    return runs


def join_runs(runs, start, end):
    return " ".join(runs[i] for i in range(start, end + 1))


def parse_kalam(runs, title, start, end):
    """Pair consecutive lines into shers, respecting band markers."""
    shers = []
    band = None
    pending = []  # lines of current band
    order = 0

    def flush():
        nonlocal order
        for j in range(0, len(pending), 2):
            order += 1
            shers.append({
                "order": order,
                "band": band,
                "misra1": pending[j],
                "misra2": pending[j + 1] if j + 1 < len(pending) else None,
            })
        pending.clear()

    for i in range(start, end + 1):
        text = runs[i]
        if re.fullmatch(r"\d{2}", text.strip()):
            flush()
            band = int(text.strip())
            continue
        pending.append(text)
    flush()
    return shers


def main():
    runs = load_runs()
    assert len(runs) == 396, f"expected 396 runs, got {len(runs)}"

    # Sanity: separators and titles where expected.
    for i in (67, 85, 98, 119, 181, 202, 243, 261, 312, 318, 324, 330, 336, 342, 348, 354, 360, 367, 373, 395):
        assert runs[i] == "٭٭٭٭٭", f"run {i} should be separator, got {runs[i]!r}"
    # Title runs present in the stream (Kalam 9 has no separate title run).
    for idx, title in ((58, "پاکستان اور اَہل سنت کا باہمی رشتہ"),
                       (68, "عالمگیر دعوتِ اسلام"),
                       (86, "سنی آفاقیت"),
                       (99, "قصیدۂ اَہلِ سنت"),
                       (120, "ترانۂ پاکستان"),
                       (185, "صدائے نظامِ مصطفیٰ ﷺ"),
                       (207, "پاکستان زندہ باد"),
                       (232, "غلبۂ اہلِ سنت"),
                       (269, "چلو بنائیں دیار سنّی"),
                       (313, "جشن آزادی یا ادائے بربادی"),
                       (319, "ہاں میں پاکستان ہوں"),
                       (325, "ناقابلِ تسخیر پاکستان"),
                       (331, "دعائے پاکستان"),
                       (337, "پرچمِ پاکستان"),
                       (343, "14 اگست کے موقع پر پیغام"),
                       (349, "پاکستانیت"),
                       (355, "پاکستان کا مطلب کیا؟؟؟"),
                       (361, "پاکستان وادیٔ عشق رسول ﷺ"),
                       (368, "نظریۂ پاکستان"),
                       (374, "صبحِ اُمید")):
        assert _norm_cmp(runs[idx]) == _norm_cmp(title), \
            f"run {idx} title mismatch: {runs[idx]!r} != {title!r}"

    kalam_list = []
    total_shers = 0
    single_misra = 0
    for n, (title, start, end, occasion, note) in enumerate(KALAM_SPEC, 1):
        shers = parse_kalam(runs, title, start, end)
        total_shers += len(shers)
        single_misra += sum(1 for s in shers if s["misra2"] is None)
        kalam_list.append({
            "id": f"dom-{n:02d}",
            "slug": f"dom-{n:02d}",
            "qist": "qist-dom",
            "title": title,
            "status": "in_review",  # تصدیق جاری ہے (titles verified 21/21; verse proofreading open)
            "language": "ur",
            "occasionNote": join_runs(runs, *occasion) if occasion else None,
            "note": join_runs(runs, *note) if note else None,
            "sourceBook": "دیوان صدائے قفس",
            "sourceSilsila": "سلسلہ 04",
            "isIncomplete": False,
            "openingVerse": shers[0]["misra1"] if shers else None,
            "shers": shers,
        })
        print(f"dom-{n:02d} {title} — {len(shers)} shers, "
              f"bands={sorted({s['band'] for s in shers if s['band']}) or 'none'}")

    assert len(kalam_list) == 21
    assert len(AWWAL_TITLES) == 44, len(AWWAL_TITLES)
    assert len(KHATM_TITLES) == 13, len(KHATM_TITLES)

    locked_awwal = [{
        "id": f"awwal-{n:02d}",
        "slug": f"awwal-{n:02d}",
        "qist": "qist-awwal",
        "title": t,
        "status": "coming_soon",
        "language": "pa" if punjabi else "ur",
        "titleUncertain": uncertain,
        "firstLine": "احسان مانتا ہے زمانہ حسین کا" if n == 16 else None,
    } for n, (t, punjabi, uncertain) in enumerate(AWWAL_TITLES, 1)]

    locked_khatm = [{
        "id": f"khatm-{n:02d}",
        "slug": f"khatm-{n:02d}",
        "qist": "khatm-e-nabuwwat",
        "title": t,
        "status": "coming_soon",
        "language": "ur",
        "titleUncertain": uncertain,
        "firstLine": None,
    } for n, (t, uncertain) in enumerate(KHATM_TITLES, 1)]

    catalogue = {
        "version": 1,
        "generatedFrom": "INP 03 (03.INP) raw runs + PDF-VERIFICATION.md; titles title-verified 21/21 vs 02.pdf",
        "verificationNote": "Qist Dom titles verified 21/21 against rendered PDF; verse-by-verse proofreading still open, hence status in_review (تصدیق جاری ہے) for all 21.",
        "qists": [
            {"id": "qist-awwal", "slug": "qist-awwal", "title": "قسط اول — سیدہ فاطمہ الزہراء، سیدنا حسنین کریمین",
             "theme": "سیدہ فاطمہ الزہراء، سیدنا حسنین کریمین، صحابہ و اہل بیت",
             "state": "coming_soon", "kalamCount": 44, "locked": True,
             "compiler": "محمد ابراہیم جلالی"},
            {"id": "qist-dom", "slug": "qist-dom", "title": "قسط دوم — پاکستان زندہ باد",
             "theme": "پاکستان، اہل سنت، نظامِ مصطفیٰ ﷺ",
             "state": "in_review", "kalamCount": 21, "locked": False,
             "compiler": "محمد ابراہیم جلالی"},
            {"id": "qist-chaharum", "slug": "qist-chaharum",
             "title": "قسط چہارم — میلادِ مصطفیٰ ﷺ، یادِ حرمین شریفین، آثارِ رسول ﷺ",
             "theme": "میلادِ مصطفیٰ ﷺ، یادِ حرمین شریفین، آثارِ رسول ﷺ",
             "state": "in_review", "kalamCount": None, "locked": True,
             "compiler": "محمد ابراہیم جلالی",
             "lockedNote": "متن نکال لیا گیا ہے؛ صفحہ بہ صفحہ تصدیق جاری ہے۔"},
            {"id": "khatm-e-nabuwwat", "slug": "khatm-e-nabuwwat",
             "title": "عقیدۂ ختم نبوت کلام",
             "theme": "عقیدۂ ختم نبوت، ناموسِ رسالت ﷺ",
             "state": "coming_soon", "kalamCount": 13, "locked": True,
             "compiler": "ابن عبد الغنی جلالی"},
        ],
        "kalam": kalam_list,
        "lockedKalam": locked_awwal + locked_khatm,
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(catalogue, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"\nWROTE {OUT} ({OUT.stat().st_size} bytes)")
    print(f"Readable Kalam: {len(kalam_list)} (Qist Dom), shers total: {total_shers}, "
          f"single-misra shers: {single_misra}")
    print(f"Locked titles: {len(locked_awwal)} Qist Awwal + {len(locked_khatm)} Khatm-e-Nabuwwat = {len(locked_awwal) + len(locked_khatm)}")
    print("Qist Chaharum: locked qist row only (no count, no titles, no text).")
    print("Incomplete Kalam in catalogue: 0 (the two source-incomplete Kalam are in INP 01 / Qist Chaharum, not parsed).")


if __name__ == "__main__":
    main()
