import 'dart:io';

import 'package:diwan_e_asif/config/supabase_config.dart';
import 'package:diwan_e_asif/services/supabase_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'supabase_test_mocks.dart';

/// The publishable key is read from the config file at runtime and never
/// written out in this test file, so the test itself can never become a
/// second copy of the key.
String _keyFromConfigFile() {
  final text = File('lib/config/supabase_config.dart').readAsStringSync();
  final match = RegExp(r'sb_publishable_[A-Za-z0-9_]+').firstMatch(text);
  assert(match != null, 'no publishable key found in supabase_config.dart');
  return match!.group(0)!;
}

List<File> _dartFiles(Directory dir) => dir
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .toList();

void main() {
  mockSupabasePlatformChannels();

  test('config holds the project URL and publishable key', () {
    expect(SupabaseConfig.url,
        'https://mwwunkplseukvnwnnchr.supabase.co');
    expect(SupabaseConfig.publishableKey, _keyFromConfigFile());
    expect(SupabaseConfig.isConfigured, isTrue);
  });

  test('no other .dart file under lib/ contains the publishable key', () {
    final key = _keyFromConfigFile();
    final offenders = _dartFiles(Directory('lib'))
        .where((f) => f.path != 'lib/config/supabase_config.dart')
        .where((f) => f.readAsStringSync().contains(key))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty,
        reason: 'the key must live only in lib/config/supabase_config.dart');
  });

  test('the secret key never appears in lib/ or test/', () {
    // Only the key material itself is forbidden: the words "secret" and
    // "service_role" legitimately appear in docs and comments explaining
    // that the key must stay out of the app.
    // The needle is built from parts so this test file itself does not
    // contain the forbidden literal.
    final forbidden = ['sb_' 'secret'];
    final offenders = [
      ..._dartFiles(Directory('lib')),
      ..._dartFiles(Directory('test')),
    ]
        .where((f) => forbidden
            .any((needle) => f.readAsStringSync().contains(needle)))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty,
        reason: 'the service_role key must never enter the app or its tests');
  });

  test('init never throws when the network fails', () async {
    final service = SupabaseService(
      healthProbe: () async => throw const SocketException('no network'),
    );
    // Must complete normally even though the probe throws.
    await service.init();
    expect(service.initialised, isTrue);
    expect(service.status, SupabaseStatus.offline);
  });

  test('init reports offline when the health check fails', () async {
    final service = SupabaseService(healthProbe: () async => false);
    await service.init();
    expect(service.status, SupabaseStatus.offline);
  });

  test('init reports connected when the health check succeeds', () async {
    final service = SupabaseService(healthProbe: () async => true);
    await service.init();
    expect(service.status, SupabaseStatus.connected);
  });

  test('checkHealth can be re-run and updates the status', () async {
    var healthy = false;
    final service = SupabaseService(healthProbe: () async => healthy);
    await service.init();
    expect(service.status, SupabaseStatus.offline);
    healthy = true;
    expect(await service.checkHealth(), SupabaseStatus.connected);
  });
}
