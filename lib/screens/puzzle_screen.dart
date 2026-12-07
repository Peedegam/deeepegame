import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/app_state.dart';
import '../data/cosmetics.dart';
import '../game/board.dart';
import '../game/feedback.dart';
import '../game/generator.dart';
import '../game/levels.dart';
import '../game/solver.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/board_view.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

/// Plays one board — a campaign level or the Daily Lamp. Untimed: stars come
/// from how close the player gets to par.
class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen.campaign({super.key, required District this.district, required int this.levelIndex})
      : date = null;

  const PuzzleScreen.daily({super.key, required DateTime this.date})
      : district = null,
        levelIndex = null;

  final District? district;
  final int? levelIndex;
  final DateTime? date;

  bool get isDaily => date != null;

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  late Board _board;
  int _revision = 0;
  int? _lastTap;
  int? _hint;
  bool _usedHint = false;
  bool _solving = false;

  LevelDef? get _def =>
      widget.isDaily ? null : widget.district!.levels[widget.levelIndex!];

  @override
  void initState() {
    super.initState();
    _board = widget.isDaily
        ? BoardGenerator.daily(widget.date!)
        : buildLevelBoard(widget.district!, widget.levelIndex!);
    if (_def?.guided ?? false) _hint = Solver.hint(_board);
  }

  void _onTap(int i) {
    if (_solving) return;
    if (!_board.tap(i)) return;
    TideFeedback.tap();
    setState(() {
      _revision++;
      _lastTap = i;
      _hint = null;
    });
    if (_board.isSolved) _onSolved();
  }

  void _undo() {
    final i = _board.undo();
    if (i == null) return;
    TideFeedback.undo();
    setState(() {
      _revision++;
      _lastTap = i;
      _hint = null;
    });
  }

  void _restart() {
    TideFeedback.press();
    setState(() {
      _board.restart();
      _revision++;
      _lastTap = null;
      _hint = null;
    });
  }

  Future<void> _askHint(AppState app) async {
    if (_hint != null) return;
    if (!await app.spendOil()) {
      TideFeedback.locked();
      if (mounted) {
        showTideSnack(context, 'Out of lantern oil. Earn more with 3-star solves and Daily Lamps.');
      }
      return;
    }
    TideFeedback.hint();
    setState(() {
      _usedHint = true;
      _hint = Solver.hint(_board);
    });
  }

  Future<void> _onSolved() async {
    _solving = true;
    TideFeedback.solved();
    final app = AppScope.of(context);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final SolveResult result;
    if (widget.isDaily) {
      result = await app.recordDailySolve(dayKey(widget.date!), _board, usedHint: _usedHint);
    } else {
      result = await app.recordCampaignSolve(
          widget.district!, widget.levelIndex!, _board, usedHint: _usedHint);
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute<void>(ResultScreen(
      result: result,
      district: widget.district,
      levelIndex: widget.levelIndex,
      isDaily: widget.isDaily,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = app.equipped(CosmeticSlot.theme);
    final color = app.equipped(CosmeticSlot.color).color ?? TideColors.seafoamGreen;
    final style = app.equipped(CosmeticSlot.style);
    final def = _def;
    final b = _board;
    final title = widget.isDaily
        ? 'Daily Lamp'
        : '${widget.levelIndex! + 1}. ${def!.name}';
    final subtitle = widget.isDaily
        ? BoardGenerator.dailyFlavour(widget.date!)
        : widget.district!.name;
    final tip = widget.isDaily ? _dailyTip(b.spec) : def!.tip;
    final previewStars = starsFor(b.moves, b.par);

    return Scaffold(
      backgroundColor: theme.gradient!.first,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: theme.gradient!,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: title, subtitle: subtitle, trailing: const CurrencyBar()),
              if (tip != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: TideCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        const Text('💡'),
                        const SizedBox(width: 8),
                        Expanded(child: Text(tip, style: TideText.caption(context, color: TideColors.pearl))),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Stat(label: 'Taps', value: '${b.moves}'),
                    Expanded(
                      child: Column(
                        children: [
                          StarRow(filled: previewStars, size: 22),
                          Text(
                            b.moves <= b.par
                                ? '3 stars within ${_taps(b.par)}'
                                : b.moves <= b.par + 2
                                    ? '2 stars within ${_taps(b.par + 2)}'
                                    : 'Any solve earns a star',
                            style: TideText.caption(context),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    _Stat(label: 'Par', value: '${b.par}'),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BoardView(
                    board: b,
                    revision: _revision,
                    lampColor: color,
                    style: style,
                    lastTap: _lastTap,
                    hintIndex: _hint,
                    onTap: _onTap,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: b.isSolved
                    ? Padding(
                        key: const ValueKey('calm'),
                        padding: const EdgeInsets.all(20),
                        child: Text('The harbour is calm.',
                            style: TideText.h2(context).copyWith(color: TideColors.seafoamGreen)),
                      )
                    : Padding(
                        key: const ValueKey('controls'),
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _Control(
                              icon: Icons.undo_rounded,
                              label: 'Undo',
                              onTap: b.canUndo ? _undo : null,
                            ),
                            _Control(
                              icon: Icons.restart_alt_rounded,
                              label: 'Restart',
                              onTap: b.moves > 0 ? _restart : null,
                            ),
                            _Control(
                              icon: Icons.tips_and_updates_rounded,
                              label: 'Hint · 🪔${app.oil}',
                              onTap: _hint == null ? () => _askHint(app) : null,
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _taps(int n) => n == 1 ? '1 tap' : '$n taps';

  String? _dailyTip(BoardSpec spec) {
    final f = spec.features;
    if (f.contains('tricolor')) return 'Three-colour lamps: each tap moves dark → amber → red → dark.';
    if (f.contains('buoy')) return 'Buoys on ropes: tapping one also flips its partner.';
    if (f.contains('lens')) return 'Lenses: ✕ flips the corners, ↔ a whole row, ↕ a whole column.';
    if (f.contains('rusted')) return 'Rusted lamps can’t be tapped — flip them from beside.';
    return null;
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Text(value, style: TideText.h2(context)),
            Text(label, style: TideText.caption(context)),
          ],
        ),
      ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: Container(
            constraints: const BoxConstraints(minWidth: 96, minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: TideColors.driftwood.withValues(alpha: 0.6)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: TideColors.pearl),
                const SizedBox(height: 2),
                Text(label, style: TideText.caption(context, color: TideColors.pearl)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
