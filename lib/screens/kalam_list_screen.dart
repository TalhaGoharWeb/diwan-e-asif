import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import '../widgets/widgets.dart';

/// Collection detail / Kalam list for one qist: header, in-collection
/// search, sorting, typographic rows. Locked rows never open a Reader.
class KalamListScreen extends StatefulWidget {
  final String qistId;
  const KalamListScreen({super.key, required this.qistId});

  @override
  State<KalamListScreen> createState() => _KalamListScreenState();
}

class _KalamListScreenState extends State<KalamListScreen> {
  String _query = '';
  bool _sortByTitle = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final catalogue = state.catalogue;
    final qist = catalogue.qistById(widget.qistId);
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;

    final readable = catalogue.kalamOfQist(widget.qistId);
    final locked = catalogue.lockedOfQist(widget.qistId);
    var rows = [...readable, ...locked];
    if (_query.isNotEmpty) {
      final q = _query;
      rows = rows.where((k) => k.title.contains(q)).toList();
    }
    if (_sortByTitle) {
      rows.sort((a, b) => a.title.compareTo(b.title));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(qist.title, style: AppText.urdu(c.text, 18, height: 1.7)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    VerificationBadge(status: qist.state),
                    const SizedBox(width: 8),
                    Text(
                      qist.kalamCount != null
                          ? '${qist.kalamCount} کلام'
                          : 'تصدیق جاری ہے',
                      style: AppText.ui(c.secondary, 12),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _sortByTitle = !_sortByTitle),
                      icon: const Icon(Icons.sort, size: 18),
                      label: Text(
                        _sortByTitle ? 'عنوان کے مطابق' : 'اصل ترتیب',
                        style: AppText.ui(c.primary, 12),
                      ),
                    ),
                  ],
                ),
                if (qist.theme.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(qist.theme, style: AppText.ui(c.secondary, 12)),
                ],
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: const InputDecoration(
                    hintText: 'اس قسط میں تلاش کریں…',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'اس قسط میں ابھی کوئی کلام شائع نہیں ہوا',
                    subtitle: qist.lockedNote ??
                        'اس قسط کا متن تصدیق کے بعد دستیاب ہوگا۔',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 28),
                    itemCount: rows.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 16, endIndent: 16),
                    itemBuilder: (context, index) {
                      final kalam = rows[index];
                      return KalamRow(
                        kalam: kalam,
                        qistTitle: qist.title,
                        isFavourite: state.isFavourite(kalam.id),
                        onTap: () => openKalam(context, kalam),
                        onFavourite: () => state.toggleFavourite(kalam.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
