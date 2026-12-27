import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'talbytk_brand_assets.dart';

/// Reusable looping brand loader featuring the Talbytk mark with a dual-tone
/// orbital arc and subtle breathing scale.
class TalbytkLogoLoader extends StatefulWidget {
  const TalbytkLogoLoader({
    super.key,
    this.size = 64,
    this.message,
    this.strokeWidth = 3.0,
  });

  /// Compact inline variant sized for buttons, cards, or list footers.
  const TalbytkLogoLoader.compact({
    super.key,
    this.size = 34,
    this.message,
    this.strokeWidth = 2.2,
  });

  final double size;
  final String? message;
  final double strokeWidth;

  @override
  State<TalbytkLogoLoader> createState() => _TalbytkLogoLoaderState();
}

class _TalbytkLogoLoaderState extends State<TalbytkLogoLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.25;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = Semantics(
      label: widget.message ?? 'جارٍ التحميل',
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            final pulse = 0.94 + 0.06 * (0.5 + 0.5 * math.sin(t * 2 * math.pi));

            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: t * 2 * math.pi,
                  child: CustomPaint(
                    size: Size.square(widget.size),
                    painter: _DualArcLoaderPainter(
                      strokeWidth: widget.strokeWidth,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: pulse,
                  child: child,
                ),
              ],
            );
          },
          child: Padding(
            padding: EdgeInsets.all(widget.size * 0.22),
            child: Image.asset(
              TalbytkBrand.logoMark,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );

    if (widget.message == null) {
      return Center(child: loader);
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          loader,
          const SizedBox(height: 14),
          Text(
            widget.message!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: TalbytkBrand.navy.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}

class _DualArcLoaderPainter extends CustomPainter {
  const _DualArcLoaderPainter({required this.strokeWidth});

  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = strokeWidth / 2;
    final arcRect = rect.deflate(inset);

    final trackPaint = Paint()
      ..color = TalbytkBrand.navy.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(arcRect, trackPaint);

    final redArc = Paint()
      ..color = TalbytkBrand.red
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 0.62, false, redArc);

    final navyArc = Paint()
      ..color = TalbytkBrand.navy
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawArc(arcRect, math.pi / 2, math.pi * 0.42, false, navyArc);
  }

  @override
  bool shouldRepaint(covariant _DualArcLoaderPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth;
  }
}
