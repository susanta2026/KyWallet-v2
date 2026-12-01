import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const Color purple = Color(0xFF6C4DF6);
  static const Color blue = Color(0xFF3B82F6);
  static const Color teal = Color(0xFF14B8A6);
  static const Color pink = Color(0xFFEC4899);
  static const Color orange = Color(0xFFFB923C);
  static const Color green = Color(0xFF22C55E);
  static const Color yellow = Color(0xFFF5B301);
  static const Color red = Color(0xFFEF4444);
  static const Color bg = Color(0xFFF5F3FF);
  static const Color darkBg = Color(0xFF110F1F);
  static const Color darkCard = Color(0xFF1B1830);
  static const Color ink = Color(0xFF1F1B3A);
  static const Color muted = Color(0xFF7C7A96);
}

enum AppThemePreset {
  liquidGlass,
  cyberNeon,
  minimalist,
  animeGirl,
  animeBoy,
  classic,
  gaming,
  doll,
  bubuDudu,
  nailong,
}

class ThemePresetSpec {
  final AppThemePreset preset;
  final String id;
  final String name;
  final String tagline;
  final Color primaryColor;
  final Color secondaryColor;
  final Color lightBg;
  final Color darkBg;
  final Color darkCard;
  final Color lightInk;
  final Color darkInk;
  final Color wallpaperTopOrb;
  final Color wallpaperBottomOrb;
  final IconData badgeIcon;

  const ThemePresetSpec({
    required this.preset,
    required this.id,
    required this.name,
    required this.tagline,
    required this.primaryColor,
    required this.secondaryColor,
    required this.lightBg,
    required this.darkBg,
    required this.darkCard,
    required this.lightInk,
    required this.darkInk,
    required this.wallpaperTopOrb,
    required this.wallpaperBottomOrb,
    required this.badgeIcon,
  });

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      );
}

class AppThemeIcons {
  final IconData dashboard;
  final IconData dashboardOutlined;
  final IconData transactions;
  final IconData transactionsOutlined;
  final IconData budget;
  final IconData budgetOutlined;
  final IconData report;
  final IconData reportOutlined;
  final IconData settings;
  final IconData settingsOutlined;
  final IconData wallet;
  final IconData category;
  final IconData income;
  final IconData expense;
  final IconData spark;

  const AppThemeIcons({
    required this.dashboard,
    required this.dashboardOutlined,
    required this.transactions,
    required this.transactionsOutlined,
    required this.budget,
    required this.budgetOutlined,
    required this.report,
    required this.reportOutlined,
    required this.settings,
    required this.settingsOutlined,
    required this.wallet,
    required this.category,
    required this.income,
    required this.expense,
    required this.spark,
  });
}

