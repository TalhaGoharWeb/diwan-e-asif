import 'package:diwan_e_asif/data/catalogue.dart';
import 'package:flutter_test/flutter_test.dart';

/// The 21 Qist Dom titles, in PDF reading order, as verified 21/21 against
/// rendered 02.pdf (PDF-VERIFICATION.md section 2). The test fails if the
/// bundled catalogue ever drifts from this list — titles are never invented.
const List<String> pdfDomTitles = [
  'پاکستان اور اہل سنت کا باہمی رشتہ',
  'عالمگیر دعوتِ اسلام',
  'سنی آفاقیت',
  'قصیدۂ اہلِ سنت',
  'ترانۂ پاکستان',
  'صدائے نظامِ مصطفیٰ ﷺ',
  'پاکستان زندہ باد',
  'غلبۂ اہلِ سنت',
  'چلو اس بیس کو پرچم اٹھانے اہلِ سنت کا',
  'چلو بنائیں دیار سنّی',
  'جشن آزادی یا ادائے بربادی!',
  'ہاں میں پاکستان ہوں!',
  'ناقابلِ تسخیر پاکستان',
  'دعائے پاکستان',
  'پرچمِ پاکستان',
  '14 اگست کے موقع پر پیغام',
  'پاکستانیت!',
  'پاکستان کا مطلب کیا؟؟؟',
  'پاکستان وادیٔ عشق رسول ﷺ',
  'نظریۂ پاکستان',
  'صبحِ اُمید',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Catalogue catalogue;

  setUpAll(() async {
    catalogue = await Catalogue.load();
  });

  test('catalogue loads with exactly 4 qists', () {
    expect(catalogue.qists.length, 4);
    expect(
      catalogue.qists.map((q) => q.id).toList(),
      ['qist-awwal', 'qist-dom', 'qist-chaharum', 'khatm-e-nabuwwat'],
    );
  });

  test('per-qist readable counts: Dom 21, Chaharum 54, Awwal 44, Khatm 13',
      () {
    expect(catalogue.kalamOfQist('qist-dom').length, 21);
    expect(catalogue.kalamOfQist('qist-chaharum').length, 54);
    expect(catalogue.kalamOfQist('qist-awwal').length, 44);
    expect(catalogue.kalamOfQist('khatm-e-nabuwwat').length, 13);
    expect(catalogue.kalam.length, 132);
  });

  test('Qist Dom has exactly 21 readable Kalam, titles match the PDF list',
      () {
    final dom = catalogue.kalamOfQist('qist-dom');
    expect(dom.length, 21);
    expect(dom.map((k) => k.title).toList(), pdfDomTitles);
  });

  test('every Kalam is marked in_review (verse proofreading open)', () {
    for (final k in catalogue.kalam) {
      expect(k.status, VerificationStatus.inReview,
          reason: '${k.title} must not claim full verification');
      expect(k.shers, isNotEmpty);
      expect(k.openingVerse, isNotNull);
    }
  });

  test('all 132 Kalam hold 910 shers in total; no sher has an empty misra',
      () {
    var total = 0;
    for (final k in catalogue.kalam) {
      total += k.shers.length;
      for (final s in k.shers) {
        expect(s.misra1.trim(), isNotEmpty);
        expect(s.order, greaterThan(0));
      }
      // Sher order is 1-based and contiguous.
      for (var i = 0; i < k.shers.length; i++) {
        expect(k.shers[i].order, i + 1);
      }
    }
    expect(total, 910);
  });

  test('banded Kalam keep their source band numbers', () {
    final k6 = catalogue.byId('dom-06')!;
    expect(k6.shers.map((s) => s.band).toSet(), {1, 2});
    final k7 = catalogue.byId('dom-07')!;
    expect(k7.shers.map((s) => s.band).toSet(), {1, 2, 3, 4});
    final k9 = catalogue.byId('dom-09')!;
    expect(k9.shers.map((s) => s.band).toSet(), {1, 2});
    final laNabi = catalogue.byId('khatm-04')!;
    expect(laNabi.shers.map((s) => s.band).toSet(), {1, 2, 3, 4, 5});
  });

  test('no locked Kalam remain — all four qists are unlocked', () {
    expect(catalogue.lockedKalam, isEmpty);
    for (final q in catalogue.qists) {
      expect(q.locked, isFalse, reason: '${q.id} must be unlocked in v0.2.0');
    }
  });

  test('Qist Awwal keeps its 7 Punjabi Kalam flagged', () {
    final punjabi = catalogue
        .kalamOfQist('qist-awwal')
        .where((k) => k.language == 'pa')
        .toList();
    expect(punjabi.length, 7);
  });

  test('the duplicate Awwal title is kept twice, distinguished by id', () {
    final dup = catalogue
        .kalamOfQist('qist-awwal')
        .where((k) => k.title == 'منقبت سیدنا امام حسین')
        .toList();
    expect(dup.length, 2);
    expect(dup[0].id, isNot(dup[1].id));
    expect(dup[0].openingVerse, 'فاتح رہی ہے ہر قدم جرأت حسین کی');
    expect(dup[1].openingVerse, 'احسان مانتا ہے زمانہ حسین کا');
  });

  test('Qist Chaharum shows no count (unverified) but its 54 Kalam open',
      () {
    final q = catalogue.qistById('qist-chaharum');
    expect(q.kalamCount, isNull);
    expect(q.locked, isFalse);
    expect(catalogue.kalamOfQist('qist-chaharum').length, 54);
    expect(catalogue.lockedOfQist('qist-chaharum'), isEmpty);
  });

  test('the two Qist 4s are distinct rows and never merged', () {
    final chaharum = catalogue.qistById('qist-chaharum');
    final khatm = catalogue.qistById('khatm-e-nabuwwat');
    expect(chaharum.title, isNot(contains('ختم نبوت')));
    expect(khatm.title, contains('ختم نبوت'));
    expect(chaharum.compiler, 'محمد ابراہیم جلالی');
    expect(khatm.compiler, 'ابن عبد الغنی جلالی');
  });

  test('La Nabi Ba\'di exists as two editions, cross-referenced', () {
    final c20 = catalogue.byId('chaharum-20')!;
    final k04 = catalogue.byId('khatm-04')!;
    expect(c20.shers.length, 10);
    expect(k04.shers.length, 10);
    expect(c20.note, contains('khatm-04'));
    expect(k04.note, contains('chaharum-20'));
    // The editions differ lexically (sher 6 and sher 8), so both are kept.
    expect(c20.shers[5].misra1, contains('بالیقیں'));
    expect(k04.shers[5].misra1, contains('بالیقین'));
  });

  test('exactly three source-incomplete Kalam are flagged', () {
    final incomplete =
        catalogue.kalam.where((k) => k.isIncomplete).toList();
    expect(
      incomplete.map((k) => k.id).toList(),
      ['chaharum-30', 'chaharum-34', 'chaharum-50'],
    );
  });

  test('title-uncertain flags survive: Awwal 6, Khatm 8', () {
    expect(
      catalogue
          .kalamOfQist('qist-awwal')
          .where((k) => k.titleUncertain)
          .length,
      6,
    );
    expect(
      catalogue
          .kalamOfQist('khatm-e-nabuwwat')
          .where((k) => k.titleUncertain)
          .length,
      8,
    );
  });

  test('all ids are unique across readable Kalam', () {
    final ids = catalogue.kalam.map((k) => k.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
