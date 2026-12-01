import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/icons.dart';

const List<IconData> kExpandedCategoryIcons = [
  Icons.restaurant_rounded,
  Icons.local_cafe_rounded,
  Icons.fastfood_rounded,
  Icons.local_grocery_store_rounded,
  Icons.shopping_bag_rounded,
  Icons.checkroom_rounded,
  Icons.directions_car_rounded,
  Icons.two_wheeler_rounded,
  Icons.directions_bus_rounded,
  Icons.train_rounded,
  Icons.flight_rounded,
  Icons.local_gas_station_rounded,
  Icons.bolt_rounded,
  Icons.water_drop_rounded,
  Icons.wifi_rounded,
  Icons.phone_android_rounded,
  Icons.home_rounded,
  Icons.build_rounded,
  Icons.medical_services_rounded,
  Icons.fitness_center_rounded,
  Icons.school_rounded,
  Icons.menu_book_rounded,
  Icons.sports_esports_rounded,
  Icons.movie_rounded,
  Icons.music_note_rounded,
  Icons.card_giftcard_rounded,
  Icons.savings_rounded,
  Icons.account_balance_wallet_rounded,
  Icons.account_balance_rounded,
  Icons.credit_card_rounded,
  Icons.receipt_long_rounded,
  Icons.work_rounded,
  Icons.storefront_rounded,
  Icons.trending_up_rounded,
  Icons.pets_rounded,
  Icons.child_care_rounded,
  Icons.favorite_rounded,
  Icons.flight_takeoff_rounded,
  Icons.local_pharmacy_rounded,
  Icons.cleaning_services_rounded,
  Icons.chair_rounded,
  Icons.spa_rounded,
  Icons.celebration_rounded,
  Icons.more_horiz_rounded,
];

const List<Color> kLiquidColorPalette = [
  Color(0xFF7C3AED),
  Color(0xFF9333EA),
  Color(0xFFC026D3),
  Color(0xFFEC4899),
  Color(0xFFF43F5E),
  Color(0xFFEF4444),
  Color(0xFFF97316),
  Color(0xFFF59E0B),
  Color(0xFFEAB308),
  Color(0xFF84CC16),
  Color(0xFF10B981),
  Color(0xFF14B8A6),
  Color(0xFF06B6D4),
  Color(0xFF0EA5E9),
  Color(0xFF3B82F6),
  Color(0xFF6366F1),
  Color(0xFF8B5CF6),
  Color(0xFF64748B),
  Color(0xFF334155),
  Color(0xFF111827),
];

int matchNearestColorIndex(Color target) {
  var bestIdx = 0;
  var bestScore = double.infinity;
  for (var i = 0; i < kCategoryColors.length; i++) {
    final c = colorAt(i);
    final score = (c.r - target.r).abs() +
        (c.g - target.g).abs() +
        (c.b - target.b).abs();
    if (score < bestScore) {
      bestScore = score;
      bestIdx = i;
    }
  }
  return bestIdx;
}

int matchNearestIconIndex(IconData target) {
  for (var i = 0; i < kCategoryIcons.length; i++) {
    if (iconAt(i).codePoint == target.codePoint) {
      return i;
    }
  }
  return 0;
}

class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.blurSigma = 16,
    this.tintColor,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseGlass = tintColor ??
        (isDark
            ? Colors.white.withAlpha(24)
            : Colors.white.withAlpha(175));
    final highlightTop = isDark
        ? Colors.white.withAlpha(75)
        : Colors.white.withAlpha(220);
    final highlightBottom = isDark
        ? Colors.white.withAlpha(14)
        : Colors.white.withAlpha(65);

    final radius = BorderRadius.circular(borderRadius);

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseGlass.withAlpha(
                  (baseGlass.a * 255).round().clamp(18, 235),
                ),
                baseGlass.withAlpha(
                  ((baseGlass.a * 255).round() * 0.72).round().clamp(12, 220),
                ),
              ],
            ),
            border: Border.all(
              width: 1.1,
              color: highlightTop,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 48 : 16),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: highlightBottom,
                blurRadius: 1,
                spreadRadius: -1,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap!();
          },
          child: content,
        ),
      );
    }

    return content;
  }
}

class LiquidGlassBackground extends StatelessWidget {
  final Widget child;
  final Color accentColor;

