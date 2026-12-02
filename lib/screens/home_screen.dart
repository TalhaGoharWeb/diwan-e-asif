import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/catalogue.dart';
import 'common.dart';
import 'main_shell.dart';
import '../widgets/widgets.dart';

/// Home — exactly FOUR content sections (v6 brief §4), in order:
/// 1. مقبول کلام (featured card)  2. Book / Collection cards
/// 3. Recently Added  4. Coming Soon.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final catalogue = state.catalogue;
    // Maqbool fallback (v6 §14): no admin list yet in this debug build, so
    // the featured card shows the most recently published eligible Kalam —
    // Qist Dom's first verified Kalam.
    final featured = catalogue.kalam.first;
    final qistDom = catalogue.qistById('qist-dom');
    final recent = catalogue.kalam.take(10).toList();
    final comingSoonQists = catalogue.qists.where((q) => q.locked).toList();

    return Scaffold(
      appBar: const HomeAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FeaturedCard(kalam: featured, qist: qistDom),
            SectionHeader(
              icon: Icons.menu_book_outlined,
              label: 'کتب و تصانیفِ جلالی',
              trailing: TextButton(
                onPressed: () => Navigator.of(context).pushNamed('/qists'),
                child: Text('سب دیکھیں', style: AppText.ui(
                    Theme.of(context).extension<AppColorsExt>()!.colors.primary,
                    13)),
              ),
            ),
            _BookShelf(qists: catalogue.qists),
            const SectionHeader(
              icon: Icons.history_outlined,
              label: 'حال ہی میں شامل',
            ),
            ...recent.map((k) => Column(
                  children: [
                    KalamRow(
                      kalam: k,
                      qistTitle: catalogue.qistById(k.qistId).title,
                      isFavourite: state.isFavourite(k.id),
                      onTap: () => openKalam(context, k),
                      onFavourite: () => state.toggleFavourite(k.id),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  ],
                )),
            const SectionHeader(
              icon: Icons.lock_outline,
              label: 'جلد آ رہا ہے',
            ),
            ...comingSoonQists.map((q) => _ComingSoonQistRow(qist: q)),
          ],
        ),
      ),
    );
  }
}

/// Section 1 — featured Maqbool card (v7 anatomy, v6 rules).
class _FeaturedCard extends StatelessWidget {
  final Kalam kalam;
  final Qist qist;
  const _FeaturedCard({required this.kalam, required this.qist});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final state = AppStateScope.of(context);
    final isFav = state.isFavourite(kalam.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GoldStar(),
              const SizedBox(width: 6),
              Text('مقبول کلام', style: AppText.ui(c.primary, 17)),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: c.gold, width: 1.2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      VerificationBadge(status: kalam.status),
                      const Spacer(),
                      Text(
                        'قسط دوم — پاکستان',
                        style: AppText.ui(c.muted, 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              kalam.title,
                              style: AppText.urdu(c.text, 24, height: 1.8),
                            ),
                            Text(
                              'ڈاکٹر محمد اشرف آصف جلالی',
                              style: AppText.ui(c.goldDark, 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.gold, width: 1),
                        ),
                        child: const Center(
                          child: Text(
                            'ع',
                            style: TextStyle(
                              fontFamily: 'NafeesNastaleeq',
                              fontSize: 28,
                              color: Colors.white,
                              height: 1.9,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (kalam.openingVerse != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      kalam.openingVerse!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.urdu(c.secondary, 13, height: 1.9),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => openKalam(context, kalam),
                          icon: const Icon(Icons.menu_book_outlined, size: 18),
                          label: Text(
                            'مطالعہ کریں',
                            style: AppText.ui(Colors.white, 14),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.primary,
                            minimumSize: const Size(48, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () => state.toggleFavourite(kalam.id),
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : c.secondary,
                        ),
                        tooltip: isFav
                            ? 'پسندیدہ سے ہٹائیں'
                            : 'پسندیدہ میں شامل کریں',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section 2 — horizontal Book Card shelf (typographic covers in v1;
/// no thumbnails have been uploaded yet).
class _BookShelf extends StatelessWidget {
  final List<Qist> qists;
  const _BookShelf({required this.qists});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return SizedBox(
      height: 236,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: qists.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final qist = qists[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  if (qist.locked && qist.id == 'qist-chaharum') {
                    showQistComingSoonSheet(context, qist);
                    return;
                  }
                  Navigator.of(context).pushNamed('/qist', arguments: qist.id);
                },
                child: TypographicCover(
                    qist: qist, width: 148, height: 200),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 148,
                child: Text(
                  qist.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.ui(c.text, 12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Section 4 — a locked qist row (tap → its locked Kalam list, or the
/// coming-soon sheet for Qist Chaharum, which has no titles in the app yet).
class _ComingSoonQistRow extends StatelessWidget {
  final Qist qist;
  const _ComingSoonQistRow({required this.qist});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        color: c.surfaceSubtle,
        child: ListTile(
          leading: Icon(Icons.lock_outline, color: c.muted),
          title: Text(qist.title, style: AppText.urdu(c.text, 16, height: 1.8)),
          subtitle: Text(
            qist.kalamCount != null
                ? '${qist.kalamCount} کلام'
                : 'متن کی تصدیق جاری ہے',
            style: AppText.ui(c.secondary, 11),
          ),
          trailing: const VerificationBadge(status: VerificationStatus.comingSoon),
          onTap: () {
            if (qist.id == 'qist-chaharum') {
              showQistComingSoonSheet(context, qist);
              return;
            }
            Navigator.of(context).pushNamed('/qist', arguments: qist.id);
          },
        ),
      ),
    );
  }
}