const List<ThemePresetSpec> kThemePresets = [
  ThemePresetSpec(
    preset: AppThemePreset.liquidGlass,
    id: 'liquid_glass',
    name: 'Liquid Glass',
    tagline: 'Kaca bening berlapis & kilau tepi',
    primaryColor: Color(0xFF0EA5E9),
    secondaryColor: Color(0xFF6C4DF6),
    lightBg: Color(0xFFF0F7FF),
    darkBg: Color(0xFF0D1322),
    darkCard: Color(0xFF172036),
    lightInk: Color(0xFF0F172A),
    darkInk: Color(0xFFF8FAFC),
    wallpaperTopOrb: Color(0xFF38BDF8),
    wallpaperBottomOrb: Color(0xFF8B5CF6),
    badgeIcon: Icons.water_drop_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.cyberNeon,
    id: 'cyber_neon',
    name: 'Cyber Neon',
    tagline: 'Kontras tinggi ungu, magenta & merah',
    primaryColor: Color(0xFFD946EF),
    secondaryColor: Color(0xFFEF4444),
    lightBg: Color(0xFFFDF2FF),
    darkBg: Color(0xFF0A0812),
    darkCard: Color(0xFF161026),
    lightInk: Color(0xFF180E24),
    darkInk: Color(0xFFFDF4FF),
    wallpaperTopOrb: Color(0xFFE879F9),
    wallpaperBottomOrb: Color(0xFFEF4444),
    badgeIcon: Icons.bolt_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.minimalist,
    id: 'minimalist',
    name: 'Minimalis Bersih',
    tagline: 'Tenang, rapi & fokus ke angka',
    primaryColor: Color(0xFF334155),
    secondaryColor: Color(0xFF64748B),
    lightBg: Color(0xFFF8FAFC),
    darkBg: Color(0xFF101216),
    darkCard: Color(0xFF191C22),
    lightInk: Color(0xFF0F172A),
    darkInk: Color(0xFFF1F5F9),
    wallpaperTopOrb: Color(0xFF94A3B8),
    wallpaperBottomOrb: Color(0xFFCBD5E1),
    badgeIcon: Icons.crop_square_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.animeGirl,
    id: 'anime_girl',
    name: 'Anime Cewe',
    tagline: 'Pastel lembut pink, lavender & peach',
    primaryColor: Color(0xFFF472B6),
    secondaryColor: Color(0xFFC084FC),
    lightBg: Color(0xFFFFF5FA),
    darkBg: Color(0xFF19101D),
    darkCard: Color(0xFF26182C),
    lightInk: Color(0xFF281326),
    darkInk: Color(0xFFFDF2F8),
    wallpaperTopOrb: Color(0xFFF9A8D4),
    wallpaperBottomOrb: Color(0xFFD8B4FE),
    badgeIcon: Icons.favorite_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.animeBoy,
    id: 'anime_boy',
    name: 'Anime Cowo',
    tagline: 'Slate biru tua, perak & aksen tegas',
    primaryColor: Color(0xFF2563EB),
    secondaryColor: Color(0xFF06B6D4),
    lightBg: Color(0xFFF1F5F9),
    darkBg: Color(0xFF0B1120),
    darkCard: Color(0xFF141E33),
    lightInk: Color(0xFF0F172A),
    darkInk: Color(0xFFE2E8F0),
    wallpaperTopOrb: Color(0xFF3B82F6),
    wallpaperBottomOrb: Color(0xFF22D3EE),
    badgeIcon: Icons.shield_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.classic,
    id: 'classic',
    name: 'Klasik',
    tagline: 'Nuansa hangat kertas, cokelat & emas',
    primaryColor: Color(0xFF9A5B2A),
    secondaryColor: Color(0xFFD97706),
    lightBg: Color(0xFFFAF5EC),
    darkBg: Color(0xFF17120E),
    darkCard: Color(0xFF241C16),
    lightInk: Color(0xFF271B12),
    darkInk: Color(0xFFFAF3E8),
    wallpaperTopOrb: Color(0xFFD97706),
    wallpaperBottomOrb: Color(0xFFB45309),
    badgeIcon: Icons.account_balance_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.gaming,
    id: 'gaming',
    name: 'Gaming',
    tagline: 'Karbon gelap dengan aksen HUD tajam',
    primaryColor: Color(0xFF10B981),
    secondaryColor: Color(0xFFEF4444),
    lightBg: Color(0xFFECFDF5),
    darkBg: Color(0xFF090D10),
    darkCard: Color(0xFF121920),
    lightInk: Color(0xFF0B1914),
    darkInk: Color(0xFFECFDF5),
    wallpaperTopOrb: Color(0xFF10B981),
    wallpaperBottomOrb: Color(0xFF3B82F6),
    badgeIcon: Icons.sports_esports_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.doll,
    id: 'doll',
    name: 'Boneka',
    tagline: 'Ceria baby pink, krim & lilac',
    primaryColor: Color(0xFFEC4899),
    secondaryColor: Color(0xFFA855F7),
    lightBg: Color(0xFFFFF0F7),
    darkBg: Color(0xFF1B101A),
    darkCard: Color(0xFF2A1828),
    lightInk: Color(0xFF2B1024),
    darkInk: Color(0xFFFFF1F8),
    wallpaperTopOrb: Color(0xFFF472B6),
    wallpaperBottomOrb: Color(0xFFC084FC),
    badgeIcon: Icons.card_giftcard_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.bubuDudu,
    id: 'bubu_dudu',
    name: 'Bubu Dudu',
    tagline: 'Cokelat karamel & blush pink gemas',
    primaryColor: Color(0xFFC68B59),
    secondaryColor: Color(0xFFF48FB1),
    lightBg: Color(0xFFFFF8F3),
    darkBg: Color(0xFF171312),
    darkCard: Color(0xFF241D1B),
    lightInk: Color(0xFF2B1D16),
    darkInk: Color(0xFFFFF7F2),
    wallpaperTopOrb: Color(0xFFC68B59),
    wallpaperBottomOrb: Color(0xFFF48FB1),
    badgeIcon: Icons.pets_rounded,
  ),
  ThemePresetSpec(
    preset: AppThemePreset.nailong,
    id: 'nailong',
    name: 'Nailong',
    tagline: 'Kuning keemasan & oranye ceria',
    primaryColor: Color(0xFFFBBF24),
    secondaryColor: Color(0xFFF97316),
    lightBg: Color(0xFFFFFBEB),
    darkBg: Color(0xFF17140A),
    darkCard: Color(0xFF251F10),
    lightInk: Color(0xFF271E06),
    darkInk: Color(0xFFFFFBEB),
    wallpaperTopOrb: Color(0xFFFBBF24),
    wallpaperBottomOrb: Color(0xFFFB923C),
    badgeIcon: Icons.emoji_emotions_rounded,
  ),
];

