import 'dart:async';

import 'package:flutter/material.dart';

import '../core/normalize_urdu.dart';
import '../core/theme.dart';
import '../data/catalogue.dart';
import 'common.dart';
import '../widgets/widgets.dart';

/// Search (تلاش) — Urdu-first, fully offline over the bundled catalogue.
/// Searches title / opening verse / full text with normalisation;
/// locked Kalam are searchable by title only.
class SearchScreen extends StatefulWidget {
  final VoidCallback onGoToFavourites;
  const SearchScreen({super.key, required this.onGoToFavourites});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  List<Kalam> _results = [];
  bool _searched = false;

  static const List<String> _suggestions = [
    'پاکستان',
    'اہلِ سنت',
    'اسلام',
    'ترانہ',
    'قصیدہ',
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () {
      _runSearch(value);
    });
  }

  void _runSearch(String rawQuery) {
    final query = rawQuery.trim();
    final state = AppStateScope.of(context);
    if (query.isEmpty) {
      setState(() {
        _query = '';
        _results = [];
        _searched = false;
      });
      return;
    }
    final nq = normalizeUrdu(query);
    final catalogue = state.catalogue;
    final all = [...catalogue.kalam, ...catalogue.lockedKalam];
    final scored = <(Kalam, int)>[];
    for (final k in all) {
      final titleN = normalizeUrdu(k.title);
      if (titleN.contains(nq)) {
        scored.add((k, 0));
      } else if (k.searchText.contains(nq)) {
        scored.add((k, 1));
      }
    }
    scored.sort((a, b) => a.$2.compareTo(b.$2));
    setState(() {
      _query = query;
      _results = scored.map((e) => e.$1).toList();
      _searched = true;
    });
    state.addRecentSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final catalogue = state.catalogue;
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text('تلاش', style: AppText.urdu(c.text, 18, height: 1.7)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'کلام یا مطلع تلاش کریں…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _runSearch('');
                        },
                      ),
              ),
            ),
          ),
          if (!_searched) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('تجویز کردہ الفاظ',
                    style: AppText.ui(c.secondary, 13)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _suggestions
                    .map((s) => ActionChip(
                          label: Text(s, style: AppText.ui(c.text, 13)),
                          onPressed: () {
                            _controller.text = s;
                            _runSearch(s);
                          },
                        ))
                    .toList(),
              ),
            ),
            if (state.recentSearches.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    Text('حالیہ تلاش', style: AppText.ui(c.secondary, 13)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => state.clearRecentSearches(),
                      child: Text('صاف کریں',
                          style: AppText.ui(c.primary, 12)),
                    ),
                  ],
                ),
              ),
              ...state.recentSearches.map((q) => ListTile(
                    leading: const Icon(Icons.history, size: 20),
                    title: Text(q, style: AppText.urdu(c.text, 15)),
                    trailing: const Icon(Icons.north_west, size: 18),
                    onTap: () {
                      _controller.text = q;
                      _runSearch(q);
                    },
                  )),
            ] else
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'کوئی حالیہ تلاش موجود نہیں',
                  style: AppText.ui(c.muted, 13),
                ),
              ),
          ] else if (_results.isEmpty)
            Expanded(
              child: EmptyState(
                icon: Icons.search_off_outlined,
                title: 'کوئی نتیجہ نہیں ملا',
                subtitle:
                    '«$_query» کے لیے کوئی کلام نہیں ملا۔ املا دیکھیں (ی/ے) یا قسطیں دیکھیں۔',
                buttonLabel: 'قسطیں دیکھیں',
                onButton: () => Navigator.of(context).pushNamed('/qists'),
              ),
            )
          else
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_results.length} نتائج موصول ہوئے',
                        style: AppText.ui(c.primary, 12),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(bottom: 28),
                      itemCount: _results.length,
                      separatorBuilder: (_, __) => const Divider(
                          height: 1, indent: 16, endIndent: 16),
                      itemBuilder: (context, index) {
                        final kalam = _results[index];
                        return KalamRow(
                          kalam: kalam,
                          qistTitle:
                              catalogue.qistById(kalam.qistId).title,
                          isFavourite: state.isFavourite(kalam.id),
                          onTap: () => openKalam(context, kalam),
                          onFavourite: () => state.toggleFavourite(kalam.id),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
