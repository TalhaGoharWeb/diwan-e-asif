import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import 'common.dart';

/// Settings (ترتیبات) — reading / appearance / storage / application.
/// No audio settings in v1 (text-first; audio is a future phase).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text('ترتیبات', style: AppText.urdu(c.text, 18, height: 1.7)),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const _GroupLabel('مطالعہ'),
            _SettingsCard(children: [
              _Row(
                title: 'پہلے سے طے شدہ فونٹ کا سائز',
                subtitle: '${sherFontSteps[state.fontStep].round()}',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.text_decrease),
                      onPressed: state.fontStep > 0
                          ? () => state.setFontStep(state.fontStep - 1)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.restart_alt_outlined),
                      tooltip: 'پہلے جیسا کریں',
                      onPressed: () => state.setFontStep(2),
                    ),
                    IconButton(
                      icon: const Icon(Icons.text_increase),
                      onPressed: state.fontStep < 4
                          ? () => state.setFontStep(state.fontStep + 1)
                          : null,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _Row(
                title: 'مطالعہ کا رنگ',
                subtitle: switch (state.readerTheme) {
                  ReaderTheme.light => 'روشن',
                  ReaderTheme.dark => 'تاریک',
                  ReaderTheme.sepia => 'کتابی',
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: ReaderTheme.values
                      .map((t) => Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              label: Text(
                                switch (t) {
                                  ReaderTheme.light => 'روشن',
                                  ReaderTheme.dark => 'تاریک',
                                  ReaderTheme.sepia => 'کتابی',
                                },
                                style: AppText.ui(
                                  state.readerTheme == t
                                      ? Colors.white
                                      : c.text,
                                  12,
                                ),
                              ),
                              selected: state.readerTheme == t,
                              selectedColor: c.primary,
                              onSelected: (_) => state.setReaderTheme(t),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('صرف متن (پہلے سے طے شدہ)',
                    style: AppText.ui(c.text, 14)),
                value: state.textOnlyDefault,
                onChanged: (v) => state.setTextOnlyDefault(v),
              ),
            ]),
            const _GroupLabel('ظاہری شکل'),
            _SettingsCard(children: [
              RadioGroup<AppThemeMode>(
                groupValue: state.appThemeMode,
                onChanged: (v) {
                  if (v != null) state.setAppThemeMode(v);
                },
                child: Column(
                  children: AppThemeMode.values
                      .map((mode) => RadioListTile<AppThemeMode>(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              switch (mode) {
                                AppThemeMode.light => 'روشن موڈ',
                                AppThemeMode.dark => 'تاریک موڈ',
                                AppThemeMode.warmBook => 'کتابی مطالعہ',
                                AppThemeMode.system => 'نظام کے مطابق',
                              },
                              style: AppText.ui(c.text, 14),
                            ),
                            value: mode,
                          ))
                      .toList(),
                ),
              ),
            ]),
            const _GroupLabel('اسٹوریج'),
            _SettingsCard(children: [
              _Row(
                title: 'محفوظ شدہ مواد',
                subtitle:
                    '${state.catalogue.kalam.length} کلام · ${state.favourites.length} پسندیدہ',
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('تلاش کی سابقہ تاریخ صاف کریں',
                    style: AppText.ui(c.text, 14)),
                trailing: OutlinedButton(
                  onPressed: () async {
                    await state.clearRecentSearches();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('سابقہ تاریخ صاف ہو گئی')),
                      );
                    }
                  },
                  child: Text('خالی کریں', style: AppText.ui(c.primary, 12)),
                ),
              ),
            ]),
            const _GroupLabel('سپابیس'),
            _SettingsCard(children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cloud_outlined),
                title: Text('سپابیس', style: AppText.ui(c.text, 14)),
                subtitle: Text(
                  switch (state.supabase.status) {
                    SupabaseStatus.connected => 'منسلک',
                    SupabaseStatus.offline =>
                      'آف لائن — دوبارہ کوشش کی جائے گی',
                    SupabaseStatus.notConfigured => 'ترتیب نہیں دی گئی',
                  },
                  style: AppText.ui(c.secondary, 12),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'دوبارہ جانچیں',
                  onPressed: () => state.supabase.checkHealth(),
                ),
                onTap: () => state.supabase.checkHealth(),
              ),
            ]),
            const _GroupLabel('ایپ'),
            _SettingsCard(children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.share_outlined),
                title: Text('ایپ شیئر کریں', style: AppText.ui(c.text, 14)),
                onTap: () => shareApp(context),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text('پرائیویسی پالیسی', style: AppText.ui(c.text, 14)),
                onTap: () => _openTextPage(
                  context,
                  'پرائیویسی پالیسی',
                  'دیوانِ آصف کوئی ذاتی معلومات جمع نہیں کرتا۔ پسندیدہ کلام اور ترتیبات صرف آپ کے اپنے آلے پر محفوظ رہتے ہیں۔ ایپ صرف سپابیس سے رابطے کی جانچ کرتی ہے، کوئی ذاتی معلومات یا کلام کا مواد سرور کو نہیں بھیجا جاتا۔ ایپ میں کوئی اشتہار یا تجزیاتی ٹول استعمال نہیں ہوتا۔',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text('اوپن سورس فونٹ لائسنس',
                    style: AppText.ui(c.text, 14)),
                onTap: () => _openTextPage(
                  context,
                  'اوپن سورس فونٹ لائسنس',
                  'نفیس نستعلیق — آزاد لائسنس کے تحت دستیاب فونٹ، ایپ میں شامل ہے۔\n\nNoto Nastaliq Urdu — SIL Open Font License (OFL) کے تحت Google Fonts سے دستیاب فونٹ، ایپ میں شامل ہے۔',
                ),
              ),
              const Divider(height: 1),
              const _Row(title: 'ایپ کا ورژن', subtitle: '0.2.1+3 (ڈیبگ)'),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline),
                title: Text('ایپ کے بارے میں', style: AppText.ui(c.text, 14)),
                onTap: () => _openTextPage(
                  context,
                  'ایپ کے بارے میں',
                  'دیوانِ آصف — ڈاکٹر محمد اشرف آصف جلالی صاحب کے کلام کی مفت، آف لائن، متن پر مبنی لائبریری۔ ورژن 0.2.1+3 (ڈیبگ)۔ تیار کنندہ: Talha Gohar Apps۔',
                ),
              ),
            ]),
            const _GroupLabel('خطرناک علاقہ'),
            _SettingsCard(children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_forever_outlined,
                    color: c.warning),
                title: Text('تمام مقامی مواد صاف کریں',
                    style: AppText.ui(c.text, 14)),
                subtitle: Text(
                  'پسندیدہ، سابقہ تلاش اور ترتیبات مٹ جائیں گی',
                  style: AppText.ui(c.secondary, 12),
                ),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('تمام مقامی مواد صاف کریں؟',
                          style: AppText.urdu(c.text, 17, height: 1.7)),
                      content: Text(
                        'یہ عمل واپس نہیں ہوگا۔',
                        style: AppText.ui(c.secondary, 13),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('منسوخ کریں'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.warning,
                          ),
                          child: const Text('صاف کریں'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await state.clearAllLocalData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('مقامی مواد صاف ہو گیا')),
                      );
                    }
                  }
                },
              ),
            ]),
            const SizedBox(height: 16),
            Text(
              'آڈیو ایک مستقبل کے مرحلے میں آئے گی۔',
              textAlign: TextAlign.center,
              style: AppText.ui(c.muted, 12),
            ),
          ],
        ),
      ),
    );
  }

  void _openTextPage(BuildContext context, String title, String body) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(title, style: AppText.urdu(c.text, 18, height: 1.7)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(
              body,
              textAlign: TextAlign.justify,
              style: AppText.urdu(c.text, 15, height: 2.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String label;
  const _GroupLabel(this.label);

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(label, style: AppText.ui(c.primary, 15)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  const _Row({required this.title, required this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.ui(c.text, 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.ui(c.secondary, 12)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
