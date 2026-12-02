import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme.dart';
import 'data/app_state.dart';
import 'screens/about_screen.dart';
import 'screens/common.dart';
import 'screens/kalam_list_screen.dart';
import 'screens/main_shell.dart';
import 'screens/qists_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const DiwanApp());
}

class DiwanApp extends StatefulWidget {
  const DiwanApp({super.key});

  @override
  State<DiwanApp> createState() => _DiwanAppState();
}

class _DiwanAppState extends State<DiwanApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        final mode = _state.appThemeMode;
        final isDarkSystem = mode == AppThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark;
        final colors = switch (mode) {
          AppThemeMode.dark => AppColors.dark,
          AppThemeMode.warmBook => AppColors.warmBook,
          AppThemeMode.system =>
            isDarkSystem ? AppColors.dark : AppColors.light,
          AppThemeMode.light => AppColors.light,
        };
        // AppStateScope sits ABOVE MaterialApp so every pushed route
        // (Reader, Kalam list, Settings, About) can reach the state.
        // It used to wrap only `home`, which crashed any pushed route
        // that called AppStateScope.of.
        return AppStateScope(
          state: _state,
          child: MaterialApp(
            title: 'دیوانِ آصف',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ur', 'PK'),
            supportedLocales: const [Locale('ur', 'PK'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildTheme(colors),
            home: _state.loaded ? const MainShell() : const _Splash(),
            onGenerateRoute: (settings) {
            final args = settings.arguments;
            switch (settings.name) {
              case '/qists':
                return MaterialPageRoute(
                    builder: (_) => const QistsScreen(), settings: settings);
              case '/qist':
                final qistId = args as String;
                return MaterialPageRoute(
                  builder: (_) => KalamListScreen(qistId: qistId),
                  settings: settings,
                );
              case '/kalam':
                final kalamId = args as String;
                return MaterialPageRoute(
                  builder: (_) => ReaderScreen(kalamId: kalamId),
                  settings: settings,
                );
              case '/about':
                return MaterialPageRoute(
                    builder: (_) => const AboutScreen(), settings: settings);
              case '/settings':
                return MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                    settings: settings);
              default:
                return null;
            }
          },
          ),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F5132),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 124,
              height: 124,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFC5A059), width: 2),
                color: const Color(0xFF0A3622),
              ),
              child: const Center(
                child: Text(
                  'ع',
                  style: TextStyle(
                    fontFamily: 'NafeesNastaleeq',
                    fontSize: 64,
                    color: Colors.white,
                    height: 1.9,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'دیوانِ آصف',
              style: TextStyle(
                fontFamily: 'NafeesNastaleeq',
                fontSize: 30,
                color: Colors.white,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'کلامِ ڈاکٹر محمد اشرف آصف جلالی',
              style: TextStyle(
                fontFamily: 'NafeesNastaleeq',
                fontSize: 14,
                color: Color(0xFFDFBF7A),
                height: 1.8,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'مواد لوڈ ہو رہا ہے…',
              style: TextStyle(
                fontFamily: 'NafeesNastaleeq',
                fontSize: 13,
                color: Colors.white70,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