ThemePresetSpec themePresetSpecFromId(String? id) {
  if (id == null) return kThemePresets.first;
  for (final spec in kThemePresets) {
    if (spec.id == id || spec.preset.name == id) {
      return spec;
    }
  }
  return kThemePresets.first;
}

ThemePresetSpec themePresetSpecAt(int index) {
  if (index < 0 || index >= kThemePresets.length) {
    return kThemePresets.first;
  }
  return kThemePresets[index];
}

AppThemeIcons iconsForThemePreset(AppThemePreset preset) {
  switch (preset) {
    case AppThemePreset.liquidGlass:
      return const AppThemeIcons(
        dashboard: Icons.dashboard_rounded,
        dashboardOutlined: Icons.dashboard_outlined,
        transactions: Icons.swap_horiz_rounded,
        transactionsOutlined: Icons.swap_vert_rounded,
        budget: Icons.savings_rounded,
        budgetOutlined: Icons.savings_outlined,
        report: Icons.pie_chart_rounded,
        reportOutlined: Icons.pie_chart_outline_rounded,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.account_balance_wallet_rounded,
        category: Icons.category_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.water_drop_rounded,
      );
    case AppThemePreset.cyberNeon:
      return const AppThemeIcons(
        dashboard: Icons.bolt_rounded,
        dashboardOutlined: Icons.bolt_outlined,
        transactions: Icons.sync_rounded,
        transactionsOutlined: Icons.sync_alt_rounded,
        budget: Icons.monetization_on_rounded,
        budgetOutlined: Icons.monetization_on_outlined,
        report: Icons.leaderboard_rounded,
        reportOutlined: Icons.leaderboard_outlined,
        settings: Icons.tune_rounded,
        settingsOutlined: Icons.tune_outlined,
        wallet: Icons.wallet_rounded,
        category: Icons.widgets_rounded,
        income: Icons.add_circle_rounded,
        expense: Icons.remove_circle_outline_rounded,
        spark: Icons.flash_on_rounded,
      );
    case AppThemePreset.minimalist:
      return const AppThemeIcons(
        dashboard: Icons.grid_view_rounded,
        dashboardOutlined: Icons.grid_view_outlined,
        transactions: Icons.receipt_long_rounded,
        transactionsOutlined: Icons.receipt_long_outlined,
        budget: Icons.account_balance_wallet_rounded,
        budgetOutlined: Icons.account_balance_wallet_outlined,
        report: Icons.bar_chart_rounded,
        reportOutlined: Icons.bar_chart_outlined,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.account_balance_wallet_outlined,
        category: Icons.category_outlined,
        income: Icons.add_circle_outline_rounded,
        expense: Icons.remove_circle_outline_rounded,
        spark: Icons.horizontal_rule_rounded,
      );
    case AppThemePreset.animeGirl:
      return const AppThemeIcons(
        dashboard: Icons.auto_awesome_rounded,
        dashboardOutlined: Icons.auto_awesome_outlined,
        transactions: Icons.favorite_rounded,
        transactionsOutlined: Icons.favorite_border_rounded,
        budget: Icons.savings_rounded,
        budgetOutlined: Icons.savings_outlined,
        report: Icons.donut_large_rounded,
        reportOutlined: Icons.donut_large_outlined,
        settings: Icons.tune_rounded,
        settingsOutlined: Icons.tune_outlined,
        wallet: Icons.account_balance_wallet_rounded,
        category: Icons.local_florist_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.favorite_rounded,
      );
    case AppThemePreset.animeBoy:
      return const AppThemeIcons(
        dashboard: Icons.shield_rounded,
        dashboardOutlined: Icons.shield_outlined,
        transactions: Icons.compare_arrows_rounded,
        transactionsOutlined: Icons.swap_horiz_rounded,
        budget: Icons.account_balance_wallet_rounded,
        budgetOutlined: Icons.account_balance_wallet_outlined,
        report: Icons.timeline_rounded,
        reportOutlined: Icons.show_chart_rounded,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.wallet_rounded,
        category: Icons.category_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.shield_rounded,
      );
    case AppThemePreset.classic:
      return const AppThemeIcons(
        dashboard: Icons.account_balance_rounded,
        dashboardOutlined: Icons.account_balance_outlined,
        transactions: Icons.menu_book_rounded,
        transactionsOutlined: Icons.menu_book_outlined,
        budget: Icons.paid_rounded,
        budgetOutlined: Icons.paid_outlined,
        report: Icons.analytics_rounded,
        reportOutlined: Icons.analytics_outlined,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.account_balance_rounded,
        category: Icons.bookmark_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.watch_later_rounded,
      );
    case AppThemePreset.gaming:
      return const AppThemeIcons(
        dashboard: Icons.sports_esports_rounded,
        dashboardOutlined: Icons.sports_esports_outlined,
        transactions: Icons.gamepad_rounded,
        transactionsOutlined: Icons.gamepad_outlined,
        budget: Icons.emoji_events_rounded,
        budgetOutlined: Icons.emoji_events_outlined,
        report: Icons.speed_rounded,
        reportOutlined: Icons.speed_outlined,
        settings: Icons.tune_rounded,
        settingsOutlined: Icons.tune_outlined,
        wallet: Icons.wallet_rounded,
        category: Icons.extension_rounded,
        income: Icons.add_circle_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.sports_esports_rounded,
      );
    case AppThemePreset.doll:
      return const AppThemeIcons(
        dashboard: Icons.card_giftcard_rounded,
        dashboardOutlined: Icons.card_giftcard_outlined,
        transactions: Icons.shopping_bag_rounded,
        transactionsOutlined: Icons.shopping_bag_outlined,
        budget: Icons.savings_rounded,
        budgetOutlined: Icons.savings_outlined,
        report: Icons.data_usage_rounded,
        reportOutlined: Icons.pie_chart_outline_rounded,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.wallet_giftcard_rounded,
        category: Icons.toys_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.card_giftcard_rounded,
      );
    case AppThemePreset.bubuDudu:
      return const AppThemeIcons(
        dashboard: Icons.pets_rounded,
        dashboardOutlined: Icons.pets_outlined,
        transactions: Icons.compare_arrows_rounded,
        transactionsOutlined: Icons.swap_horiz_rounded,
        budget: Icons.emoji_food_beverage_rounded,
        budgetOutlined: Icons.emoji_food_beverage_outlined,
        report: Icons.stacked_line_chart_rounded,
        reportOutlined: Icons.show_chart_rounded,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.wallet_giftcard_rounded,
        category: Icons.favorite_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.pets_rounded,
      );
    case AppThemePreset.nailong:
      return const AppThemeIcons(
        dashboard: Icons.emoji_emotions_rounded,
        dashboardOutlined: Icons.emoji_emotions_outlined,
        transactions: Icons.swap_horiz_rounded,
        transactionsOutlined: Icons.swap_vert_rounded,
        budget: Icons.savings_rounded,
        budgetOutlined: Icons.savings_outlined,
        report: Icons.pie_chart_rounded,
        reportOutlined: Icons.pie_chart_outline_rounded,
        settings: Icons.settings_rounded,
        settingsOutlined: Icons.settings_outlined,
        wallet: Icons.account_balance_wallet_rounded,
        category: Icons.sentiment_satisfied_alt_rounded,
        income: Icons.add_box_rounded,
        expense: Icons.remove_circle_rounded,
        spark: Icons.emoji_emotions_rounded,
      );
  }
}

