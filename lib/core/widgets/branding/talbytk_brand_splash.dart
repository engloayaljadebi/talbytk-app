import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'talbytk_brand_assets.dart';

/// Choreographed brand opening animation built from the layered Talbytk logo.
///
/// The red swoosh and navy curve glide in from opposite directions, lock into
/// the iconic mark, catch a soft diagonal sheen, and reveal the wordmark.
class TalbytkBrandSplash extends StatefulWidget {
  const TalbytkBrandSplash({
    super.key,
    this.statusMessage,
    this.markSize = 156,
    this.wordmarkWidth = 176,
    this.showProgressIndicator = true,
    this.onCompleted,
  });

  final String? statusMessage;
  final double markSize;
  final double wordmarkWidth;
  final bool showProgressIndicator;
  final VoidCallback? onCompleted;

  @override
  State<TalbytkBrandSplash> createState() => _TalbytkBrandSplashState();
}

class _TalbytkBrandSplashState extends State<TalbytkBrandSplash>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;

  late final Animation<double> _redSlide;
  late final Animation<double> _redOpacity;
  late final Animation<double> _navySlide;
  late final Animation<double> _navyOpacity;
  late final Animation<double> _markSettle;
  late final Animation<double> _sheenPosition;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _wordmarkOffset;
  late final Animation<double> _footerOpacity;

  bool _started = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCompleted?.call();
      }
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _redSlide = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.48, curve: Curves.easeOutCubic),
    );
    _redOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );

    _navySlide = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.10, 0.54, curve: Curves.easeOutCubic),
    );
    _navyOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.10, 0.34, curve: Curves.easeOut),
    );

    _markSettle = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.90,
          end: 1.045,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.045,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 40,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.16, 0.66),
      ),
    );

    _sheenPosition = Tween<double>(begin: -1.4, end: 1.6).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.50, 0.86, curve: Curves.easeInOut),
      ),
    );

    _wordmarkOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.46, 0.80, curve: Curves.easeOut),
    );
    _wordmarkOffset = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.46, 0.84, curve: Curves.easeOutCubic),
      ),
    );

    _footerOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _introController.value = 1.0;
      widget.onCompleted?.call();
    } else {
      _introController.forward();
      _pulseController.repeat();
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: widget.statusMessage ?? 'طلبيتك',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([_introController, _pulseController]),
            builder: (context, _) {
              final redDx = (1.0 - _redSlide.value) * 34.0;
              final redDy = (1.0 - _redSlide.value) * -28.0;
              final navyDx = (1.0 - _navySlide.value) * -32.0;
              final navyDy = (1.0 - _navySlide.value) * 26.0;
              final glowPulse = 0.5 + 0.5 * math.sin(_pulseController.value * 2 * math.pi);

              return SizedBox.square(
                dimension: widget.markSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Subtle ambient halo behind the mark.
                    Container(
                      width: widget.markSize * (0.72 + glowPulse * 0.08),
                      height: widget.markSize * (0.72 + glowPulse * 0.08),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            TalbytkBrand.red.withValues(alpha: 0.09 + glowPulse * 0.04),
                            TalbytkBrand.red.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: _markSettle.value,
                      child: ShaderMask(
                        blendMode: BlendMode.srcATop,
                        shaderCallback: (bounds) {
                          final pos = _sheenPosition.value;
                          return LinearGradient(
                            begin: Alignment(pos - 0.55, -0.8),
                            end: Alignment(pos + 0.55, 0.8),
                            colors: const [
                              Colors.transparent,
                              Color(0x00FFFFFF),
                              Color(0x88FFFFFF),
                              Color(0x00FFFFFF),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.30, 0.50, 0.70, 1.0],
                          ).createShader(bounds);
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Opacity(
                              opacity: _navyOpacity.value,
                              child: Transform.translate(
                                offset: Offset(navyDx, navyDy),
                                child: Image.asset(
                                  TalbytkBrand.logoMarkNavy,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: _redOpacity.value,
                              child: Transform.translate(
                                offset: Offset(redDx, redDy),
                                child: Image.asset(
                                  TalbytkBrand.logoMarkRed,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _introController,
            builder: (context, child) {
              return Opacity(
                opacity: _wordmarkOpacity.value,
                child: Transform.translate(
                  offset: Offset(0, _wordmarkOffset.value),
                  child: child,
                ),
              );
            },
            child: Image.asset(
              TalbytkBrand.logoWordmark,
              width: widget.wordmarkWidth,
              fit: BoxFit.contain,
              semanticLabel: 'طلبيتك Talbytk',
            ),
          ),
          if (widget.showProgressIndicator || widget.statusMessage != null) ...[
            const SizedBox(height: 28),
            FadeTransition(
              opacity: _footerOpacity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.showProgressIndicator)
                    _SplashDotProgress(controller: _pulseController),
                  if (widget.statusMessage != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      widget.statusMessage!,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: TalbytkBrand.navy.withValues(alpha: 0.72),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SplashDotProgress extends StatelessWidget {
  const _SplashDotProgress({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (controller.value - index * 0.16) % 1.0;
            final wave = math.sin(phase * 2 * math.pi);
            final active = (wave + 1) / 2;
            final size = 6.0 + active * 3.0;
            final color = index == 1 ? TalbytkBrand.red : TalbytkBrand.navy;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.35 + active * 0.65),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
