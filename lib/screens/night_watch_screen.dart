import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app/app_scope.dart';
import '../data/achievements.dart';
import '../data/cosmetics.dart';
import '../game/board.dart';
import '../game/feedback.dart';
import '../game/generator.dart';
import '../game/levels.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/board_view.dart';
import '../widgets/common.dart';
import '../widgets/glass_button.dart';
import '../widgets/tide_scaffold.dart';

enum _Phase { ready, running, paused, over }

/// Endless timed mode: clear as many boards as you can before the lamp oil
/// runs out. Each solve adds time; solving at par adds more.
class NightWatchScreen extends StatefulWidget {
  const NightWatchScreen({super.key});

  @override
  State<NightWatchScreen> createState() => _NightWatchScreenState();
}

class _NightWatchScreenState extends State<NightWatchScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const double _startSeconds = 90;
  static const double _maxSeconds = 180;

  late final Ticker _ticker = createTicker(_tick);
  Duration _lastElapsed = Duration.zero;
  _Phase _phase = _Phase.ready;
  double _left = _startSeconds;
  int _solved = 0;
  int _parSolves = 0;
  int _runSeed = 0;
  Board? _board;
  int _revision = 0;
  int? _lastTap;
  String? _toast;
  ({int shells, bool newBest, List<Achievement> achievements})? _summary;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _phase == _Phase.running) _pause();
  }

  Set<String> get _features {
    final app = AppScope.of(context);
    const byDistrict = {
      'pier': 'holes',
      'market': 'rusted',
      'oldtown': 'lens',
      'shipyard': 'buoy',
      'lighthouse': 'tricolor',
    };
    return {
      for (final d in kDistricts)
        if (app.districtSolvedCount(d) >= 3) byDistrict[d.id]!,
    };
  }

  void _start() {
    TideFeedback.press();
    setState(() {
      _phase = _Phase.running;
      _left = _startSeconds;
      _solved = 0;
      _parSolves = 0;
      _summary = null;
      _runSeed = DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
      _spawn();
    });
    _lastElapsed = Duration.zero;
    _ticker
      ..stop()
      ..start();
  }

  void _spawn() {
    _board = BoardGenerator.generate(
      seed: _runSeed + _solved * 7919,
      difficulty: 2 + _solved,
      features: _features,
    );
    _revision++;
    _lastTap = null;
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    if (_phase != _Phase.running) return;
    setState(() => _left -= dt);
    if (_left <= 0) _end();
  }

  void _pause() {
    _ticker.stop();
    setState(() => _phase = _Phase.paused);
  }

  void _resume() {
    TideFeedback.press();
    setState(() => _phase = _Phase.running);
    _lastElapsed = Duration.zero;
    _ticker.start();
  }

  Future<void> _end() async {
    _ticker.stop();
    setState(() {
      _phase = _Phase.over;
      _left = 0;
    });
    TideFeedback.solved();
    final s = await AppScope.of(context).recordNightRun(_solved, parBoards: _parSolves);
    if (mounted) setState(() => _summary = s);
  }

  void _onTap(int i) {
    final b = _board;
    if (b == null || _phase != _Phase.running || !b.tap(i)) return;
    TideFeedback.tap();
    setState(() {
      _revision++;
      _lastTap = i;
    });
    if (b.isSolved) {
      final atPar = b.moves <= b.par;
      final bonus = 15.0 + (atPar ? 10 : 0);
      TideFeedback.star();
      setState(() {
        _solved++;
        if (atPar) _parSolves++;
        _left = (_left + bonus).clamp(0, _maxSeconds);
        _toast = atPar ? '+${bonus.round()}s · at par!' : '+${bonus.round()}s';
      });
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (!mounted || _phase == _Phase.over) return;
        setState(_spawn);
      });
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _toast = null);
      });
    }
  }

  void _undo() {
    final i = _board?.undo();
    if (i == null) return;
    TideFeedback.undo();
    setState(() {
      _revision++;
      _lastTap = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return PopScope(
      canPop: _phase != _Phase.running,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _phase == _Phase.running) _pause();
      },
      child: TideScaffold(
        body: switch (_phase) {
          _Phase.ready => _ready(app.nightBest),
          _Phase.over => _over(app.nightBest),
          _ => _play(),
        },
      ),
    );
  }

  Widget _ready(int best) {
    return Column(
      children: [
        const ScreenHeader(title: 'Night Watch', subtitle: 'Endless · timed'),
        const Spacer(),
        const Text('🌙', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            'Storms roll in all night. Clear as many boards as you can before '
            'your lamp oil runs out.\n\nEach solve adds 15 seconds — 25 if you hit par. '
            'Boards grow harder as the night goes on, using every lamp type you’ve met.',
            style: TideText.body(context, color: TideColors.driftwood),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Text('Best watch: $best boards', style: TideText.h2(context)),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(20),
          child: GlassButton(expanded: true, label: 'Begin the watch', onPressed: _start),
        ),
      ],
    );
  }

  Widget _play() {
    final app = AppScope.of(context);
    final b = _board!;
    final frac = (_left / _maxSeconds).clamp(0.0, 1.0);
    final urgent = _left < 15;
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Pause',
                    icon: const Icon(Icons.pause_rounded, color: TideColors.pearl),
                    onPressed: _pause,
                  ),
                  Expanded(
                    child: Text('Boards cleared: $_solved',
                        style: TideText.h2(context)),
                  ),
                  Text('${_left.ceil()}s',
                      style: TideText.h2(context)
                          .copyWith(color: urgent ? TideColors.ember : TideColors.pearl)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: frac,
                  minHeight: 8,
                  backgroundColor: TideColors.wetSand,
                  color: urgent ? TideColors.ember : TideColors.furnaceAmber,
                ),
              ),
            ),
            Text('Taps ${b.moves} · Par ${b.par}', style: TideText.caption(context)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: BoardView(
                  board: b,
                  revision: _revision,
                  lampColor: app.equipped(CosmeticSlot.color).color ?? TideColors.seafoamGreen,
                  style: app.equipped(CosmeticSlot.style),
                  lastTap: _lastTap,
                  onTap: _phase == _Phase.running ? _onTap : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GlassButton(secondary: true, label: 'Undo', onPressed: b.canUndo ? _undo : null),
            ),
          ],
        ),
        if (_toast != null)
          Positioned(
            top: 90,
            left: 0,
            right: 0,
            child: Center(
              child: Text(_toast!,
                  style: TideText.h2(context).copyWith(color: TideColors.seafoamGreen)),
            ),
          ),
        if (_phase == _Phase.paused)
          Positioned.fill(
            child: ColoredBox(
              color: TideColors.tideNight.withValues(alpha: 0.92),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Watch paused', style: TideText.h1(context)),
                  const SizedBox(height: 8),
                  Text('The clock waits for you.', style: TideText.body(context, color: TideColors.driftwood)),
                  const SizedBox(height: 24),
                  GlassButton(label: 'Resume', onPressed: _resume),
                  const SizedBox(height: 12),
                  GlassButton(secondary: true, label: 'End the watch', onPressed: _end),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _over(int best) {
    final s = _summary;
    return Column(
      children: [
        const Spacer(),
        Text('Dawn breaks', style: TideText.h1(context)),
        const SizedBox(height: 12),
        Text('$_solved', style: TideText.display(context).copyWith(color: TideColors.furnaceAmber)),
        Text('boards cleared · $_parSolves at par', style: TideText.body(context, color: TideColors.driftwood)),
        const SizedBox(height: 12),
        if (s != null) ...[
          if (s.newBest && _solved > 0)
            Text('A new best watch!', style: TideText.h2(context).copyWith(color: TideColors.seafoamGreen)),
          Text('🐚 +${s.shells}', style: TideText.h2(context)),
          for (final a in s.achievements)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('🏅 ${a.title}', style: TideText.hud(context, color: TideColors.furnaceAmber)),
            ),
        ],
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              GlassButton(expanded: true, label: 'Stand another watch', onPressed: _start),
              const SizedBox(height: 10),
              GlassButton(
                expanded: true,
                secondary: true,
                label: 'Back to the harbour',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
