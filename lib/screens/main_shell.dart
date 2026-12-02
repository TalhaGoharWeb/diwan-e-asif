import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import 'favourites_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';

/// Bottom navigation — exactly 3 tabs (v6 brief): صفحۂ اول · تلاش · پسندیدہ.
/// Pushed screens (Reader, Kalam list, About, Settings) show no bottom nav.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void goToTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          SearchScreen(onGoToFavourites: () => goToTab(2)),
          FavouritesScreen(onGoToSearch: () => goToTab(1)),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: goToTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'صفحۂ اول',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined),
              activeIcon: Icon(Icons.search),
              label: 'تلاش',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'پسندیدہ',
            ),
          ],
        ),
      ),
    );
  }
}

/// The Home AppBar: ع monogram + «دیوانِ آصف» (right, RTL) and the
/// 3-dot overflow menu (left). The menu appears ONLY on Home.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return AppBar(
      centerTitle: false,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.primary,
              border: Border.all(color: c.gold, width: 1),
            ),
            child: const Center(
              child: Text(
                'ع',
                style: TextStyle(
                  fontFamily: 'NafeesNastaleeq',
                  fontSize: 20,
                  color: Colors.white,
                  height: 1.9,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('دیوانِ آصف', style: AppText.urdu(c.text, 22, height: 1.7)),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: c.secondary),
          tooltip: 'مینیو',
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onSelected: (value) {
            switch (value) {
              case 'about':
                Navigator.of(context).pushNamed('/about');
              case 'share':
                shareApp(context);
              case 'settings':
                Navigator.of(context).pushNamed('/settings');
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'about',
              child: _MenuRow(
                icon: Icons.person_outline,
                label: 'مصنف کے بارے میں',
              ),
            ),
            PopupMenuItem(
              value: 'share',
              child: _MenuRow(
                icon: Icons.share_outlined,
                label: 'ایپ شیئر کریں',
              ),
            ),
            PopupMenuItem(
              value: 'settings',
              child: _MenuRow(
                icon: Icons.settings_outlined,
                label: 'ترتیبات',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MenuRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Row(
      children: [
        Icon(icon, size: 20, color: c.primary),
        const SizedBox(width: 10),
        Text(label, style: AppText.ui(c.text, 16)),
      ],
    );
  }
}
