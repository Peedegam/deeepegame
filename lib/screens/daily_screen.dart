import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/app_state.dart';
import '../game/generator.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/glass_button.dart';
import '../widgets/tide_scaffold.dart';
import 'puzzle_screen.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December',
];
const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// One new board each day, built from the date — works fully offline.
class DailyScreen extends StatefulWidget {
  const DailyScreen({super.key});

  @override
  State<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends State<DailyScreen> {
  int _monthOffset = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final today = app.now;
    final solvedToday = app.isDailySolved(app.todayKey);
    final shown = DateTime(today.year, today.month + _monthOffset, 1);

    return TideScaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ScreenHeader(
            title: 'Daily Lamp',
            subtitle: '${_weekdays[today.weekday - 1]} ${today.day} ${_months[today.month - 1]}',
            trailing: const CurrencyBar(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TideCard(
              highlight: !solvedToday,
              child: Column(
                children: [
                  Text('Today: ${BoardGenerator.dailyFlavour(today)}',
                      style: TideText.h2(context)),
                  const SizedBox(height: 4),
                  Text(
                    solvedToday
                        ? 'Solved ✓  Come back tomorrow for a new board.'
                        : 'A fresh board every day. First solve: 🐚 25+ and 🪔 +1.',
                    style: TideText.caption(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    expanded: true,
                    secondary: solvedToday,
                    label: solvedToday ? 'Play again for fun' : 'Light today’s lamp',
                    onPressed: () async {
                      await Navigator.of(context)
                          .push(fadeRoute<void>(PuzzleScreen.daily(date: today)));
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _Fact(value: '${app.dailyStreak}', label: 'day streak')),
                Expanded(child: _Fact(value: '${app.stat('bestDailyStreak')}', label: 'best streak')),
                Expanded(child: _Fact(value: '${app.dailyCount}', label: 'solved')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left_rounded, color: TideColors.pearl),
                  onPressed: () => setState(() => _monthOffset--),
                ),
                Expanded(
                  child: Text('${_months[shown.month - 1]} ${shown.year}',
                      style: TideText.hud(context), textAlign: TextAlign.center),
                ),
                IconButton(
                  tooltip: 'Next month',
                  icon: Icon(Icons.chevron_right_rounded,
                      color: _monthOffset < 0 ? TideColors.pearl : TideColors.wetSand),
                  onPressed: _monthOffset < 0 ? () => setState(() => _monthOffset++) : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Calendar(month: shown, today: today, solved: app.dailySolved.toSet()),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TideText.h1(context).copyWith(color: TideColors.furnaceAmber)),
        Text(label, style: TideText.caption(context)),
      ],
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.month, required this.today, required this.solved});
  final DateTime month;
  final DateTime today;
  final Set<String> solved;

  @override
  Widget build(BuildContext context) {
    final daysIn = DateTime(month.year, month.month + 1, 0).day;
    final lead = month.weekday - 1;
    final cells = lead + daysIn;
    final rows = (cells / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(child: Center(child: Text(d, style: TideText.caption(context)))),
          ],
        ),
        const SizedBox(height: 6),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Builder(builder: (context) {
                      final n = r * 7 + c - lead + 1;
                      if (n < 1 || n > daysIn) return const SizedBox();
                      final date = DateTime(month.year, month.month, n);
                      final key = dayKey(date);
                      final done = solved.contains(key);
                      final isToday = key == dayKey(today);
                      return Semantics(
                        label: '$n ${_months[month.month - 1]}${done ? ', solved' : ''}',
                        excludeSemantics: true,
                        child: Container(
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done ? TideColors.furnaceAmber.withValues(alpha: 0.85) : null,
                            border: isToday ? Border.all(color: TideColors.seaFoam, width: 2) : null,
                          ),
                          child: Center(
                            child: Text('$n',
                                style: TideText.caption(context,
                                    color: done ? TideColors.tideNight : TideColors.pearl)),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
