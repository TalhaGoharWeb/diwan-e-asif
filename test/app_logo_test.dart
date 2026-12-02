import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The user-supplied Idara emblem must be bundled and loadable:
/// it is the AppBar logo, the splash emblem, the About emblem, and
/// the source of the Android/iOS launcher icons (tools/generate_icons.py).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('app logo asset loads and is a PNG', () async {
    final ByteData data =
        await rootBundle.load('assets/images/app-logo.png');
    expect(data.lengthInBytes, greaterThan(100000));
    final bytes = data.buffer.asUint8List();
    // PNG magic bytes.
    expect(bytes.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  });
}
