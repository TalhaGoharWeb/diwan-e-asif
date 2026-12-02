import 'package:diwan_e_asif/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'supabase_test_mocks.dart';

/// Boots the app. The catalogue load + SharedPreferences round-trip need
/// the real-async zone (the same FakeAsync-zone trap as rootBundle/FFI
/// loads in testWidgets): without runAsync the splash never leaves — and
/// from the second test in a file on, the init future never completes at
/// all. pumpWidget itself must run inside runAsync so initState's future
/// is created in the real zone.
Future<void> bootApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  // Supabase.initialize (run from AppState.init) subscribes to the
  // app_links deep-link stream; mock it or the test fails with a
  // MissingPluginException from the services library.
  mockSupabasePlatformChannels();
  await tester.runAsync(() async {
    await tester.pumpWidget(const DiwanApp());
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('debug build boots to Home with 3-tab nav', (tester) async {
    await bootApp(tester);

    // Home: AppBar title + featured section + exactly 3 bottom-nav tabs.
    // 'دیوانِ آصف' appears 5 times: AppBar title + one per Book Card cover.
    expect(find.text('دیوانِ آصف'), findsWidgets);
    expect(find.text('مقبول کلام'), findsOneWidget);
    expect(find.text('کتب و تصانیفِ جلالی'), findsOneWidget);
    expect(find.text('حال ہی میں شامل'), findsOneWidget);
    // v0.2.0: all four qists are unlocked, so no 'جلد آ رہا ہے' row
    // appears anywhere on Home any more.
    expect(find.text('جلد آ رہا ہے'), findsNothing);
    expect(find.text('صفحۂ اول'), findsOneWidget);
    expect(find.text('تلاش'), findsOneWidget);
    expect(find.text('پسندیدہ'), findsOneWidget);
  });

  testWidgets('Search tab opens; Favourites tab shows the exact empty copy',
      (tester) async {
    await bootApp(tester);

    await tester.tap(find.text('تلاش'));
    await tester.pumpAndSettle();
    expect(find.text('کلام یا مطلع تلاش کریں…'), findsOneWidget);

    await tester.tap(find.text('پسندیدہ'));
    await tester.pumpAndSettle();
    expect(find.text('ابھی کوئی پسندیدہ کلام نہیں'), findsOneWidget);
    expect(
      find.text('کسی کلام پر دل کا نشان لگائیں، وہ یہاں محفوظ ہو جائے گا۔'),
      findsOneWidget,
    );
    expect(find.text('کلام تلاش کریں'), findsOneWidget);
  });

  testWidgets('tapping a Kalam row opens the Reader with its couplets',
      (tester) async {
    await bootApp(tester);

    // The featured card's button opens the same Kalam; tap it.
    await tester.tap(find.text('مطالعہ کریں'));
    await tester.pumpAndSettle();

    expect(find.text('پاکستان اور اہل سنت کا باہمی رشتہ'), findsWidgets);
    // The closing line and source footer sit below the fold in the
    // scrollable Reader, so they are offstage in the test viewport.
    expect(find.text('تمت بالخير', skipOffstage: false), findsOneWidget);
    expect(
      find.text('ماخذ: دیوان صدائے قفس، سلسلہ 04', skipOffstage: false),
      findsOneWidget,
    );
    // First sher of the Kalam, verbatim from the extraction.
    expect(find.text('بحمد اللہ وطن سارا بنایا اَہل سنت نے'), findsOneWidget);
  });
}
