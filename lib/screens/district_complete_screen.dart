import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../game/feedback.dart';
import '../game/levels.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/glass_button.dart';
import '../widgets/harbor_painter.dart';
import '../widgets/tide_scaffold.dart';

/// Celebration when a district's Keeper's Challenge is cleared: its lamps come
/// on one by one on the harbour map, then the next district is teased.
class DistrictCompleteScreen extends StatefulWidget {
  const DistrictCompleteScreen({super.key, required this.district});
  final District district;

  @override
  State<DistrictCompleteScreen> createState() => _DistrictCompleteScreenState();
}

class _DistrictCompleteScreenState extends State<DistrictCompleteScreen>
    with TickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  late final AnimationController _glow =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    TideFeedback.unlock();
    _glow.forward();
  }

  @override
  void dispose() {
    _clock.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final d = widget.district;
    final idx = d.index;
    final next = idx + 1 < kDistricts.length ? kDistricts[idx + 1] : null;
    final nextReason = next == null ? null : app.districtLockReason(next);

    return TideScaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text('${d.name} shines again',
                style: TideText.h1(context).copyWith(color: TideColors.furnaceAmber),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LayoutBuilder(builder: (context, box) {
                  // Show the celebrated district large, centred.
                  final w = box.maxWidth * 5;
                  return OverflowBox(
                    maxWidth: w,
                    alignment: Alignment((idx - 2) / 2, 0),
                    child: AnimatedBuilder(
                      animation: _glow,
                      builder: (context, _) => CustomPaint(
                        size: Size(w, box.maxHeight),
                        painter: HarborPainter(
                          districts: [
                            for (final x in kDistricts)
                              DistrictLight(
                                solved: app.districtSolvedCount(x),
                                unlocked: app.isDistrictUnlocked(x),
                              ),
                          ],
                          time: _clock,
                          decorations: app.ownedDecorations.map((c) => c.id).toSet(),
                          focus: idx,
                          focusGlow: Curves.easeOut.transform(_glow.value),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              next == null
                  ? 'The lighthouse burns bright. Every boat in the harbour is home — thank you, keeper.'
                  : 'Next: ${next.name} — ${next.mechanic}.'
                      '${nextReason == null ? ' The way is open.' : ' $nextReason.'}',
              style: TideText.body(context, color: TideColors.driftwood),
              textAlign: TextAlign.center,
            ),
            if (d.id == 'market')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('🌙 Night Watch is now open on the harbour map.',
                    style: TideText.body(context, color: TideColors.seafoamGreen),
                    textAlign: TextAlign.center),
              ),
            const SizedBox(height: 16),
            GlassButton(
              expanded: true,
              label: 'Back to the harbour',
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}
