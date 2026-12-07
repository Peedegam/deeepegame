import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../game/feedback.dart';
import '../game/levels.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/glass_button.dart';
import '../widgets/tide_scaffold.dart';
import 'puzzle_screen.dart';

/// The 15 boards of one district.
class DistrictScreen extends StatefulWidget {
  const DistrictScreen({super.key, required this.district});
  final District district;

  @override
  State<DistrictScreen> createState() => _DistrictScreenState();
}

class _DistrictScreenState extends State<DistrictScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeIntro());
  }

  Future<void> _maybeIntro() async {
    final app = AppScope.of(context);
    final d = widget.district;
    if (app.hasSeenIntro(d.id)) return;
    await app.markIntroSeen(d.id);
    if (!mounted) return;
    TideFeedback.unlock();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TideColors.wetSand,
        title: Text(d.name, style: TideText.h2(ctx)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New: ${d.mechanic}',
                style: TideText.hud(ctx, color: TideColors.furnaceAmber)),
            const SizedBox(height: 8),
            Text(d.intro, style: TideText.body(ctx)),
          ],
        ),
        actions: [
          GlassButton(label: 'Light the lamps', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final d = widget.district;
    return TideScaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: d.name,
            subtitle: '${d.mechanic} · ★ ${app.districtStars(d)} / ${d.levels.length * 3}',
            trailing: const CurrencyBar(showOil: false),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(d.intro,
                style: TideText.caption(context), textAlign: TextAlign.center),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemCount: d.levels.length,
              itemBuilder: (context, i) {
                final def = d.levels[i];
                final unlocked = app.isLevelUnlocked(d, i);
                final stars = app.starsForLevel(d.levelId(i));
                final finale = i == d.levels.length - 1;
                return Semantics(
                  button: true,
                  label: 'Board ${i + 1}, ${def.name}, '
                      '${unlocked ? '$stars stars' : 'locked'}',
                  excludeSemantics: true,
                  child: Opacity(
                    opacity: unlocked ? 1 : 0.45,
                    child: TideCard(
                      highlight: unlocked && stars == 0,
                      padding: const EdgeInsets.all(8),
                      onTap: () async {
                        if (!unlocked) {
                          TideFeedback.locked();
                          showTideSnack(context, 'Solve the board before it first.');
                          return;
                        }
                        await Navigator.of(context).push(fadeRoute<void>(
                            PuzzleScreen.campaign(district: d, levelIndex: i)));
                        if (mounted) setState(() {});
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            unlocked ? (finale ? '🏮' : '${i + 1}') : '🔒',
                            style: TideText.h2(context).copyWith(
                              color: stars > 0 ? TideColors.furnaceAmber : TideColors.pearl,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            finale ? 'Keeper’s Challenge' : def.name,
                            style: TideText.caption(context, color: TideColors.pearl),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          StarRow(filled: stars, size: 14),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
