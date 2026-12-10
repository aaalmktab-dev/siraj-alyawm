import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/home/main_shell.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.instance.load();
  await NotificationService.instance.init();
  runApp(const SirajAlYawmApp());
}

class SirajAlYawmApp extends StatelessWidget {
  const SirajAlYawmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeSettings>(
      valueListenable: ThemeController.instance.notifier,
      builder: (context, settings, _) {
        final ThemeMode themeMode;
        switch (settings.bgMode) {
          case AppBgMode.system:
            themeMode = ThemeMode.system;
            break;
          case AppBgMode.light:
          case AppBgMode.softGold:
            themeMode = ThemeMode.light;
            break;
          case AppBgMode.dark:
            themeMode = ThemeMode.dark;
            break;
        }

        return MaterialApp(
          title: 'سِراج اليوم',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildLightTheme(
            isSoftGoldBg: settings.bgMode == AppBgMode.softGold,
            useSoftGoldText: settings.softGoldText,
            fontFamily: settings.fontFamilyName,
          ),
          darkTheme: AppTheme.buildDarkTheme(
            useSoftGoldText: settings.softGoldText,
            fontFamily: settings.fontFamilyName,
          ),
          themeMode: themeMode,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const SplashScreen(
            nextScreen: MainShell(),
          ),
        );
      },
    );
  }
}
