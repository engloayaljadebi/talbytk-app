import 'package:flutter/material.dart';

import 'skeleton_colors.dart';

/// Wrap one repeated skeleton group rather than individual placeholders.
///
/// Nested shimmer wrappers are rejected in debug builds; set inner templates'
/// animation to false when an outer group owns the animation.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({
    super.key,
    required this.child,
    this.animate = true,
    this.duration = const Duration(milliseconds: 1250),
    this.semanticsLabel = 'جارٍ التحميل',
  });

  final Widget child;
  final bool animate;
  final Duration duration;

  /// Override with the active locale's loading label when needed.
  final String semanticsLabel;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant SkeletonShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration != widget.duration && _controller != null) {
      _controller!.duration = widget.duration;
    }

    _syncAnimation();
  }

  void _syncAnimation() {
    if (!mounted) {
      return;
    }

    final shouldAnimate =
        widget.animate &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);

    if (shouldAnimate) {
      final controller = _controller ??= AnimationController(
        vsync: this,
        duration: widget.duration,
      );
      if (!controller.isAnimating) {
        controller.repeat();
      }
    } else {
      _controller?.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      context
              .getElementForInheritedWidgetOfExactType<
                _SkeletonShimmerScope
              >() ==
          null,
      'Use one SkeletonShimmer per repeated skeleton group. '
      'Set inner templates to animate: false when an outer group owns it.',
    );

    final controller = _controller;
    final shouldAnimate =
        widget.animate &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        controller?.isAnimating == true;

    if (!shouldAnimate || controller == null) {
      return _SkeletonShimmerScope(
        child: Semantics(
          label: widget.semanticsLabel,
          liveRegion: true,
          child: ExcludeSemantics(child: widget.child),
        ),
      );
    }

    return _SkeletonShimmerScope(
      child: Semantics(
        label: widget.semanticsLabel,
        liveRegion: true,
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final start = -1.5 + (3 * controller.value);

              return ShaderMask(
                blendMode: BlendMode.modulate,
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment(start, 0),
                  end: Alignment(start + 1, 0),
                  colors: SkeletonColors.shimmerFilterColors,
                  stops: SkeletonColors.shimmerStops,
                ).createShader(bounds),
                child: child,
              );
            },
            child: widget.child,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

class _SkeletonShimmerScope extends InheritedWidget {
  const _SkeletonShimmerScope({required super.child});

  @override
  bool updateShouldNotify(_SkeletonShimmerScope oldWidget) => false;
}
