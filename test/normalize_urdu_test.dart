import 'package:diwan_e_asif/core/normalize_urdu.dart';
import 'package:diwan_e_asif/data/catalogue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Arabic yeh / kaf / heh forms map to Urdu forms', () {
    expect(normalizeUrdu('ي'), 'ی');
    expect(normalizeUrdu('ے'), 'ی');
    expect(normalizeUrdu('ك'), 'ک');
    expect(normalizeUrdu('ھ'), 'ہ');
    expect(normalizeUrdu('ة'), 'ہ');
  });

  test('alef and hamza variants unify', () {
    expect(normalizeUrdu('أإآٱ'), 'اااا');
    expect(normalizeUrdu('ؤ'), 'و');
    expect(normalizeUrdu('ئ'), 'ی');
  });

  test('diacritics, tatweel and zero-width characters are stripped', () {
    expect(normalizeUrdu('پَاکِسْتَان'), 'پاکستان');
    expect(normalizeUrdu('پاکـستان'), 'پاکستان');
    expect(normalizeUrdu('پاکستان\u200C'), 'پاکستان');
  });

  test('whitespace collapses and trims', () {
    expect(normalizeUrdu('  پاکستان   زندہ  باد '), 'پاکستان زندہ باد');
  });

  test('search: ی/ے variant finds پاکستان زندہ باد', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final catalogue = await Catalogue.load();
    final query = normalizeUrdu('پاکستان');
    final hits = catalogue.kalam
        .where((k) => k.searchText.contains(query))
        .map((k) => k.title)
        .toList();
    expect(hits, contains('پاکستان زندہ باد'));
  });

  test('search: hamza-less غلبہ اہل سنت finds غلبۂ اہلِ سنت', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final catalogue = await Catalogue.load();
    final query = normalizeUrdu('غلبہ اہل سنت');
    final hits = catalogue.kalam
        .where((k) => k.searchText.contains(query))
        .map((k) => k.title)
        .toList();
    expect(hits, contains('غلبۂ اہلِ سنت'));
  });
}
