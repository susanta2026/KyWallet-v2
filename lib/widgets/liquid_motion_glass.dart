import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Latar belakang cair berdimensi dengan animasi orb cahaya lembut
/// yang menyesuaikan tema aktif (termasuk Bubu Dudu & Nailong).
class LiquidBackdrop extends StatefulWidget {
  final Widget child;
  final Color accentColor;
  final Color? secondaryColor;

  const LiquidBackdrop({
    super.key,
    required this.child,
    required this.accentColor,
    this.secondaryColor,
  });

  @override
  State<LiquidBackdrop> createState() => _LiquidBackdropState();
}

class _LiquidBackdropState extends State<LiquidBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final secondColor =
        widget.secondaryColor ?? widget.accentColor.withValues(alpha: 0.72);

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: scaffoldBg),
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;
            final dx1 = math.sin(t * math.pi * 2) * 0.28;
            final dy1 = math.cos(t * math.pi) * 0.16;
            final dx2 = math.cos(t * math.pi * 2) * 0.30;
            final dy2 = math.sin(t * math.pi) * 0.18;

            return Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment(-0.55 + dx1, -0.68 + dy1),
                  child: _GlowOrb(
                    size: 270,
                    color: widget.accentColor.withValues(
                      alpha: isDark ? 0.34 : 0.28,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment(0.65 + dx2, -0.10 + dy2),
                  child: _GlowOrb(
                    size: 230,
                    color: secondColor.withValues(
                      alpha: isDark ? 0.28 : 0.22,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment(-0.25 - dx1 * 0.7, 0.72 - dy2 * 0.7),
                  child: _GlowOrb(
                    size: 250,
                    color: widget.accentColor.withValues(
                      alpha: isDark ? 0.24 : 0.18,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isDark
                              ? [
                                  scaffoldBg.withValues(alpha: 0.30),
                                  scaffoldBg.withValues(alpha: 0.74),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.32),
                                  scaffoldBg.withValues(alpha: 0.68),
                                ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 46, sigmaY: 46),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Kartu kaca cair tebal dengan kilau tepi (rim highlight) dan pembiasan lembut.
class ThickLiquidGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? tintColor;
  final VoidCallback? onTap;

  const ThickLiquidGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 24,
    this.tintColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = tintColor ?? Theme.of(context).colorScheme.primary;

    final card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      AppColors.darkCard.withValues(alpha: 0.82),
                      tint.withValues(alpha: 0.14),
                      const Color(0xFF100E1C).withValues(alpha: 0.78),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.86),
                      tint.withValues(alpha: 0.08),
                      Colors.white.withValues(alpha: 0.70),
                    ],
            ),
            border: Border.all(
              width: 1.25,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.24)
                  : Colors.white.withValues(alpha: 0.94),
            ),
            boxShadow: [
              BoxShadow(
                color: tint.withValues(alpha: isDark ? 0.22 : 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    final wrapped = margin != null ? Padding(padding: margin!, child: card) : card;
    if (onTap == null) return wrapped;
    return LiquidPressEffect(
      borderRadius: borderRadius,
      onTap: onTap,
      child: wrapped,
    );
  }
}

/// Efek tekan elastis + haptic feedback ringan untuk tombol dan kartu interaktif.
class LiquidPressEffect extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final double pressedScale;
  final bool enableHaptic;

  const LiquidPressEffect({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 20,
    this.pressedScale = 0.96,
    this.enableHaptic = true,
  });

  @override
  State<LiquidPressEffect> createState() => _LiquidPressEffectState();
}

class _LiquidPressEffectState extends State<LiquidPressEffect> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (widget.onTap == null || _pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) {
        _setPressed(false);
        if (widget.onTap != null) {
          if (widget.enableHaptic) HapticFeedback.lightImpact();
          widget.onTap!();
        }
      },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Transisi halus antar menu / tab dengan perpaduan fade dan slide ringan.
class LiquidMenuSwitcher extends StatelessWidget {
  final int currentIndex;
  final Widget child;
  final Duration duration;

  const LiquidMenuSwitcher({
    super.key,
    required this.currentIndex,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widget, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0.03, 0.015),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: widget),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(currentIndex),
        child: child,
      ),
    );
  }
}
