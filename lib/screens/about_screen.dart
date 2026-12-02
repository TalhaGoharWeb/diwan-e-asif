import 'package:flutter/material.dart';

import '../core/theme.dart';

/// About Author (مصنف کے بارے میں) — monogram only; no photograph until
/// written permission exists. Bio uses only research-verified facts.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text('مصنف کے بارے میں',
            style: AppText.urdu(c.text, 18, height: 1.7)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: c.gold, width: 1.2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.primary,
                        border: Border.all(color: c.gold, width: 2.5),
                      ),
                      child: const Center(
                        child: Text(
                          'ع',
                          style: TextStyle(
                            fontFamily: 'NafeesNastaleeq',
                            fontSize: 56,
                            color: Colors.white,
                            height: 1.9,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ڈاکٹر محمد اشرف آصف جلالی',
                      textAlign: TextAlign.center,
                      style: AppText.urdu(c.text, 22, height: 1.8),
                    ),
                    Text(
                      'قبلہ کنزالعلماء · بحر العلوم · مفکر اسلام',
                      textAlign: TextAlign.center,
                      style: AppText.ui(c.goldDark, 12),
                    ),
                    const SizedBox(height: 12),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _Badge(label: 'ولادت: 12 اپریل 1968ء'),
                        _Badge(label: 'بھکھی شریف، منڈی بہاؤالدین'),
                        _Badge(label: 'حفظِ قرآن: 7 ماہ'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _SectionCard(
              icon: Icons.menu_book_outlined,
              title: 'سوانح',
              body:
                  'ڈاکٹر محمد اشرف آصف جلالی 12 اپریل 1968ء کو بھکھی شریف، ضلع منڈی بہاؤالدین میں پیدا ہوئے۔ آپ نے حفظِ قرآن اور درسِ نظامی مکمل کیا، اور اعلیٰ تعلیم کے بعد ڈاکٹریٹ (پی ایچ ڈی) حاصل کی۔ آپ تحریک صراطِ مستقیم کے بانی اور تحریک لبیک یارسول اللہ کے چیئرمین ہیں۔',
            ),
            const SizedBox(height: 12),
            const _SectionCard(
              icon: Icons.edit_outlined,
              title: 'ادبی تعارف',
              body:
                  'آپ کا تخلص آصفؔ ہے۔ آپ کے منظوم کلام کا مجموعہ «مجموعۂ کلام کنز العلماء» قسطوں میں شائع ہو رہا ہے، جس میں میلاد، یادِ حرمین، پاکستان اور عقیدۂ ختم نبوت کے موضوعات پر کلام شامل ہے۔ یہ ایپ اسی کلام کی ڈیجیٹل لائبریری ہے۔',
            ),
            const SizedBox(height: 12),
            const _SectionCard(
              icon: Icons.info_outline,
              title: 'دیوانِ آصف کے بارے میں',
              body:
                  'دیوانِ آصف ایک مفت، آف لائن، متن پر مبنی لائبریری ہے۔ اس میں صرف ڈاکٹر محمد اشرف آصف جلالی صاحب کا کلام شامل ہے۔ متن کی تصدیق جاری ہے؛ جہاں اصل متن دستیاب نہیں، وہاں «جلد آ رہا ہے» لکھا ہے اور کوئی متن گھڑا نہیں گیا۔',
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                minimumSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('صفحۂ اول پر واپسی',
                  style: AppText.ui(Colors.white, 14)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.gold.withValues(alpha: 0.4)),
      ),
      child: Text(label, style: AppText.ui(c.text, 11)),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: c.primary),
                const SizedBox(width: 8),
                Text(title, style: AppText.urdu(c.text, 17, height: 1.7)),
              ],
            ),
            const Divider(height: 16),
            Text(
              body,
              textAlign: TextAlign.justify,
              style: AppText.urdu(c.text, 14, height: 2.0),
            ),
          ],
        ),
      ),
    );
  }
}
