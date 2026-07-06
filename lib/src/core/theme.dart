import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── Per-theme color set ───────────────────────────────────────────────────────
class AppColorsData {
  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final LinearGradient headerGradient;
  final LinearGradient splashGradient;
  final bool isDark;

  const AppColorsData({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.headerGradient,
    required this.splashGradient,
    required this.isDark,
  });
}

// ── Palette ───────────────────────────────────────────────────────────────────
class AppColors {
  // ── Brand – unchanged in both themes ─────────────────────────────────────
  static const primary      = Color(0xFF3FD9A0);
  static const primaryLight = Color(0xFF6BEFC2);
  static const primaryDark  = Color(0xFF1A7A5A);
  static const accent       = Color(0xFF4A90D9);
  static const orange       = Color(0xFFF09058);
  static const red          = Color(0xFFE05C5C);

  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF1A7A5A), Color(0xFF3FD9A0)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static Color healthColor(String score) {
    switch (score) {
      case 'red':    return const Color(0xFFE05C5C);
      case 'orange': return const Color(0xFFF09058);
      default:       return const Color(0xFF3FD9A0);
    }
  }

  // ── Context-aware semantic colors ─────────────────────────────────────────
  static AppColorsData of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  // ── Dark palette ──────────────────────────────────────────────────────────
  static const dark = AppColorsData(
    background:    Color(0xFF060D1A),
    surface:       Color(0xFF0D1B2E),
    surfaceHigh:   Color(0xFF112438),
    textPrimary:   Color(0xFFF0F7FF),
    textSecondary: Color(0xFF6B8FA8),
    divider:       Color(0xFF1A2E45),
    headerGradient: LinearGradient(
      colors: [Color(0xFF07101F), Color(0xFF0C1C2E), Color(0xFF0E2236)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    splashGradient: LinearGradient(
      colors: [Color(0xFF030810), Color(0xFF060D1A), Color(0xFF0A1828)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    isDark: true,
  );

  // ── Light palette ─────────────────────────────────────────────────────────
  static const light = AppColorsData(
    background:    Color(0xFFF2F7F5),
    surface:       Color(0xFFFFFFFF),
    surfaceHigh:   Color(0xFFEAF5EF),
    textPrimary:   Color(0xFF0D1B2E),
    textSecondary: Color(0xFF527B8A),
    divider:       Color(0xFFCCE4DA),
    headerGradient: LinearGradient(
      colors: [Color(0xFF1A7A5A), Color(0xFF2DC88A), Color(0xFF3FD9A0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    splashGradient: LinearGradient(
      colors: [Color(0xFFE8F7F2), Color(0xFFF2FAF6), Color(0xFFF8FCFA)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    isDark: false,
  );
}

// ── Theme ─────────────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get dark => _build(AppColors.dark);
  static ThemeData get light => _build(AppColors.light);

  static ThemeData _build(AppColorsData c) {
    final brightness =
        c.isDark ? Brightness.dark : Brightness.light;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          c.isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: c.background,
      systemNavigationBarIconBrightness:
          c.isDark ? Brightness.light : Brightness.dark,
    ));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.background,

      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.accent,
        onSecondary: Colors.white,
        surface: c.surface,
        onSurface: c.textPrimary,
        error: AppColors.red,
        onError: Colors.white,
        outline: c.divider,
        surfaceContainerHighest: c.surfaceHigh,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: c.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(color: c.textSecondary),
        actionsIconTheme: IconThemeData(color: c.textSecondary),
      ),

      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.divider),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.isDark ? const Color(0xFF0A1628) : const Color(0xFFF8FBFA),
        hintStyle: TextStyle(
            color: c.textSecondary.withValues(alpha: 0.6), fontSize: 14),
        labelStyle: TextStyle(color: c.textSecondary),
        floatingLabelStyle:
            const TextStyle(color: AppColors.primary, fontSize: 13),
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.red, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.red, fontSize: 12),
      ),

      textTheme: TextTheme(
        headlineLarge: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 32,
            letterSpacing: -0.5),
        headlineMedium: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 26,
            letterSpacing: -0.3),
        headlineSmall: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 22),
        titleLarge: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18),
        titleMedium: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 16),
        titleSmall: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14),
        bodyLarge:
            TextStyle(color: c.textPrimary, fontSize: 16, height: 1.5),
        bodyMedium:
            TextStyle(color: c.textSecondary, fontSize: 14),
        bodySmall:
            TextStyle(color: c.textSecondary, fontSize: 12),
        labelLarge: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          textStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: c.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: c.surfaceHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          color: c.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(
          color: c.textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),

      dividerTheme: DividerThemeData(
          color: c.divider, thickness: 1, space: 1),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceHigh,
        contentTextStyle:
            TextStyle(color: c.textPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
      ),

      iconTheme: IconThemeData(color: c.textSecondary, size: 24),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : Colors.transparent),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: BorderSide(color: c.divider, width: 1.5),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}
