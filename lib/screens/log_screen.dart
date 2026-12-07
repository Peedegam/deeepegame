import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/achievements.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/tide_scaffold.dart';

/// The Keeper's Log: lifetime stats and achievements.
class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final got = kAchievements.where((a) => app.hasAchievement(a.id)).length;
    final facts = <(String, String)>[
      ('Boards solved', '${app.stat('solved')}'),
      ('Stars', '${app.totalStars} / 225'),
      ('Solved at par', '${app.stat('parSolves')}'),
      ('Daily Lamps', '${app.dailyCount}'),
      ('Best daily streak', '${app.stat('bestDailyStreak')}'),
      ('Best Night Watch', '${app.nightBest}'),
      ('Lamps tapped', '${app.stat('taps')}'),
      ('Hints used', '${app.stat('hintsUsed')}'),
      ('Shells earned', '${app.stat('shellsEarned')}'),
    ];
    return TideScaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ScreenHeader(title: 'Keeper’s Log', subtitle: '$got of ${kAchievements.length} achievements'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.25,
              children: [
                for (final f in facts)
                  TideCard(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(f.$2,
                            style: TideText.h2(context).copyWith(color: TideColors.furnaceAmber),
                            maxLines: 1),
                        Text(f.$1,
                            style: TideText.caption(context),
                            textAlign: TextAlign.center,
                            maxLines: 2),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('Achievements', style: TideText.h2(context)),
          ),
          for (final a in kAchievements)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _AchievementRow(achievement: a),
            ),
        ],
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement});
  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final a = achievement;
    final done = app.hasAchievement(a.id);
    final p = a.progress(app).clamp(0, a.target);
    return Semantics(
      label: '${a.title}. ${a.description} ${done ? 'Unlocked' : '$p of ${a.target}'}',
      excludeSemantics: true,
      child: TideCard(
        highlight: done,
        child: Row(
          children: [
            Text(done ? '🏅' : '○',
                style: TextStyle(fontSize: 22, color: done ? null : TideColors.driftwood)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title,
                      style: TideText.hud(context,
                          color: done ? TideColors.furnaceAmber : TideColors.pearl)),
                  Text(a.description, style: TideText.caption(context)),
                  if (!done && a.target > 1) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: p / a.target,
                        minHeight: 5,
                        backgroundColor: TideColors.tideNight,
                        color: TideColors.seafoamGreen,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!done && a.target > 1)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text('$p/${a.target}', style: TideText.caption(context)),
              ),
          ],
        ),
      ),
    );
  }
}
