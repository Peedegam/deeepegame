import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/tide_colors.dart';

/// Pulsing furnace ember glow. See DESIGN_LANGUAGE §7.
class FurnaceGlow extends StatefulWidget {
  const FurnaceGlow({super.key, this.size = 120, this.child});

  final double size;
  final Widget? child;

  @override
  State<FurnaceGlow> createState() => _FurnaceGlowState();
}

class _FurnaceGlowState extends State<FurnaceGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = (math.sin(_ctrl.value * 2 * math.pi) + 1) / 2;
        final scale = 0.92 + t * 0.12;
        final alpha = 0.55 + t * 0.25;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      TideColors.whiteHot.withValues(alpha: alpha),
                      TideColors.furnaceAmber.withValues(alpha: alpha * 0.7),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
            ?child,
          ],
        );
      },
      child: widget.child,
    );
  }
}
