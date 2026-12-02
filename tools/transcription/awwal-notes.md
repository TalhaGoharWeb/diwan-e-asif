# Qist Awwal — Transcription Notes (PDF 1___1.pdf, hasnain-01…25.png)

Source: `~/workspace/diwan-e-asif/source/kanz-ul-ulama/pdf/rendered/hasnain-*.png` (150 dpi renders).
Inventory followed: `PDF-VERIFICATION.md` §4 (44 Kalam, reading order). All 25 pages read
visually; pp. 1–3 are title page + preface (no Kalam). Output:
`~/workspace/diwan-e-asif-app/tools/transcription/awwal.json`.

## Final counts

- Kalam: **44** (awwal-01 … awwal-44), none omitted.
- Total shers: **263**.
- Punjabi (`"pa"`): **7** — #13, #36, #39, #40, #42, #43, #44. Rest Urdu (37).
- `titleUncertain: true`: **6** — #02, #23, #24, #28, #35, #37 (exactly the six
  marked UNCERTAIN in the inventory).
- Silsila recorded per Kalam: #18 سلسلہ 09، #30 سلسلہ 07، #32 سلسلہ 13۔ #01 ends
  with bare "(دیوان صدائے قفس)" — no number, so `sourceSilsila: null`.
- Single-misra shers (`misra2: null`): **52** — the single-column tables
  (#03 orders 8–11; #07; #12; #34; #35; #36; #38; #39; #40; #41; #42; #43; #44).
  These lines are printed one per row with no second half; they are recorded as
  single-misra shers, not paired across rows.
- Banded Kalam: #13 (3 bands × 2 shers), #14 (3 bands × 1 sher), #31 (8 bands ×
  1 sher), #33 (3 bands × 2 shers), #37 (2 bands × 2 shers). Band numbers kept
  in `shers[].band`.

## Per-Kalam page ranges

| # | id | Pages | Shers |
|---|---|---|---|
| 1 | awwal-01 سیدہ فاطمہ الزہراء | 4 | 8 |
| 2 | awwal-02 فیضانِ بتول کانفرنس کے موقع پر لکھا گیا کلام | 5 | 7 |
| 3 | awwal-03 فضائلِ سیدہ فاطمہ الزہراء کانفرنس | 5–6 | 11 (7 paired + 4 single) |
| 4 | awwal-04 ثنائے خاتونِ جنت | 6 | 7 |
| 5 | awwal-05 اٹھے ہیں سنی جیالے سیدہ کے نام پر | 7 | 7 |
| 6 | awwal-06 ایک حادثاتی تحریک کے نام | 7 | 3 |
| 7 | awwal-07 ناصر باغ کے خطابات کا خلاصہ | 7 | 4 (single) |
| 8 | awwal-08 منقبت سیدنا امام حسین | 8 | 5 |
| 9 | awwal-09 نوجوانانِ اسلام کے نام پیغام | 8 | 4 |
| 10 | awwal-10 باطل پرستوں کو جواب! | 9 | 4 |
| 11 | awwal-11 نذرانۂ عقیدت در بارگاہ امام عالی مقام | 9 | 3 |
| 12 | awwal-12 مولا حسن و حسین | 9 | 4 (single) |
| 13 | awwal-13 صدیق و عمر دی ہستی دے حبدار دا نام حسین اے (pa) | 10 | 6 (3 bands) |
| 14 | awwal-14 کیا وصف بیاں ہو حسین ابن علی کا | 10 | 3 (3 bands) |
| 15 | awwal-15 مودّت اہلِ بیت | 11 | 9 |
| 16 | awwal-16 منقبت سیدنا امام حسین | 11 | 7 |
| 17 | awwal-17 اسلام کی متاع کو بچایا حسین نے | 12 | 6 |
| 18 | awwal-18 قرابہ و صحابہ | 12 | 7 |
| 19 | awwal-19 میں ہوں حسینی بچپن سے | 13 | 12 |
| 20 | awwal-20 شرق و غرب میں بانٹ دو پیغامِ کربلا | 14 | 10 |
| 21 | awwal-21 ہمیں جینا، ہمیں مرنا سکھا گئے کربلا والے | 15 | 6 |
| 22 | awwal-22 میرے دماغ میں تو سمایا حسین ہے | 15 | 7 |
| 23 | awwal-23 حسینی فوج کا دنیا میں اک ادنیٰ سپاہی ہوں | 16 | 11 |
| 24 | awwal-24 رہتا ہے مجھ پہ آپ کا فیضان یا حسین | 16–17 | 7 |
| 25 | awwal-25 عاشقانِ مصطفیٰ ﷺ ہیں عاشقانِ اہلِ بیت | 17 | 5 |
| 26 | awwal-26 اہل سنت کا ہیں اجالا آل و اصحابِ نبی ﷺ | 17 | 5 |
| 27 | awwal-27 یہ ہے دل آلِ نبی ﷺ کے نام پر | 18 | 13 |
| 28 | awwal-28 ہم آلِ نبی ﷺ کے متوالے حسنین کے مشن کے وارث | 18 | 3 |
| 29 | awwal-29 آل نبی ﷺ بھی پاک ہیں، اصحاب بھی عظیم | 19 | 6 |
| 30 | awwal-30 حبِّ آل و اصحاب | 19 | 8 |
| 31 | awwal-31 ہر دم ہمارا آلِ پیمبر کو ہو سلام | 20 | 8 (bands 1–8) |
| 32 | awwal-32 سید کا مقام | 20 | 7 |
| 33 | awwal-33 بات ختم! | 21 | 6 (3 bands) |
| 34 | awwal-34 ہر صحابی نبی جنتی جنتی | 22 | 4 (single) |
| 35 | awwal-35 صلح کلی اہل حق کا بے گماں فریق ہے | 22 | 4 (single) |
| 36 | awwal-36 فرض اے پیار سب آل و اصحاب دا (pa) | 22 | 4 (single) |
| 37 | awwal-37 مسلک احمد رضا ہے مسلک عشق و ادب | 23 | 4 (2 bands) |
| 38 | awwal-38 اہل بیت و صحابہ … کے محب خطباء ہر تقریر میں یہ پیغام دیں! | 23 | 4 (single) |
| 39 | awwal-39 سیداں دے اسے ہوئے شروع توں غلام آں (pa) | 24 | 4 (single) |
| 40 | awwal-40 کمی نہیں سنّیاں وچ آل دے پیار دی (pa) | 24 | 4 (single) |
| 41 | awwal-41 نبی ﷺ کی آل کے بغضی سے لازم ہے بغض رکھنا | 24 | 4 (single) |
| 42 | awwal-42 دین پنجتن، میرا ایمان پنجتن (pa) | 25 | 4 (single) |
| 43 | awwal-43 من دا اے شان جیہڑا مصطفیٰ ﷺ دی آل دی (pa) | 25 | 4 (single) |
| 44 | awwal-44 صحابہ، تے قرابہ دے پیار دی کی شان ایں (pa) | 25 | 4 (single) |

