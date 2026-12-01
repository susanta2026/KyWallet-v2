import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'controllers/app_controller.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(
    ChangeNotifierProvider<AppController>(
      create: (_) => AppController()..load(),
      child: const KyWalletApp(),
    ),
  );
}

class KyWalletApp extends StatelessWidget {
  const KyWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final settings = controller.settings;
    final themeSpec = controller.activeThemeSpec;
    final accent = accentColorAt(settings.accentColorIndex);

    return MaterialApp(
      title: 'KyWallet',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: buildTheme(
        seedColor: accent,
        scaffoldBg: themeSpec.lightBg,
      ),
      darkTheme: buildDarkTheme(
        seedColor: accent,
        scaffoldBg: themeSpec.darkBg,
        cardBg: themeSpec.darkCard,
      ),
      home: const SplashScreen(),
    );
  }
}
