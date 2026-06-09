import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'routing/app_router.dart';
import 'theme.dart';
import '../features/splash/splash_screen.dart';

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

    // Keep splash visible for at least 2.6 s so animations play fully
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _minSplashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();

    final showSplash = !_minSplashDone ||
        auth.status == AuthStatus.unknown ||
        lang.status == LanguageStatus.unknown;

    if (showSplash) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const SplashScreen(),
      );
    }

    return MaterialApp.router(
      title: 'NutriTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}
