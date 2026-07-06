import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/inbox_provider.dart';
import 'providers/language_provider.dart';
import 'providers/nutrition_provider.dart';
import 'providers/journal_provider.dart';
import 'providers/theme_provider.dart';
import 'application_view.dart';

class Application extends StatelessWidget {
  const Application({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => NutritionProvider()),
        ChangeNotifierProvider(create: (_) => JournalProvider()),
        ChangeNotifierProvider(
          create: (_) => InboxProvider()..load(),
        ),
      ],
      child: const ApplicationView(),
    );
  }
}
