import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../utils/icons.dart';

const List<IconData> _extraCategoryIcons = [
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
  Icons.local_pharmacy_rounded,
  Icons.cleaning_services_rounded,
  Icons.chair_rounded,
  Icons.spa_rounded,
  Icons.celebration_rounded,
  Icons.more_horiz_rounded,
];

const List<Color> _flexibleSwatches = [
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

int _closestColorIndex(Color target) {
  var bestIndex = 0;
  var bestDiff = double.infinity;
  for (var i = 0; i < kCategoryColors.length; i++) {
    final c = colorAt(i);
    final diff = (c.r - target.r).abs() +
        (c.g - target.g).abs() +
        (c.b - target.b).abs();
    if (diff < bestDiff) {
      bestDiff = diff;
      bestIndex = i;
    }
  }
  return bestIndex;
}

int _closestIconIndex(IconData target) {
  for (var i = 0; i < kCategoryIcons.length; i++) {
    if (iconAt(i).codePoint == target.codePoint) {
      return i;
    }
  }
  return 0;
}

Future<int?> showLiquidCategoryIconSheet({
  required BuildContext context,
  required int selectedIconIndex,
  required Color accentColor,
}) {
  final rawList = <IconData>[
    for (var i = 0; i < kCategoryIcons.length; i++) iconAt(i),
    ..._extraCategoryIcons,
  ];

  final uniqueIcons = <IconData>[];
  final seenCodes = <int>{};
  for (final ic in rawList) {
    if (seenCodes.add(ic.codePoint)) {
      uniqueIcons.add(ic);
    }
  }

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final inkColor = isDark ? Colors.white : AppColors.ink;
      final mutedColor = isDark ? Colors.white60 : AppColors.muted;
      var activeCode = iconAt(selectedIconIndex).codePoint;

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _PickerGlassCard(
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
                          color: mutedColor.withValues(alpha: 0.45),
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
                              color: accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Icon(
                              IconData(activeCode, fontFamily: 'MaterialIcons'),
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
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: inkColor,
                                  ),
                                ),
                                Text(
                                  '${uniqueIcons.length} pilihan ikon tersedia',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mutedColor,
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
                            final selected = ic.codePoint == activeCode;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                setSheetState(() => activeCode = ic.codePoint);
                                Future.delayed(
                                  const Duration(milliseconds: 130),
                                  () {
                                    if (ctx.mounted) {
                                      Navigator.of(ctx)
                                          .pop(_closestIconIndex(ic));
                                    }
                                  },
                                );
                              },
                              child: AnimatedScale(
                                scale: selected ? 1.08 : 1.0,
                                duration: const Duration(milliseconds: 170),
                                curve: Curves.easeOutBack,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 170),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? accentColor.withValues(alpha: 0.22)
                                        : (isDark
                                            ? Colors.white.withValues(alpha: 0.06)
                                            : Colors.white.withValues(alpha: 0.7)),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: selected
                                          ? accentColor
                                          : (isDark
                                              ? Colors.white.withValues(alpha: 0.14)
                                              : Colors.white.withValues(alpha: 0.9)),
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Icon(
                                    ic,
                                    color: selected ? accentColor : mutedColor,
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

Future<int?> showLiquidFlexibleColorSheet({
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
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final inkColor = isDark ? Colors.white : AppColors.ink;
      final mutedColor = isDark ? Colors.white60 : AppColors.muted;
      var chosen = startColor;
      var hue = startHsl.hue;
      var lightness = startHsl.lightness.clamp(0.35, 0.65);

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _PickerGlassCard(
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
                          color: mutedColor.withValues(alpha: 0.45),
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
                            color: chosen,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: chosen.withValues(alpha: 0.45),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            previewIcon ?? Icons.palette_rounded,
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
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: inkColor,
                                ),
                              ),
                              Text(
                                'Pilih warna atau geser spektrum & kecerahan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedColor,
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
                        for (final c in _flexibleSwatches)
                          Builder(
                            builder: (_) {
                              final selected = c.toARGB32() == chosen.toARGB32();
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  final hsl = HSLColor.fromColor(c);
                                  setSheetState(() {
                                    chosen = c;
                                    hue = hsl.hue;
                                    lightness = hsl.lightness.clamp(0.35, 0.65);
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
                                            : Colors.white.withValues(alpha: 0.45),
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
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                    Slider(
                      value: hue,
                      min: 0,
                      max: 360,
                      activeColor: chosen,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() {
                          hue = val;
                          chosen = HSLColor.fromAHSL(1.0, hue, 0.78, lightness)
                              .toColor();
                        });
                      },
                    ),
                    Text(
                      'Kecerahan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                    Slider(
                      value: lightness,
                      min: 0.35,
                      max: 0.65,
                      activeColor: chosen,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() {
                          lightness = val;
                          chosen = HSLColor.fromAHSL(1.0, hue, 0.78, lightness)
                              .toColor();
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: chosen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(ctx).pop(_closestColorIndex(chosen));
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

class _PickerGlassCard extends StatelessWidget {
  final Widget child;

  const _PickerGlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(28);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF1E2230).withValues(alpha: 0.9),
                      const Color(0xFF131620).withValues(alpha: 0.85),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.94),
                      Colors.white.withValues(alpha: 0.84),
                    ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.95),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
