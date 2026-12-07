import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/cosmetics.dart';
import '../game/board.dart';
import '../game/feedback.dart';
import '../game/levels.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/board_view.dart';
import '../widgets/common.dart';
import '../widgets/tide_scaffold.dart';

/// The Lamplighter's Guide: rules plus a tiny playable demo for each lamp type.
class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TideScaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: const [
          ScreenHeader(title: 'Lamplighter’s Guide', subtitle: 'Try each demo board'),
          _Section(
            title: 'The goal',
            text: 'Tap a lamp to flip it and its four neighbours (up, down, left, right). '
                'Make every lamp dark to calm the harbour.',
            layout: ['.o.', 'ooo', '.o.'],
            taps: [[1, 1]],
          ),
          _Section(
            title: 'Par and stars',
            text: 'Par is the fewest taps that can solve a board. Solve at par for ★★★, '
                'within two of par for ★★, and any solve earns ★. Undo and Restart are '
                'always free.',
          ),
          _Section(
            title: 'Hints and lantern oil',
            text: 'A hint lights the next best tap and costs one lantern oil 🪔. You earn oil '
                'from first-time 3-star solves and from each Daily Lamp.',
          ),
          _Section(
            title: 'Shaped boards',
            text: 'Water and rocks are not part of the board. Lamps beside them have fewer '
                'neighbours, so their taps are smaller.',
            layout: ['oo.', 'ooo', '.oo'],
            taps: [[0, 0], [2, 2]],
          ),
          _Section(
            title: 'Rusted lamps 🔒',
            text: 'Rusted lamps cannot be tapped, but they still have to go dark. Flip them '
                'from a neighbour.',
            layout: ['ooo', 'o#o', 'ooo'],
            taps: [[0, 1]],
          ),
          _Section(
            title: 'Lenses ✕ ↔ ↕',
            text: 'A ✕ lens flips itself and its four corners. A ↔ beam flips its whole row; '
                'a ↕ beam flips its whole column.',
            layout: ['ooo', 'oxo', 'o-o'],
            taps: [[1, 1]],
          ),
          _Section(
            title: 'Buoys on ropes ⚓',
            text: 'Buoys come in roped pairs. Tapping a buoy flips its neighbours AND its '
                'partner, wherever it floats.',
            layout: ['aoo', 'ooo', 'ooa'],
            taps: [[0, 0]],
          ),
          _Section(
            title: 'Three-colour lamps',
            text: 'At the lighthouse, lamps cycle dark → amber (one dot) → red (two dots) → '
                'dark. A red lamp needs one more tap; an amber lamp needs two.',
            layout: ['.o.', 'ooo', '.o.'],
            taps: [[1, 1]],
            modulus: 3,
          ),
          _Section(
            title: 'Daily Lamp and Night Watch',
            text: 'A new Daily Lamp appears every day — keep your streak going. Night Watch is '
                'an endless, timed run: each solve adds time, and hitting par adds more.',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.text,
    this.layout,
    this.taps,
    this.modulus = 2,
  });

  final String title;
  final String text;
  final List<String>? layout;
  final List<List<int>>? taps;
  final int modulus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: TideCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TideText.h2(context)),
            const SizedBox(height: 4),
            Text(text, style: TideText.body(context, color: TideColors.driftwood)),
            if (layout != null) ...[
              const SizedBox(height: 10),
              _Demo(layout: layout!, taps: taps!, modulus: modulus),
            ],
          ],
        ),
      ),
    );
  }
}

class _Demo extends StatefulWidget {
  const _Demo({required this.layout, required this.taps, required this.modulus});
  final List<String> layout;
  final List<List<int>> taps;
  final int modulus;

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  late Board _board = _fresh();
  int _rev = 0;
  int? _last;

  Board _fresh() => buildBoardFrom(
        BoardSpec.parse(widget.layout, modulus: widget.modulus),
        taps: widget.taps,
      );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: BoardView(
            board: _board,
            revision: _rev,
            lampColor: app.equipped(CosmeticSlot.color).color ?? TideColors.seafoamGreen,
            style: app.equipped(CosmeticSlot.style),
            lastTap: _last,
            onTap: (i) {
              if (_board.tap(i)) {
                TideFeedback.tap();
                setState(() {
                  _rev++;
                  _last = i;
                });
                if (_board.isSolved) TideFeedback.star();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _board.isSolved ? 'Calm! ✓' : 'Your turn — solve it in ${_board.par == 1 ? '1 tap' : '${_board.par} taps'}.',
                style: TideText.caption(context,
                    color: _board.isSolved ? TideColors.seafoamGreen : TideColors.pearl),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _board = _fresh();
                  _rev++;
                  _last = null;
                }),
                child: const Text('Reset demo'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Convenience push used from several screens.
void openHowToPlay(BuildContext context) =>
    Navigator.of(context).push(fadeRoute<void>(const HowToPlayScreen()));
