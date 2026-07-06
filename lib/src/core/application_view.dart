import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'routing/app_router.dart';
import 'theme.dart';
import '../features/splash/splash_screen.dart';

/// All locales supported by the app.
const _kSupportedLocales = [
  Locale('fr'), Locale('en'), Locale('es'), Locale('de'),
  Locale('zh'), Locale('ar'), Locale('it'), Locale('pt'),
];

class ApplicationView extends StatefulWidget {
  const ApplicationView({super.key});

  @override
  State<ApplicationView> createState() => _ApplicationViewState();
}

class _ApplicationViewState extends State<ApplicationView> {
  late final GoRouter _router;
  bool _minSplashDone = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    _router = buildRouter(auth, lang);
    auth.initialize();
    lang.initialize();

    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _minSplashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth      = context.watch<AuthProvider>();
    final lang      = context.watch<LanguageProvider>();
    final themeMode = context.watch<ThemeProvider>().mode;

    final showSplash = !_minSplashDone ||
        auth.status == AuthStatus.unknown ||
        lang.status == LanguageStatus.unknown;

    // Delegates needed for date pickers, RTL layout (Arabic), etc.
    const delegates = [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];

    if (showSplash) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        locale: lang.locale,
        supportedLocales: _kSupportedLocales,
        localizationsDelegates: delegates,
        home: const SplashScreen(),
      );
    }

    return MaterialApp.router(
      title: 'NutriTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: _router,
      locale: lang.locale,
      supportedLocales: _kSupportedLocales,
      localizationsDelegates: delegates,
    );
  }
}
