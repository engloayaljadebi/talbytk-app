import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'talbytk_brand_assets.dart';

/// Animated notification bell with a ringing swing triggered whenever
/// [unreadCount] increases (or when pressed) and a pulsing brand-red badge.
class TalbytkNotificationBell extends StatefulWidget {
  const TalbytkNotificationBell({
    super.key,
    required this.unreadCount,
    this.onPressed,
    this.iconColor,
    this.iconSize = 24,
    this.tooltip = 'الإشعارات',
  });

  final int unreadCount;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final double iconSize;
  final String tooltip;

  @override
  State<TalbytkNotificationBell> createState() =>
      _TalbytkNotificationBellState();
}

class _TalbytkNotificationBellState extends State<TalbytkNotificationBell>
    with TickerProviderStateMixin {
  late final AnimationController _ringController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimations(shouldRing: widget.unreadCount > 0);
  }

  @override
  void didUpdateWidget(covariant TalbytkNotificationBell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final increased = widget.unreadCount > oldWidget.unreadCount;
    _syncAnimations(shouldRing: increased);
  }

  void _syncAnimations({required bool shouldRing}) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _ringController.stop();
      _ringController.value = 0;
      _pulseController.stop();
      _pulseController.value = 0;
      return;
    }

    if (widget.unreadCount > 0) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat();
      }
      if (shouldRing) {
        _ringController.forward(from: 0);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = widget.unreadCount > 0;
    final badgeText = widget.unreadCount > 99 ? '99+' : '${widget.unreadCount}';
    final color = widget.iconColor ?? TalbytkBrand.navy;

    return IconButton(
      tooltip: widget.tooltip,
      onPressed: widget.onPressed == null
          ? null
          : () {
              if (!MediaQuery.disableAnimationsOf(context)) {
                _ringController.forward(from: 0);
              }
              widget.onPressed!();
            },
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              final t = _ringController.value;
              // Damped pendulum swing that settles cleanly back to 0.
              final angle = math.sin(t * math.pi * 6) * (1 - t) * 0.28;
              return Transform.rotate(
                angle: angle,
                alignment: Alignment.topCenter,
                child: child,
              );
            },
            child: Icon(
              hasUnread
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_outlined,
              size: widget.iconSize,
              color: color,
            ),
          ),
          if (hasUnread)
            Positioned(
              top: -4,
              right: -6,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1.0 + 0.14 * math.sin(_pulseController.value * 2 * math.pi);
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.5),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  decoration: BoxDecoration(
                    color: TalbytkBrand.red,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    badgeText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
