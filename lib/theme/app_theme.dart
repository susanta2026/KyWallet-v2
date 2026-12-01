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

ThemeData buildTheme({Color seedColor = AppColors.purple}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

ThemeData buildDarkTheme({Color seedColor = AppColors.purple}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.dark,
    surface: AppColors.darkCard,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.darkBg,
    cardColor: AppColors.darkCard,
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