class AccentChoice {
  final String name;
  final Color color;
  final Color secondary;

  const AccentChoice(this.name, this.color, this.secondary);
}

const List<AccentChoice> kAccentChoices = [
  AccentChoice('Ungu', AppColors.purple, AppColors.blue),
  AccentChoice('Biru', AppColors.blue, AppColors.teal),
  AccentChoice('Toska', AppColors.teal, AppColors.green),
  AccentChoice('Pink', AppColors.pink, AppColors.purple),
  AccentChoice('Oranye', AppColors.orange, AppColors.pink),
  AccentChoice('Hijau', AppColors.green, AppColors.teal),
  AccentChoice('Merah', AppColors.red, AppColors.orange),
  AccentChoice('Karamel', Color(0xFFC68B59), Color(0xFFF48FB1)),
  AccentChoice('Kuning Nailong', Color(0xFFFBBF24), Color(0xFFF97316)),
];

AccentChoice accentChoiceAt(int index) {
  if (index < 0 || index >= kAccentChoices.length) {
    return kAccentChoices.first;
  }
  return kAccentChoices[index];
}

Color accentColorAt(int index) => accentChoiceAt(index).color;

LinearGradient mainGradientFor(int accentIndex) {
  final choice = accentChoiceAt(accentIndex);
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [choice.color, choice.secondary],
  );
}

