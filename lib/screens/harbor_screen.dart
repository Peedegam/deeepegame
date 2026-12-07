import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/app_state.dart';
import '../game/feedback.dart';
import '../game/generator.dart';
import '../game/levels.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/glass_button.dart';
import '../widgets/harbor_painter.dart';
import 'daily_screen.dart';
import 'district_screen.dart';
import 'log_screen.dart';
import 'night_watch_screen.dart';
import 'puzzle_screen.dart';
import 'how_to_play_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

/// The main menu: a scrollable, code-drawn harbour that lights up as the
/// player solves boards. Tap a district to open it.
class HarborScreen extends StatefulWidget {
  const HarborScreen({super.key});

  @override
  State<HarborScreen> createState() => _HarborScreenState();
}

class _HarborScreenState extends State<HarborScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    TideFeedback.ambience(true);
  }

  @override
  void dispose() {
    _clock.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(fadeRoute<void>(page));
    if (mounted) setState(() {});
  }

  void _openDistrict(AppState app, District d) {
    final reason = app.districtLockReason(d);
    if (reason != null) {
      TideFeedback.locked();
      showTideSnack(context, '${d.name} is dark. $reason.');
      return;
    }
    TideFeedback.press();
    _open(DistrictScreen(district: d));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final next = app.nextLevel;
    final lights = [
      for (final d in kDistricts)
        DistrictLight(
          solved: app.districtSolvedCount(d),
          unlocked: app.isDistrictUnlocked(d),
          total: d.levels.length,
        ),
    ];
    final decorations = app.ownedDecorations.map((c) => c.id).toSet();
    final today = app.now;

    return Scaffold(
      backgroundColor: TideColors.tideNight,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: TideColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Harbor Lights',
                              style: TideText.h2(context)
                                  .copyWith(color: TideColors.furnaceAmber)),
                          Text('★ ${app.totalStars}  ·  ${_mood(app)}',
                              style: TideText.caption(context)),
                        ],
                      ),
                    ),
                    const CurrencyBar(),
                    IconButton(
                      tooltip: 'Settings',
                      icon: const Icon(Icons.settings_rounded, color: TideColors.pearl),
                      onPressed: () => _open(const SettingsScreen()),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: LayoutBuilder(builder: (context, box) {
                  final width = (box.maxWidth * 2.4).clamp(900.0, 1600.0);
                  final seg = width / 5;
                  return Stack(
                    children: [
                      SingleChildScrollView(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        child: GestureDetector(
                          onTapUp: (d) {
                            final i = (d.localPosition.dx / seg).floor().clamp(0, 4);
                            _openDistrict(app, kDistricts[i]);
                          },
                          child: SizedBox(
                            width: width,
                            height: box.maxHeight,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: HarborPainter(
                                      districts: lights,
                                      time: _clock,
                                      decorations: decorations,
                                    ),
                                  ),
                                ),
                                for (var i = 0; i < kDistricts.length; i++)
                                  Positioned(
                                    left: seg * i,
                                    width: seg,
                                    bottom: 8,
                                    child: Semantics(
                                      button: true,
                                      label: '${kDistricts[i].name}, '
                                          '${app.districtSolvedCount(kDistricts[i])} of 15 lamps lit'
                                          '${lights[i].unlocked ? '' : ', locked'}',
                                      onTap: () => _openDistrict(app, kDistricts[i]),
                                      child: _DistrictLabel(
                                        district: kDistricts[i],
                                        stars: app.districtStars(kDistricts[i]),
                                        unlocked: lights[i].unlocked,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: IgnorePointer(
                          child: Text('swipe the harbour →',
                              style: TideText.caption(context)),
                        ),
                      ),
                    ],
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: next == null
                    ? Text(
                        app.isDistrictComplete(kDistricts.last)
                            ? 'Every lamp in the harbour shines. Thank you, keeper.'
                            : 'Earn more stars to open the next district.',
                        style: TideText.body(context, color: TideColors.seafoamGreen),
                        textAlign: TextAlign.center,
                      )
                    : GlassButton(
                        expanded: true,
                        label: app.totalStars == 0
                            ? 'Light the first lamp'
                            : 'Continue · ${next.district.levels[next.level].name}',
                        onPressed: () => _open(PuzzleScreen.campaign(
                          district: next.district,
                          levelIndex: next.level,
                        )),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _ModeCard(
                        icon: '☀️',
                        title: 'Daily Lamp',
                        subtitle: !app.dailyUnlocked
                            ? 'Opens after Pier board 3'
                            : app.isDailySolved(app.todayKey)
                                ? 'Done today ✓ · streak ${app.dailyStreak}'
                                : '${BoardGenerator.dailyFlavour(today)} · streak ${app.dailyStreak}',
                        locked: !app.dailyUnlocked,
                        onTap: () {
                          if (!app.dailyUnlocked) {
                            TideFeedback.locked();
                            showTideSnack(context, 'Solve the first three Pier boards to open the Daily Lamp.');
                            return;
                          }
                          _open(const DailyScreen());
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ModeCard(
                        icon: '🌙',
                        title: 'Night Watch',
                        subtitle: app.nightWatchUnlocked
                            ? 'Best ${app.nightBest} boards'
                            : 'Opens after the Fish Market',
                        locked: !app.nightWatchUnlocked,
                        onTap: () {
                          if (!app.nightWatchUnlocked) {
                            TideFeedback.locked();
                            showTideSnack(context, 'Complete the Fish Market to stand the Night Watch.');
                            return;
                          }
                          _open(const NightWatchScreen());
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(child: _NavButton(icon: Icons.storefront_rounded, label: 'Lamp Shop', onTap: () => _open(const ShopScreen()))),
                    Expanded(child: _NavButton(icon: Icons.menu_book_rounded, label: 'Keeper’s Log', onTap: () => _open(const LogScreen()))),
                    Expanded(child: _NavButton(icon: Icons.help_outline_rounded, label: 'How to Play', onTap: () => _open(const HowToPlayScreen()))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _mood(AppState app) {
    final lit = kDistricts.fold<int>(0, (a, d) => a + app.districtSolvedCount(d));
    if (lit == 0) return 'the harbour is dark';
    if (lit < 15) return 'a few lamps glow';
    if (lit < 45) return 'the harbour is waking';
    if (lit < 75) return 'boats are coming home';
    return 'the harbour shines';
  }
}

class _DistrictLabel extends StatelessWidget {
  const _DistrictLabel({required this.district, required this.stars, required this.unlocked});
  final District district;
  final int stars;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        children: [
          Text(district.name,
              style: TideText.hud(context,
                  color: unlocked ? TideColors.pearl : TideColors.driftwood.withValues(alpha: 0.6))),
          Text(unlocked ? '★ $stars / 45' : district.mechanic,
              style: TideText.caption(context)),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.locked = false,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.6 : 1,
      child: TideCard(
        onTap: onTap,
        child: Row(
          children: [
            Text(locked ? '🔒' : icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TideText.hud(context)),
                  Text(subtitle,
                      style: TideText.caption(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        TideFeedback.press();
        onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: TideColors.seafoamGreen),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    maxLines: 1, style: TideText.caption(context, color: TideColors.pearl)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