## Duplicate title — «منقبت سیدنا امام حسین»

Transcribed as TWO separate Kalam with the same title, distinguished by first line:

- **#08 (p. 8):** opens «فاتح رہی ہے ہر قدم جرأت حسین کی» — 5 shers. Occasion:
  21 اگست 2021 شہادت کانفرنس.
- **#16 (p. 11):** opens «احسان مانتا ہے زمانہ حسین کا» — 7 shers. No occasion line.
- Both keep `"title": "منقبت سیدنا امام حسین"`; #16 carries a `note` recording the
  duplication. No merging, no renumbering.

## Section headings NOT counted as Kalam

- p. 8: «سیدنا حسنین کریمین کے مناقب» (above #08).
- p. 17: «اہل بیت اطہار و اصحابِ رسول ﷺ کے مناقب» (above #25).
- Both noted in the following Kalam's `note` field.

## نقل میں مشتبہ — uncertain readings (transcribed as read, NOT corrected)

Every item below is recorded in `awwal.json` exactly as it appeared to read on the
150 dpi render; the likely/correct reading is only suggested here for a future
proofread against the INP or a higher-dpi render. Nothing was silently fixed.

1. **#02, p. 5, sher 1, misra2** — «سنجھل کے لفظ ”بتول“ لکھوں»: the word before
   «کے لفظ» reads «سنجھل»; sense unclear.
2. **#02, p. 5, sher 2, misra2** — «میں شانِ بتِ رسول ﷺ لکھوں»: printed glyph
   reads «بتِ»; likely «بنتِ رسول» (sense demands it) but the render shows بت.
3. **#03, p. 5, sher 4, misra2** — «گنجینۂ عرفان و عقّت ہیں جنابِ فاطمہ»:
   the last word reads «عقّت»; likely «عفت».
4. **#04, p. 6, sher 2, misra2** — «مجھے اللہ ہے مجھ پہ بھی عطا خاتونِ جنت کی»:
   the opening words are hard to make out on the render (first word may be «بجھے»
   or similar); recorded as read.
5. **#05, p. 7, sher 4, misra2** — «اب شکنجے میں کالے، سیدہ کے نام پر»: the
   word «کالے» is uncertain.
6. **#05, p. 7, sher 6, misra2** — «خوب چلے تم نے پالے، سیدہ کے نام پر»: the
   word «پالے» is uncertain (sense unclear).
7. **#06, p. 7, sher 1, misra2** — «تم تو اپنی پیپٹ پوجا کے بنے ہو پہریدار»:
   «پیپٹ» reads as printed; likely «پیٹ».
8. **#06, p. 7, sher 2, misra2** — «ہو گئے تم باجماعت لبستی سے فرار»: «لبستی»
   is uncertain; possibly «لبیک سے».
9. **#08, p. 8, sher 3, misra1** — «پہنچو بلائے جب تجھے اک بار کربلا»: the
   opening words are uncertain.
10. **#08, p. 8, sher 4, misra2** — «کرتی ہے مجھ کو زور و ور قوت حسین کی»:
    «زور و ور» reads as printed; sense suggests «زور آور».
11. **#10, p. 9, sher 1, misra2** — «جتنا بھر خرید ہو جاؤ»: recorded as read;
    sense unclear.
12. **#10, p. 9, sher 4, misra1** — «تب سینیں گے تمہاری آوازیں»: the verb
    «سینیں» is uncertain.
13. **#13, p. 10, band 3, sher 6, misra1** — «اے آج وی آصف دسیا اے کربل دے چچے
    چچے تے»: «چچے چچے» reads as printed; likely «چپے چپے».
14. **#15, p. 11, sher 3, misra2** — «یہ جھوٹ گُلیمنی نے کئی بار گھڑا ہے»:
    «گُلیمنی» is uncertain.
15. **#15, p. 11, sher 4, misra2** — «وہ سارے روافض تھے، گلِ رفض گواہ ہے»:
    «گلِ رفض» is uncertain (possibly «کلِ رفض»).
16. **#16, p. 11, sher 4, misra1** — «پچنا ہے جس کی ضرب سے ہر دور کا یزید»:
    «پچنا» is uncertain.
17. **#18, p. 12, sher 5, misra1** — «ان کے چرچے میں کریں گے ہر گھڑی اپنی ثنا»:
    «ثنا» read as printed (small word, could be «ثناء» with a different vowel).
18. **#19, p. 13, sher 5, misra1** — «بقّۂ انوارِ خاکِ کربلا تجھ سے ہوئی»:
    «بقّۂ» is uncertain (possibly «بقعۂ»).
19. **#20, p. 14, sher 8, misra2** — «تازہ یزیدیوں میں ہے گُمراہِ کربلا»:
    «گُمراہِ» is uncertain.
20. **#22, p. 15, sher 6, misra2** — «ابو بکر و عمر نے کاندھے بٹھایا حسین ہے»:
    reads as printed; sense suggests «کاندھے پہ بٹھایا».
21. **#23, p. 16, sher 10, misra2** — «اسی گلشن کے بن پر میں بھی اک چھوٹی سی
    کائی ہوں»: «کائی» is uncertain.
22. **#26, p. 17, sher 3, misra1** — «اُمہاتِ مومنین کہا قرآن نے پھر شک کیا»:
    this line is the least legible on the page at 150 dpi; both halves are
    uncertain («شک کیا» especially). Needs a higher-dpi re-render or the INP.
23. **#27, p. 18, sher 7, misra1** — «تمبری اصحاب کو کہتے ہیں رفض»: «تمبری»
    reads as printed; likely «تبریٰ» (تبرّی).
24. **#27, p. 18, sher 10, misra1** — «آ گئے کچھ سیدوں میں من سبا»: «من سبا»
    is uncertain.
25. **#27, p. 18, sher 13, misra2** — «یوں نہ سستی مشہدِ دیّت کیجئے»: «دیّت»
    is uncertain.
26. **#28, p. 18, sher 3, misra2** — «ہم فکرِ رضا کی کرنوں سے ہر بش کو
    جھکائیں گے»: «بش» is uncertain (possibly «بُت»).
27. **#30, p. 19, sher 2, misra1** — «جنابِ سیدہ زہرہ کا ہے منصب جداگاہ»:
    «جداگاہ» is uncertain (possibly «جداگانہ»).
28. **#31, p. 20, sher 3, misra1** — «آلِ نبی ﷺ ہے کشتیِ نوح کی مثل نجی»:
    «نجی» is uncertain.
29. **#31, p. 20, sher 5, misra2** — «چکی چلا کے قدسی کرتے ہیں اہتمام»:
    «چکی» is uncertain.
30. **#31, p. 20, sher 7, misra2** — «بچتے نہیں ہیں آنکھ میں دنیا کے تاجور»:
    «بچتے» is uncertain (possibly «جچتے»).
31. **#32, p. 20, sher 2, misra2** — «شیرِ بتول رضی اللہ عنہا سے ملا جن کو سُبھی
    قوام»: «سُبھی قوام» is uncertain.
32. **#36, p. 22, sher 3** — «آسی ایماناں وچوں ہر اک دے دیوانے آں»: «آسی»
    reads as printed; possibly «اسیں».
33. **#37, p. 23, band 1, sher 2, misra2** — «لَیْسَ مِنَّا مَنْ اَهْلَکَ پڑھ لو، ہے
    یہی فرمانِ رب»: the Arabic phrase is rendered with heavy diacritics and is
    hard to read exactly; recorded as read.
34. **#37, p. 23, band 2, sher 3, misra2** — «یہ ہی ہے مسلک رضا کا، اور
    هَٰذَا مَذْهَبِیْ»: the Arabic is recorded as read; verify against the INP.
35. **#39, p. 24, sher 3** — «جھیڑے سیداں نے جھنڈا حق دا اٹھایا ہے»: «جھیڑے»
    is uncertain (possibly «جہیڑے»).
36. **#42, p. 25, sher 3** — «جھیڑا وی محب ہووے چار یار دا»: «جھیڑا» is
    uncertain (possibly «جہیڑا»).
37. **#43, p. 25, sher 2** — «کس دی پریت ہوئی سچی اُودھے نال دی»: «اُودھے»
    read as printed.
38. **#43, p. 25, sher 4** — «اُوسے نوں عطا ہوندی دے لعل دی»: «ہوندی» is
    uncertain.

No page was illegible as a whole; all 22 Kalam pages (pp. 4–25) were readable at
150 dpi, and no Kalam was left out for legibility. A higher-dpi re-render (or the
INP, when received) is still recommended to settle items 22, 26, 33, 34 above.

## Omissions — nothing omitted

- No Kalam from the inventory was omitted; all 44 are in `awwal.json`.
- Excluded from verse text (not Kalam): closing honorific lines printed after
  Kalam — «رضی اللہ تعالیٰ عنہا/عنہم» after #03 (p. 5), #05 (p. 7), #07 (p. 7),
  #12 (p. 9), #13 (p. 10), #14 (p. 10), #21 (p. 15), #22 (p. 15); «رضی اللہ
  تعالیٰ عنہم اجمعین»-type lines after #31 (p. 20) and #36 (p. 22); «صلی اللہ
  تعالیٰ علیہ وسلم و رضی اللہ تعالیٰ عنہم اجمعین» after #31; «صلی اللہ علیہ وسلم
  و رضی اللہ تعالیٰ عنہم» after #43 (p. 25). These are recorded in the per-Kalam
  `note` where present, not as shers.
- #01's manaqib line, #35's subject line, #37's Fatawa Razawiyya epigraph and
  #33's band-history note are kept in `occasionNote`/`note`, not as verses.

## Decisions made (for review)

1. `titleUncertain` follows the inventory's explicit UNCERTAIN marks only
   (#02, #23, #24, #28, #35, #37). Kalam whose bold printed heading IS the
   first line (#05, #12, #21, #22, #34) are `titleUncertain: false`; Kalam with
   no separate bold heading but an inventory title (#36, #38, #39, #40, #41,
   #42, #43, #44) are also `false` per the task's rule. Flag if the parent wants
   the latter group marked uncertain too.
2. #34 («ہر صحابی نبی جنتی جنتی») is kept `"ur"` per the task's explicit list
   of 7 Punjabi Kalam, although its diction is Punjabi-tinged («دے»، «نوں»).
   Noted in its `note`.
3. #01's title is «سیدہ فاطمہ الزہراء» (the bold printed title); the manaqib
   list above it is in `note`, not in the title.
4. Two-column tables were read right-column-first (misra1 = right cell,
   misra2 = left cell), per Urdu RTL layout; single-column tables are one
   line per sher.
5. Honorific ﷺ is kept inline in verses exactly where printed; «رضی اللہ
   تعالیٰ عنہ/عنہا/عنہم» inside headings was not carried into verse text.
6. `status` is `"in_review"` on all 44 Kalam (verbatim transcription from
   renders, pending INP/higher-dpi proofread); `isIncomplete` is `false`
   throughout — no Kalam is marked incomplete in the source (the two
   incomplete Kalam noted in the INP audit belong to Qist Chaharum, not Awwal).

## Verification

- `python3 -m json.tool awwal.json` — parses clean.
- Counts re-checked from the file: 44 Kalam, 263 shers, 7 Punjabi, 6 uncertain
  titles, silsila on #18/#30/#32 only.
