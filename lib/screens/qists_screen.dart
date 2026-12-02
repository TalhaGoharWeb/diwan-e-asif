import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/catalogue.dart';
import 'common.dart';
import '../widgets/widgets.dart';

/// «تمام قسطیں» — see-all route from Home (NOT a tab). Includes the
/// two-Qist-4 footnote (v6 §5).
class QistsScreen extends StatelessWidget {
  const QistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final catalogue = state.catalogue;
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text('تمام قسطیں', style: AppText.urdu(c.text, 18, height: 1.7)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            'مجموعۂ کلام کنز العلماء',
            style: AppText.ui(c.secondary, 13),
          ),
          const SizedBox(height: 12),
          ...catalogue.qists.map((qist) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _QistRow(qist: qist),
              )),
          const SizedBox(height: 8),
          Text(
            'نوٹ: دو الگ "قسط 4" ہیں — میلاد والی قسط چہارم اور ختم نبوت والی قسط۔ دونوں کو کبھی نہ ملائیں۔',
            style: AppText.ui(c.muted, 12),
          ),
        ],
      ),
    );
  }
}

class _QistRow extends StatelessWidget {
  final Qist qist;
  const _QistRow({required this.qist});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (qist.locked && qist.id == 'qist-chaharum') {
            showQistComingSoonSheet(context, qist);
            return;
          }
          Navigator.of(context).pushNamed('/qist', arguments: qist.id);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TypographicCover(qist: qist, width: 90, height: 128),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      qist.title,
                      style: AppText.urdu(c.text, 18, height: 1.8),
                    ),
                    const SizedBox(height: 2),
                    Text(qist.theme, style: AppText.ui(c.secondary, 12)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        VerificationBadge(status: qist.state),
                        const SizedBox(width: 8),
                        Text(
                          qist.kalamCount != null
                              ? '${qist.kalamCount} کلام'
                              : 'تصدیق جاری ہے',
                          style: AppText.ui(c.muted, 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'مرتب: ${qist.compiler}',
                      style: AppText.ui(c.muted, 11),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
