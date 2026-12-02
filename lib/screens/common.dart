import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../data/catalogue.dart';

/// Inherited access to the app-wide [AppState].
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in the widget tree');
    return scope!.notifier!;
  }
}

/// Coming-soon bottom sheet (v6 brief): locked content never opens a Reader.
Future<void> showComingSoonSheet(BuildContext context, Kalam kalam) async {
  final c = Theme.of(context).extension<AppColorsExt>()!.colors;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, color: c.muted, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  kalam.title,
                  style: AppText.urdu(c.text, 18, height: 1.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'اصل متن کی تصدیق جاری ہے۔',
            style: AppText.urdu(c.secondary, 15, height: 1.8),
          ),
          if (kalam.firstLine != null) ...[
            const SizedBox(height: 8),
            Text(
              'پہلا مصرع: ${kalam.firstLine}',
              style: AppText.urdu(c.muted, 13, height: 1.8),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                minimumSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('ٹھیک ہے', style: AppText.ui(Colors.white, 14)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Share the app via the native Android share sheet (Play Store link;
/// direct APK-file share needs the user's explicit approval — Q6).
Future<void> shareApp(BuildContext context) async {
  const text =
      'دیوانِ آصف — کلامِ ڈاکٹر محمد اشرف آصف جلالی\nایپ جلد Play Store پر آ رہی ہے';
  await Share.share(text);
}

/// Coming-soon sheet for a whole locked qist with no titles in the app
/// yet (Qist Chaharum in this debug build).
Future<void> showQistComingSoonSheet(BuildContext context, Qist qist) async {
  final c = Theme.of(context).extension<AppColorsExt>()!.colors;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(qist.title, style: AppText.urdu(c.text, 18, height: 1.7)),
          const SizedBox(height: 12),
          Text(
            'اصل متن کی تصدیق جاری ہے۔',
            style: AppText.urdu(c.secondary, 15, height: 1.8),
          ),
        ],
      ),
    ),
  );
}

/// Open a Kalam: Reader for readable Kalam, coming-soon sheet for locked.
void openKalam(BuildContext context, Kalam kalam) {
  if (kalam.locked) {
    showComingSoonSheet(context, kalam);
    return;
  }
  Navigator.of(context).pushNamed('/kalam', arguments: kalam.id);
}
