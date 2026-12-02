#!/usr/bin/env python3
"""Assemble catalogue.json v2 for Diwan-e-Asif v0.2.0.

Merges:
- Qist Dom (21 Kalam) parsed from INP 03 runs by tools/parse_catalogue.py
  (run first — it regenerates the v1 base catalogue with Dom + locked rows).
- Qist Chaharum (54 Kalam) from tools/transcription/chaharum.json
  (parsed from INP 01 raw runs; see tools/transcription/chaharum-notes.md).
- Qist Awwal (44 Kalam) from tools/transcription/awwal.json
  (transcribed verbatim from rendered hasnain-*.png pages).
- Khatm-e-Nabuwwat (13 Kalam) from tools/transcription/khatm.json
  (transcribed verbatim from rendered q4-*.png pages).

La Nabi Ba'di decision (recorded, not hidden): the two editions
(chaharum-20 from INP 01 and khatm-04 from the Khatm PDF) are the same
Kalam but with REAL lexical variants — e.g. sher 6 «بالیقیں» (INP) vs
«بالیقین» (PDF), sher 8 «مشکلوں میں پہنچتے ہیں» (INP) vs «مشکلوں میں
پھنسے ہیں» (PDF), plus diacritic variants. Merging them into one row
would destroy one edition's readings, so BOTH rows are kept, each
verbatim from its own source, with a cross-reference in `note`.
Distinct Kalam in the app: 131; catalogue rows: 132.

Qist Chaharum shows NO kalamCount in the UI: its 54 is a well-evidenced
transcription count, but no PDF exists to verify titles/boundaries
against rendered pages (see chaharum-notes.md).

Nothing here is invented. Run from the project root:
    python3 tools/parse_catalogue.py && python3 tools/assemble_catalogue.py
"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TRANSCRIPTION = ROOT / "tools" / "transcription"
OUT = ROOT / "assets" / "data" / "catalogue.json"

CHAHARUM_XREF = (
    "یہی کلام عقیدۂ ختم نبوت کلام میں بھی ہے (khatm-04) — دونوں editions "
    "ایک ہی کلام کی ہیں، الفاظ میں معمولی فرق کے ساتھ (مثلاً شعر 6: بالیقیں / "
    "بالیقین؛ شعر 8: پہنچتے / پھنسے)؛ اس لیے دونوں rows الگ رکھی گئی ہیں۔"
)
KHATM_XREF = (
    "Cross-collection duplicate: یہی کلام INP 01 (Milad Qist Chaharum) کے "
    "runs میں بھی موجود ہے (chaharum-20) — دونوں editions ایک ہی کلام کی "
    "ہیں، الفاظ میں معمولی فرق کے ساتھ؛ اس لیے دونوں rows الگ رکھی گئی ہیں۔"
)


def load_json(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def validate(kalam_list, qist, expected_count):
    assert len(kalam_list) == expected_count, \
        f"{qist}: expected {expected_count}, got {len(kalam_list)}"
    ids = [k["id"] for k in kalam_list]
    assert len(set(ids)) == len(ids), f"{qist}: duplicate ids"
    for k in kalam_list:
        assert k["qist"] == qist, f"{k['id']}: wrong qist {k['qist']}"
        assert k["status"] == "in_review", f"{k['id']}: status not in_review"
        assert k["shers"], f"{k['id']}: no shers"
        assert k["openingVerse"] == k["shers"][0]["misra1"], \
            f"{k['id']}: openingVerse != first misra1"
        for i, s in enumerate(k["shers"], 1):
            assert s["order"] == i, f"{k['id']}: sher order not contiguous"
            assert s["misra1"].strip(), f"{k['id']} sher {i}: empty misra1"


def main():
    # Step 1: regenerate the v1 base (Dom + locked rows) from INP 03.
    subprocess.run(
        [sys.executable, str(ROOT / "tools" / "parse_catalogue.py")],
        check=True, cwd=ROOT,
    )
    catalogue = load_json(OUT)
    dom = catalogue["kalam"]
    assert len(dom) == 21, f"Dom should be 21, got {len(dom)}"

    chaharum = load_json(TRANSCRIPTION / "chaharum.json")
    awwal = load_json(TRANSCRIPTION / "awwal.json")
    khatm = load_json(TRANSCRIPTION / "khatm.json")
    validate(chaharum, "qist-chaharum", 54)
    validate(awwal, "qist-awwal", 44)
    validate(khatm, "khatm-e-nabuwwat", 13)

    # Title-uncertain flags must survive into readable entries.
    for k in awwal + khatm:
        assert "titleUncertain" in k, f"{k['id']}: missing titleUncertain"

    # La Nabi Ba'di: two editions, both kept verbatim, cross-referenced.
    c20 = next(k for k in chaharum if k["id"] == "chaharum-20")
    k04 = next(k for k in khatm if k["id"] == "khatm-04")
    c20["note"] = CHAHARUM_XREF
    k04["note"] = KHATM_XREF

    # Qist rows: everything unlocked now; Chaharum keeps kalamCount null
    # (count not verified against rendered pages).
    qists = {q["id"]: q for q in catalogue["qists"]}
    qists["qist-awwal"].update(
        {"state": "in_review", "kalamCount": 44, "locked": False})
    qists["qist-dom"].update(
        {"state": "in_review", "kalamCount": 21, "locked": False})
    qists["qist-chaharum"].update(
        {"state": "in_review", "kalamCount": None, "locked": False})
    qists["qist-chaharum"].pop("lockedNote", None)
    qists["khatm-e-nabuwwat"].update(
        {"state": "in_review", "kalamCount": 13, "locked": False})

    total_shers = sum(len(k["shers"]) for k in dom + chaharum + awwal + khatm)
    incomplete = [k["id"] for k in chaharum if k["isIncomplete"]]
    assert incomplete == ["chaharum-30", "chaharum-34", "chaharum-50"], incomplete

    catalogue.update({
        "version": 2,
        "generatedFrom": (
            "INP 03 runs (Qist Dom, 21) + INP 01 runs (Qist Chaharum, 54) + "
            "rendered hasnain-*.png (Qist Awwal, 44) + rendered q4-*.png "
            "(Khatm-e-Nabuwwat, 13); see tools/transcription/*-notes.md"
        ),
        "verificationNote": (
            "All 132 Kalam rows are marked in_review (تصدیق جاری ہے): Qist Dom "
            "titles verified 21/21 vs rendered PDF; Qist Awwal + Khatm "
            "transcribed verbatim from rendered PDF pages (their INPs are "
            "still missing); Qist Chaharum parsed from INP 01 runs with no "
            "PDF to check against. Verse-by-verse proofreading is still open "
            "for all qists. La Nabi Ba'di appears as two editions "
            "(chaharum-20 + khatm-04) with minor lexical variants — distinct "
            "Kalam: 131, rows: 132."
        ),
        "qists": catalogue["qists"],
        "kalam": dom + chaharum + awwal + khatm,
        "lockedKalam": [],
    })

    all_ids = [k["id"] for k in catalogue["kalam"]]
    assert len(set(all_ids)) == len(all_ids), "duplicate Kalam ids"
    assert len(all_ids) == 132, len(all_ids)
    assert total_shers == 910, total_shers

    OUT.write_text(
        json.dumps(catalogue, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"\nWROTE {OUT} ({OUT.stat().st_size} bytes)")
    print("Readable Kalam: 132 rows (Dom 21 + Chaharum 54 + Awwal 44 + Khatm 13)")
    print(f"Total shers: {total_shers} (Dom 136 + Chaharum 414 + Awwal 263 + Khatm 97)")
    print(f"Distinct Kalam: 131 (La Nabi Ba'di in two editions)")
    print(f"Incomplete Kalam: {incomplete}")
    print("Locked Kalam: 0 — all qists unlocked.")
    print("Qist Chaharum kalamCount: null (count not verified vs rendered pages).")


if __name__ == "__main__":
    main()
