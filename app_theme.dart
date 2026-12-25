import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppColors {
  static const Color emerald = Color(0xFF0F4C3A);
  static const Color cream = Color(0xFFFAF8F2);
  static const Color gold = Color(0xFFC9A24D);
  static const Color textDark = Color(0xFF1C2522);
  static const Color darkBackground = Color(0xFF121917);
  static const Color darkSurface = Color(0xFF1A2421);

  // ألوان ذهبية هادئة ومريحة للعين (اختيارية)
  static const Color softGoldBackground = Color(0xFFF6EEDB);
  static const Color softGoldSurface = Color(0xFFEDE2C7);
  static const Color softGoldTextOnLight = Color(0xFF7B5816);
  static const Color softGoldTextOnDark = Color(0xFFDCC07C);
}

enum AppBgMode { system, light, dark, softGold }

enum AppFontStyle { cairo, ruqaa, amiri }

class AppThemeSettings {
  final AppBgMode bgMode;
  final bool softGoldText;
  final AppFontStyle fontStyle;

  const AppThemeSettings({
    this.bgMode = AppBgMode.system,
    this.softGoldText = false,
    this.fontStyle = AppFontStyle.cairo,
  });

  String get fontFamilyName {
    switch (fontStyle) {
      case AppFontStyle.cairo:
        return 'Cairo';
      case AppFontStyle.ruqaa:
        return 'ArefRuqaa';
      case AppFontStyle.amiri:
        return 'Amiri';
    }
  }

  AppThemeSettings copyWith({
    AppBgMode? bgMode,
    bool? softGoldText,
    AppFontStyle? fontStyle,
  }) {
    return AppThemeSettings(
      bgMode: bgMode ?? this.bgMode,
      softGoldText: softGoldText ?? this.softGoldText,
      fontStyle: fontStyle ?? this.fontStyle,
    );
  }
}

class ThemeController {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  final ValueNotifier<AppThemeSettings> notifier =
      ValueNotifier(const AppThemeSettings());

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('theme_bg_mode') ?? 0;
    final goldText = prefs.getBool('theme_soft_gold_text') ?? false;
    final fontIndex = prefs.getInt('theme_font_style') ?? 0;
    final safeMode = modeIndex.clamp(0, AppBgMode.values.length - 1);
    final safeFont = fontIndex.clamp(0, AppFontStyle.values.length - 1);
    notifier.value = AppThemeSettings(
      bgMode: AppBgMode.values[safeMode],
      softGoldText: goldText,
      fontStyle: AppFontStyle.values[safeFont],
    );
  }

  Future<void> setBgMode(AppBgMode mode) async {
    notifier.value = notifier.value.copyWith(bgMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_bg_mode', mode.index);
  }

  Future<void> setSoftGoldText(bool enabled) async {
    notifier.value = notifier.value.copyWith(softGoldText: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('theme_soft_gold_text', enabled);
  }

  Future<void> setFontStyle(AppFontStyle font) async {
    notifier.value = notifier.value.copyWith(fontStyle: font);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_font_style', font.index);
  }
}

class AppTheme {
  static ThemeData buildLightTheme({
    required bool isSoftGoldBg,
    required bool useSoftGoldText,
    required String fontFamily,
  }) {
    final bg = isSoftGoldBg ? AppColors.softGoldBackground : AppColors.cream;
    final surface = isSoftGoldBg ? AppColors.softGoldSurface : Colors.white;
    final bodyColor =
        useSoftGoldText ? AppColors.softGoldTextOnLight : AppColors.textDark;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      fontFamilyFallback: const <String>['Amiri'],
      scaffoldBackgroundColor: bg,
      cardColor: surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.emerald,
        primary: AppColors.emerald,
        secondary: AppColors.gold,
        surface: surface,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.emerald,
        foregroundColor: AppColors.cream,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: bodyColor,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: bodyColor, height: 1.6),
        bodyMedium: TextStyle(color: bodyColor, height: 1.5),
        titleMedium: TextStyle(color: bodyColor, fontWeight: FontWeight.w600),
      ),
    );
  }

  static ThemeData buildDarkTheme({
    required bool useSoftGoldText,
    required String fontFamily,
  }) {
    final bodyColor =
        useSoftGoldText ? AppColors.softGoldTextOnDark : AppColors.cream;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      fontFamilyFallback: const <String>['Amiri'],
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkSurface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.emerald,
        primary: AppColors.emerald,
        secondary: AppColors.gold,
        surface: AppColors.darkSurface,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.cream,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: bodyColor,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: bodyColor, height: 1.6),
        bodyMedium: TextStyle(color: bodyColor, height: 1.5),
        titleMedium: TextStyle(color: bodyColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
