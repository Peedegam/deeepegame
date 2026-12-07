import 'package:flutter/material.dart';
import '../game/feedback.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';

/// Primary warm "glass tag" button. See DESIGN_LANGUAGE §5.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed == null
            ? null
            : () {
                TideFeedback.press();
                onPressed!();
              },
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: secondary
                ? null
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [TideColors.furnaceAmber, TideColors.ember],
                  ),
            border: secondary
                ? Border.all(color: TideColors.driftwood)
                : null,
            boxShadow: secondary
                ? null
                : [
                    BoxShadow(
                      color: TideColors.furnaceAmber.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Center(
            child: Text(
              label,
              style: TideText.button(
                context,
                color: secondary ? TideColors.pearl : TideColors.tideNight,
              ),
            ),
          ),
        ),
      ),
    );
    if (expanded) {
      return SizedBox(width: double.infinity, child: child);
    }
    return child;
  }
}
