import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import '../widgets/widgets.dart';

/// Favourites (پسندیدہ) — saved Kalam, most recently favourited first.
/// Stored locally, available offline. Empty state uses the brief's exact copy.
class FavouritesScreen extends StatelessWidget {
  final VoidCallback onGoToSearch;
  const FavouritesScreen({super.key, required this.onGoToSearch});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final catalogue = state.catalogue;
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final favourites = state.favourites;
    return Scaffold(
      appBar: AppBar(
        title: Text('پسندیدہ', style: AppText.urdu(c.text, 18, height: 1.7)),
      ),
      body: favourites.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border,
              title: 'ابھی کوئی پسندیدہ کلام نہیں',
              subtitle:
                  'کسی کلام پر دل کا نشان لگائیں، وہ یہاں محفوظ ہو جائے گا۔',
              buttonLabel: 'کلام تلاش کریں',
              onButton: onGoToSearch,
            )
          : ListView.separated(
              padding: const EdgeInsets.only(top: 10, bottom: 28),
              itemCount: favourites.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final kalam = favourites[index];
                return KalamRow(
                  kalam: kalam,
                  qistTitle: catalogue.qistById(kalam.qistId).title,
                  isFavourite: true,
                  onTap: () => openKalam(context, kalam),
                  onFavourite: () => state.toggleFavourite(kalam.id),
                );
              },
            ),
    );
  }
}
