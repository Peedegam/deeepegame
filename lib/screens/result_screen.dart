import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/app_state.dart';
import '../game/feedback.dart';
import '../game/levels.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/glass_button.dart';
import '../widgets/tide_scaffold.dart';
import 'district_complete_screen.dart';
import 'puzzle_screen.dart';

/// Shown after a board is solved: stars stamp in, rewards count up.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.result,
    this.district,
    this.levelIndex,
    this.isDaily = false,
  });

  final SolveResult result;
  final District? district;
  final int? levelIndex;
  final bool isDaily;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  int _played = 0;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final shown = (_ctrl.value * 3.5).floor().clamp(0, widget.result.stars);
      if (shown > _played) {
        _played = shown;
        TideFeedback.star();
      }
    });
    _ctrl.forward();
    if (widget.result.unlockedAchievements.isNotEmpty) {
      Future<void>.delayed(const Duration(milliseconds: 1500), TideFeedback.unlock);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _replay() {
    Navigator.of(context).pushReplacement(fadeRoute<void>(widget.isDaily
        ? PuzzleScreen.daily(date: AppScope.of(context).now)
        : PuzzleScreen.campaign(district: widget.district!, levelIndex: widget.levelIndex!)));
  }

  void _next() {
    final d = widget.district!;
    Navigator.of(context).pushReplacement(fadeRoute<void>(
        PuzzleScreen.campaign(district: d, levelIndex: widget.levelIndex! + 1)));
  }

  String _line(SolveResult r) {
    final taps = r.moves == 1 ? '1 tap' : '${r.moves} taps';
    if (r.moves < r.par) return 'Solved in $taps — under par! Remarkable.';
    if (r.moves == r.par) return 'Solved in $taps — exactly par. Flawless.';
    return 'Solved in $taps. Par is ${r.par} — try again for more stars.';
  }

  void _home() => Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final d = widget.district;
    final app = AppScope.of(context);
    final hasNext = !widget.isDaily &&
        d != null &&
        widget.levelIndex! + 1 < d.levels.length &&
        app.isLevelUnlocked(d, widget.levelIndex! + 1);
    final completed = r.districtCompleted;

    return TideScaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            Text(widget.isDaily ? 'Daily Lamp solved' : 'The harbour is calm',
                style: TideText.h1(context), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final start = i / 3.5;
                    final t = ((_ctrl.value - start) * 3.5).clamp(0.0, 1.0);
                    final on = i < r.stars && t > 0;
                    final scale = on ? Curves.elasticOut.transform(t) : 1.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Transform.scale(
                        scale: on ? 0.6 + 0.4 * scale : 1,
                        child: Icon(
                          on ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 56,
                          color: on ? TideColors.furnaceAmber : TideColors.wetSand,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(_line(r),
                style: TideText.body(context, color: TideColors.driftwood),
                textAlign: TextAlign.center),
            if (!widget.isDaily && d != null && r.firstClear)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('The ${d.building} glow a little brighter.',
                    style: TideText.body(context, color: TideColors.seafoamGreen),
                    textAlign: TextAlign.center),
              ),
            if (!r.firstClear && r.stars > r.previousStars)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('New best: ${r.stars} stars!',
                    style: TideText.body(context, color: TideColors.furnaceAmber)),
              ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.center,
              children: [
                if (r.shells > 0) _Reward(text: '🐚 +${r.shells}'),
                if (r.oil > 0) _Reward(text: '🪔 +${r.oil}'),
              ],
            ),
            for (final a in r.unlockedAchievements)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TideCard(
                  highlight: true,
                  child: Row(
                    children: [
                      const Text('🏅', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Achievement: ${a.title}', style: TideText.hud(context)),
                            Text('${a.description}  ·  🐚 +20', style: TideText.caption(context)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            if (completed != null)
              GlassButton(
                expanded: true,
                label: 'See ${completed.name} light up',
                onPressed: () => Navigator.of(context).pushReplacement(
                    fadeRoute<void>(DistrictCompleteScreen(district: completed))),
              )
            else if (hasNext)
              GlassButton(expanded: true, label: 'Next board', onPressed: _next)
            else
              GlassButton(
                expanded: true,
                label: 'Back to the harbour',
                onPressed: _home,
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GlassButton(
                    secondary: true,
                    label: r.stars < 3 ? 'Try for 3 ★' : 'Play again',
                    onPressed: _replay,
                  ),
                ),
                if (completed != null || hasNext) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: GlassButton(
                      secondary: true,
                      label: 'Harbour',
                      onPressed: _home,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: TideColors.wetSand,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TideText.h2(context)),
    );
  }
}