LinearGradient themedMainGradient(ThemePresetSpec spec, int accentIndex) {
  final accent = accentColorAt(accentIndex);
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [spec.primaryColor, accent, spec.secondaryColor],
  );
}

LinearGradient themedIncomeGradient(ThemePresetSpec spec) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [spec.primaryColor, AppColors.teal],
  );
}

LinearGradient themedExpenseGradient(ThemePresetSpec spec) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [spec.secondaryColor, AppColors.red],
  );
}

LinearGradient themedSavingsGradient(ThemePresetSpec spec) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [spec.secondaryColor, spec.primaryColor],
  );
}

const LinearGradient kMainGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.purple, AppColors.blue, AppColors.teal],
);

const LinearGradient kIncomeGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.teal, Color(0xFF06B6D4)],
);

const LinearGradient kExpenseGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.pink, AppColors.orange],
);

const LinearGradient kSavingsGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF8B5CF6), AppColors.pink],
);

const LinearGradient kDeficitGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.red, AppColors.pink],
);

const LinearGradient kSafeGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.teal, AppColors.green],
);

const List<BoxShadow> kSoftShadow = [
  BoxShadow(color: Color(0x1F6C4DF6), blurRadius: 20, offset: Offset(0, 8)),
];

ThemeData buildTheme({
  Color seedColor = AppColors.purple,
  Color? scaffoldBg,
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBg ?? AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

ThemeData buildDarkTheme({
  Color seedColor = AppColors.purple,
  Color? scaffoldBg,
  Color? cardBg,
}) {
  final surfaceColor = cardBg ?? AppColors.darkCard;
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.dark,
    surface: surfaceColor,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBg ?? AppColors.darkBg,
    cardColor: surfaceColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

/// hijau = aman, kuning = mendekati batas, merah = melebihi anggaran.
Color budgetColor(double ratio, {double warningRatio = 0.8}) {
  if (ratio > 1.0) return AppColors.red;
  if (ratio >= warningRatio) return AppColors.yellow;
  return AppColors.green;
}
```[cite: 1]
