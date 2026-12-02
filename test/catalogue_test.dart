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

  test('Qist Dom has exactly 21 readable Kalam, titles match the PDF list',
      () {
    final dom = catalogue.kalamOfQist('qist-dom');
    expect(dom.length, 21);
    expect(dom.map((k) => k.title).toList(), pdfDomTitles);
  });

  test('every Dom Kalam is marked in_review (verse proofreading open)', () {
    for (final k in catalogue.kalamOfQist('qist-dom')) {
      expect(k.status, VerificationStatus.inReview,
          reason: '${k.title} must not claim full verification');
      expect(k.shers, isNotEmpty);
      expect(k.openingVerse, isNotNull);
    }
  });

  test('Dom Kalam hold 136 shers in total; no sher has an empty misra', () {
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
    expect(total, 136);
  });

  test('banded Kalam keep their source band numbers', () {
    final k6 = catalogue.byId('dom-06')!;
    expect(k6.shers.map((s) => s.band).toSet(), {1, 2});
    final k7 = catalogue.byId('dom-07')!;
    expect(k7.shers.map((s) => s.band).toSet(), {1, 2, 3, 4});
    final k9 = catalogue.byId('dom-09')!;
    expect(k9.shers.map((s) => s.band).toSet(), {1, 2});
  });

  test('locked Kalam carry titles only — no verse text anywhere', () {
    expect(catalogue.lockedKalam.length, 57);
    expect(catalogue.lockedOfQist('qist-awwal').length, 44);
    expect(catalogue.lockedOfQist('khatm-e-nabuwwat').length, 13);
    for (final k in catalogue.lockedKalam) {
      expect(k.locked, isTrue);
      expect(k.shers, isEmpty);
      expect(k.openingVerse, isNull);
    }
  });

  test('Qist Awwal keeps its 7 Punjabi Kalam flagged', () {
    final punjabi = catalogue
        .lockedOfQist('qist-awwal')
        .where((k) => k.language == 'pa')
        .toList();
    expect(punjabi.length, 7);
  });

  test('the duplicate Awwal title is kept twice, distinguished by id', () {
    final dup = catalogue
        .lockedOfQist('qist-awwal')
        .where((k) => k.title == 'منقبت سیدنا امام حسین')
        .toList();
    expect(dup.length, 2);
    expect(dup[0].id, isNot(dup[1].id));
    expect(dup[1].firstLine, 'احسان مانتا ہے زمانہ حسین کا');
  });

  test('Qist Chaharum shows no count, no titles, no text', () {
    final q = catalogue.qistById('qist-chaharum');
    expect(q.kalamCount, isNull);
    expect(q.locked, isTrue);
    expect(catalogue.kalamOfQist('qist-chaharum'), isEmpty);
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

  test('no incomplete Kalam is shipped in this build', () {
    expect(catalogue.kalam.where((k) => k.isIncomplete), isEmpty);
  });

  test('all ids are unique across readable and locked Kalam', () {
    final ids = [
      ...catalogue.kalam.map((k) => k.id),
      ...catalogue.lockedKalam.map((k) => k.id),
    ];
    expect(ids.toSet().length, ids.length);
  });
}
