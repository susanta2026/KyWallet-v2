import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Kartu / permukaan Liquid Glass yang lebih tebal dan tegas di mode terang & gelap.
class ThickLiquidGlass extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool enableHaptic;

  const ThickLiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 24,
    this.tintColor,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.enableHaptic = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);
    final tint = tintColor ??
        (isDark ? const Color(0xFF8B5CF6) : const Color(0xFF0EA5E9));

    final glassBox = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Stack(
          children: [
            Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          Colors.white.withValues(alpha: 0.18),
                          tint.withValues(alpha: 0.14),
                          Colors.black.withValues(alpha: 0.42),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.76),
                          tint.withValues(alpha: 0.14),
                          Colors.white.withValues(alpha: 0.46),
                        ],
                ),
                border: Border.all(
                  width: 1.5,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.36)
                      : Colors.white.withValues(alpha: 0.96),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.48 : 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: child,
            ),
            // Kilau pantulan cahaya di sisi atas kaca
            Positioned(
              top: 0,
              left: 18,
              right: 18,
              child: IgnorePointer(
                child: Container(
                  height: 2.2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: isDark ? 0.65 : 0.92),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final interactive = onTap == null
        ? glassBox
        : LiquidPressEffect(
            borderRadius: borderRadius,
            enableHaptic: enableHaptic,
            onTap: onTap!,
            child: glassBox,
          );

    if (margin == null) return interactive;
    return Padding(padding: margin!, child: interactive);
  }
}

/// Efek klik / tekan yang lebih terasa (menyusut saat ditekan + memantul halus).
class LiquidPressEffect extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double borderRadius;
  final double pressedScale;
  final bool enableHaptic;

  const LiquidPressEffect({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = 20,
    this.pressedScale = 0.96,
    this.enableHaptic = true,
  });

  @override
  State<LiquidPressEffect> createState() => _LiquidPressEffectState();
}

class _LiquidPressEffectState extends State<LiquidPressEffect> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value || !mounted) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {
        _setPressed(false);
        if (widget.enableHaptic) {
          HapticFeedback.lightImpact();
        }
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(borderRadius: radius),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Transisi perpindahan antar menu / tab yang lebih halus.
class LiquidMenuSwitcher extends StatelessWidget {
  final int currentIndex;
  final Widget child;
  final Duration duration;

  const LiquidMenuSwitcher({
    super.key,
    required this.currentIndex,
    required this.child,
    this.duration = const Duration(milliseconds: 280),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (incoming, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0.03, 0.015),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slide,
            child: incoming,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(currentIndex),
        child: child,
      ),
    );
  }
}

/// Route halaman dengan transisi geser & fade yang halus.
Route<T> liquidMenuRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final offset = Tween<Offset>(
        begin: const Offset(0.05, 0.02),
        end: Offset.zero,
      ).animate(curved);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: offset,
          child: child,
        ),
      );
    },
  );
}

/// Latar belakang berdimensi untuk mempertegas pembiasan efek Liquid Glass.
class LiquidBackdrop extends StatelessWidget {
  final Color accentColor;
  final Widget child;

  const LiquidBackdrop({
    super.key,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark ? AppColors.purple : AppColors.pink;

    return Stack(
      children: [
        Positioned(
          top: -70,
          right: -50,
          child: IgnorePointer(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accentColor.withValues(alpha: isDark ? 0.34 : 0.24),
                    accentColor.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          left: -70,
          child: IgnorePointer(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    secondary.withValues(alpha: isDark ? 0.28 : 0.20),
                    secondary.withValues(alpha: 0),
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