  const LiquidGlassBackground({
    super.key,
    required this.child,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = HSLColor.fromColor(accentColor)
        .withHue((HSLColor.fromColor(accentColor).hue + 48) % 360)
        .toColor();

    return Stack(
      children: [
        Positioned(
          top: -70,
          right: -50,
          child: IgnorePointer(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accentColor.withAlpha(isDark ? 68 : 52),
                    accentColor.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 90,
          left: -70,
          child: IgnorePointer(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    secondaryColor.withAlpha(isDark ? 56 : 42),
                    secondaryColor.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class LiquidAnimatedBudgetBar extends StatelessWidget {
  final double ratio;
  final Color normalColor;
  final Color warningColor;
  final Color dangerColor;
  final double alertThreshold;

  const LiquidAnimatedBudgetBar({
    super.key,
    required this.ratio,
    required this.normalColor,
    this.warningColor = const Color(0xFFF59E0B),
    this.dangerColor = const Color(0xFFEF4444),
    this.alertThreshold = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    final activeColor = ratio >= 1.0
        ? dangerColor
        : (ratio >= alertThreshold ? warningColor : normalColor);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Container(
          height: 10,
          decoration: BoxDecoration(
            color: activeColor.withAlpha(32),
            borderRadius: BorderRadius.circular(99),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(99),
                boxShadow: [
                  BoxShadow(
                    color: activeColor.withAlpha(90),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Future<dynamic> showLiquidChoiceSheet({
  required BuildContext context,
  required String title,
  String? subtitle,
  required List<dynamic> items,
  required String Function(dynamic item) titleBuilder,
  String Function(dynamic item)? subtitleBuilder,
  IconData Function(dynamic item)? iconBuilder,
  Color Function(dynamic item)? colorBuilder,
  required bool Function(dynamic item) isSelected,
}) {
  return showModalBottomSheet<dynamic>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: LiquidGlassSurface(
            borderRadius: 28,
            blurSigma: 20,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withAlpha(90),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.55,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      final selected = isSelected(item);
                      final itemColor =
                          colorBuilder?.call(item) ?? theme.colorScheme.primary;
                      final itemIcon = iconBuilder?.call(item);

                      return AnimatedScale(
                        scale: selected ? 1.01 : 0.99,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: selected
                                ? itemColor.withAlpha(36)
                                : theme.colorScheme.surface.withAlpha(95),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? itemColor.withAlpha(180)
                                  : Colors.white.withAlpha(45),
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            leading: itemIcon != null
                                ? Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: itemColor.withAlpha(34),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(itemIcon, color: itemColor),
                                  )
                                : null,
                            title: Text(
                              titleBuilder(item),
                              style: TextStyle(
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                            subtitle: subtitleBuilder != null
                                ? Text(subtitleBuilder(item))
                                : null,
                            trailing: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: selected
                                  ? Icon(
                                      Icons.check_circle_rounded,
                                      key: const ValueKey('active'),
                                      color: itemColor,
                                    )
                                  : const SizedBox(
                                      key: ValueKey('inactive'),
                                      width: 24,
                                    ),
                            ),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.of(ctx).pop(item);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<int?> showLiquidIconPickerSheet({
  required BuildContext context,
  required int selectedIconIndex,
  required Color accentColor,
}) {
  final combined = <IconData>[
    for (var i = 0; i < kCategoryIcons.length; i++) iconAt(i),
    ...kExpandedCategoryIcons,
  ];

  final uniqueIcons = <IconData>[];
  final seen = <int>{};
  for (final ic in combined) {
    if (seen.add(ic.codePoint)) {
      uniqueIcons.add(ic);
    }
  }

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      var currentCode = iconAt(selectedIconIndex).codePoint;

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: LiquidGlassSurface(
                borderRadius: 28,
                blurSigma: 20,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.68,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurfaceVariant.withAlpha(90),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: accentColor.withAlpha(38),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: accentColor.withAlpha(110),
                              ),
                            ),
                            child: Icon(
                              IconData(currentCode, fontFamily: 'MaterialIcons'),
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pilih Logo Kategori',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${uniqueIcons.length} logo tersedia',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                          ),
                          itemCount: uniqueIcons.length,
                          itemBuilder: (_, index) {
                            final ic = uniqueIcons[index];
                            final isSelected = ic.codePoint == currentCode;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                setSheetState(() => currentCode = ic.codePoint);
                                Future.delayed(
                                  const Duration(milliseconds: 140),
                                  () {
                                    if (ctx.mounted) {
                                      Navigator.of(ctx)
                                          .pop(matchNearestIconIndex(ic));
                                    }
                                  },
                                );
                              },
                              child: AnimatedScale(
                                scale: isSelected ? 1.08 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutBack,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? accentColor.withAlpha(42)
                                        : theme.colorScheme.surface
                                            .withAlpha(90),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? accentColor
                                          : Colors.white.withAlpha(45),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Icon(
                                    ic,
                                    color: isSelected
                                        ? accentColor
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Future<int?> showLiquidColorPickerSheet({
  required BuildContext context,
  required int selectedColorIndex,
  IconData? previewIcon,
}) {
  final startColor = colorAt(selectedColorIndex);
  final startHsl = HSLColor.fromColor(startColor);

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      var pickedColor = startColor;
      var hue = startHsl.hue;
      var lightness = startHsl.lightness.clamp(0.35, 0.65);

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: LiquidGlassSurface(
                borderRadius: 28,
                blurSigma: 20,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurfaceVariant.withAlpha(90),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: pickedColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: pickedColor.withAlpha(110),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            previewIcon ?? Icons.auto_awesome_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Warna Fleksibel',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Pilih swatch atau geser hue & kecerahan',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final c in kLiquidColorPalette)
                          Builder(
                            builder: (_) {
                              final selected =
                                  c.toARGB32() == pickedColor.toARGB32();
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  final hsl = HSLColor.fromColor(c);
                                  setSheetState(() {
                                    pickedColor = c;
                                    hue = hsl.hue;
                                    lightness =
                                        hsl.lightness.clamp(0.35, 0.65);
                                  });
                                },
                                child: AnimatedScale(
                                  scale: selected ? 1.12 : 1.0,
                                  duration: const Duration(milliseconds: 160),
                                  curve: Curves.easeOutBack,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: c,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? Colors.white
                                            : Colors.white.withAlpha(70),
                                        width: selected ? 2.5 : 1,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Spektrum Warna',
                      style: theme.textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: hue,
                      min: 0,
                      max: 360,
                      activeColor: pickedColor,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() {
                          hue = val;
                          pickedColor = HSLColor.fromAHSL(
                            1.0,
                            hue,
                            0.78,
                            lightness,
                          ).toColor();
                        });
                      },
                    ),
                    Text(
                      'Kecerahan',
                      style: theme.textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: lightness,
                      min: 0.35,
                      max: 0.65,
                      activeColor: pickedColor,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() {
                          lightness = val;
                          pickedColor = HSLColor.fromAHSL(
                            1.0,
                            hue,
                            0.78,
                            lightness,
                          ).toColor();
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: pickedColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(ctx)
                              .pop(matchNearestColorIndex(pickedColor));
                        },
                        child: const Text(
                          'Terapkan Warna',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
