import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../game/feedback.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';

/// Soft fade + slight rise between screens.
Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (context, a, b) => page,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, anim, sec, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );

/// Shells and lantern-oil counters.
class CurrencyBar extends StatelessWidget {
  const CurrencyBar({super.key, this.showOil = true});

  final bool showOil;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Pill(
          icon: '🐚',
          value: '${app.shells}',
          semantics: '${app.shells} shells',
        ),
        if (showOil) ...[
          const SizedBox(width: 8),
          _Pill(
            icon: '🪔',
            value: '${app.oil}',
            semantics: '${app.oil} lantern oil for hints',
          ),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.value, required this.semantics});
  final String icon;
  final String value;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: TideColors.tideNight.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TideColors.wetSand),
        ),
        child: Text('$icon $value', style: TideText.hud(context)),
      ),
    );
  }
}

/// A row of three stars, [filled] of them lit.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.filled, this.size = 16});
  final int filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$filled of 3 stars',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final on = i < filled;
          return Icon(
            on ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: on ? TideColors.furnaceAmber : TideColors.driftwood.withValues(alpha: 0.5),
          );
        }),
      ),
    );
  }
}

/// Top row for inner screens: back arrow, title, optional trailing widget.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded, color: TideColors.pearl),
            onPressed: () {
              TideFeedback.press();
              Navigator.of(context).maybePop();
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TideText.h2(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (subtitle != null)
                  Text(subtitle!,
                      style: TideText.caption(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A rounded translucent card.
class TideCard extends StatelessWidget {
  const TideCard({super.key, required this.child, this.onTap, this.padding, this.highlight = false});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap == null
            ? null
            : () {
                TideFeedback.press();
                onTap!();
              },
        child: Ink(
          padding: padding ?? const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TideColors.wetSand.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlight
                  ? TideColors.furnaceAmber.withValues(alpha: 0.8)
                  : TideColors.seaFoam.withValues(alpha: 0.12),
              width: highlight ? 1.5 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Short snackbar in the house style.
void showTideSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: TideText.body(context)),
      backgroundColor: TideColors.wetSand,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
}
