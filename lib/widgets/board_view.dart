import 'dart:async';

import 'package:flutter/material.dart';

import '../data/cosmetics.dart';
import '../game/board.dart';
import '../theme/tide_colors.dart';

/// Colours for three-colour lamps: amber (1) and red (2).
const Color kAmberLamp = Color(0xFFFFB347);
const Color kRedLamp = Color(0xFFE8541E);

/// Distinct rope colours for buoy pairs.
const List<Color> _ropeColors = [
  Color(0xFFF2D36B),
  Color(0xFF9AD0F5),
  Color(0xFFF59AC8),
  Color(0xFFB5F59A),
  Color(0xFFD1B3FF),
];

/// Renders a [Board] and reports taps. Lamps animate in a ripple outward from
/// the tapped tile so the player can see exactly what each tap changed.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.board,
    required this.revision,
    required this.lampColor,
    required this.style,
    this.lastTap,
    this.hintIndex,
    this.onTap,
    this.maxCell = 84,
  });

  final Board board;

  /// Bump whenever the board changes so lamps re-read their values.
  final int revision;
  final Color lampColor;
  final Cosmetic style;

  /// Index of the most recent tap/undo (ripple origin).
  final int? lastTap;
  final int? hintIndex;
  final void Function(int index)? onTap;
  final double maxCell;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> {
  @override
  Widget build(BuildContext context) {
    final b = widget.board;
    final spec = b.spec;
    return LayoutBuilder(builder: (context, box) {
      final cell = [
        box.maxWidth / spec.width,
        box.maxHeight.isFinite ? box.maxHeight / spec.height : double.infinity,
        widget.maxCell,
      ].reduce((a, c) => a < c ? a : c);
      final w = cell * spec.width;
      final h = cell * spec.height;
      final origin = widget.lastTap;

      int delayFor(int i) {
        if (origin == null) return 0;
        if (spec.tiles[origin].partner == i) return 140;
        final d = (spec.rowOf(i) - spec.rowOf(origin)).abs() +
            (spec.colOf(i) - spec.colOf(origin)).abs();
        return (d * 45).clamp(0, 260);
      }

      final buoyColor = <int, Color>{};
      var k = 0;
      for (var i = 0; i < spec.length; i++) {
        final p = spec.tiles[i].partner;
        if (p != null && p > i) {
          final c = _ropeColors[k++ % _ropeColors.length];
          buoyColor[i] = c;
          buoyColor[p] = c;
        }
      }

      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RopePainter(spec: spec, cell: cell, colors: buoyColor),
                ),
              ),
              for (var i = 0; i < spec.length; i++)
                if (spec.tiles[i].isLamp)
                  Positioned(
                    left: spec.colOf(i) * cell,
                    top: spec.rowOf(i) * cell,
                    width: cell,
                    height: cell,
                    child: Padding(
                      padding: EdgeInsets.all(cell * 0.07),
                      child: _LampTile(
                        key: ValueKey('lamp-$i'),
                        tile: spec.tiles[i],
                        value: b.values[i],
                        modulus: spec.modulus,
                        row: spec.rowOf(i),
                        col: spec.colOf(i),
                        delayMs: delayFor(i),
                        revision: widget.revision,
                        lampColor: widget.lampColor,
                        style: widget.style,
                        ropeColor: buoyColor[i],
                        hinted: widget.hintIndex == i,
                        onTap: widget.onTap == null ? null : () => widget.onTap!(i),
                      ),
                    ),
                  )
                else
                  Positioned(
                    left: spec.colOf(i) * cell,
                    top: spec.rowOf(i) * cell,
                    width: cell,
                    height: cell,
                    child: const _Water(),
                  ),
            ],
          ),
        ),
      );
    });
  }
}

class _Water extends StatelessWidget {
  const _Water();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: Icon(Icons.waves_rounded,
            size: 18, color: TideColors.seaFoam.withValues(alpha: 0.10)),
      ),
    );
  }
}

class _RopePainter extends CustomPainter {
  _RopePainter({required this.spec, required this.cell, required this.colors});
  final BoardSpec spec;
  final double cell;
  final Map<int, Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < spec.length; i++) {
      final p = spec.tiles[i].partner;
      if (p == null || p < i) continue;
      final a = Offset((spec.colOf(i) + 0.5) * cell, (spec.rowOf(i) + 0.5) * cell);
      final b = Offset((spec.colOf(p) + 0.5) * cell, (spec.rowOf(p) + 0.5) * cell);
      final paint = Paint()
        ..color = (colors[i] ?? TideColors.seaFoam).withValues(alpha: 0.45)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      // Dashed rope.
      final total = (b - a).distance;
      const dash = 7.0, gap = 6.0;
      final dir = (b - a) / total;
      var t = 0.0;
      while (t < total) {
        final e = (t + dash).clamp(0, total).toDouble();
        canvas.drawLine(a + dir * t, a + dir * e, paint);
        t = e + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_RopePainter old) => old.spec != spec || old.cell != cell;
}

class _LampTile extends StatefulWidget {
  const _LampTile({
    super.key,
    required this.tile,
    required this.value,
    required this.modulus,
    required this.row,
    required this.col,
    required this.delayMs,
    required this.revision,
    required this.lampColor,
    required this.style,
    required this.ropeColor,
    required this.hinted,
    required this.onTap,
  });

  final Tile tile;
  final int value;
  final int modulus;
  final int row;
  final int col;
  final int delayMs;
  final int revision;
  final Color lampColor;
  final Cosmetic style;
  final Color? ropeColor;
  final bool hinted;
  final VoidCallback? onTap;

  @override
  State<_LampTile> createState() => _LampTileState();
}

class _LampTileState extends State<_LampTile> with TickerProviderStateMixin {
  late int _shown = widget.value;
  Timer? _timer;
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.hinted) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_LampTile old) {
    super.didUpdateWidget(old);
    if (widget.value != _shown) {
      _timer?.cancel();
      void show() {
        if (!mounted) return;
        setState(() => _shown = widget.value);
        _pop.forward(from: 0);
      }

      if (widget.delayMs == 0) {
        show();
      } else {
        _timer = Timer(Duration(milliseconds: widget.delayMs), show);
      }
    }
    if (widget.hinted && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.hinted && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pop.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Color get _glow {
    if (widget.modulus == 3) return _shown == 2 ? kRedLamp : kAmberLamp;
    return widget.lampColor;
  }

  String get _semantics {
    final t = widget.tile;
    final state = _shown == 0
        ? 'dark'
        : widget.modulus == 3
            ? (_shown == 1 ? 'amber, needs two taps' : 'red, needs one tap')
            : 'lit';
    final kind = t.kind == TileKind.rusted
        ? 'rusted lamp, cannot be tapped'
        : t.isBuoy
            ? 'buoy roped to a partner'
            : switch (t.lens) {
                Lens.cross => 'lamp',
                Lens.diagonal => 'diagonal lens',
                Lens.row => 'row beam',
                Lens.column => 'column beam',
              };
    return 'Row ${widget.row + 1}, column ${widget.col + 1}: $kind, $state'
        '${widget.hinted ? ', suggested tap' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tile;
    final lit = _shown != 0;
    final rusted = t.kind == TileKind.rusted;
    final glow = _glow;
    final iconLit = widget.style.litIcon ?? Icons.lightbulb;
    final iconDark = widget.style.darkIcon ?? Icons.lightbulb_outline;

    final body = AnimatedBuilder(
      animation: Listenable.merge([_pop, _pulse]),
      builder: (context, child) {
        final p = _pop.value;
        final scale = 1 + 0.12 * (p < 0.5 ? p * 2 : (1 - p) * 2);
        final pulse = _pulse.value;
        return Transform.scale(
          scale: scale,
          child: LayoutBuilder(builder: (context, box) {
            final s = box.maxWidth;
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(s * 0.22),
                      color: lit ? null : TideColors.tideNight.withValues(alpha: 0.6),
                      gradient: lit
                          ? RadialGradient(
                              colors: [TideColors.whiteHot, glow],
                              radius: 0.85,
                            )
                          : null,
                      border: Border.all(
                        color: widget.hinted
                            ? Color.lerp(TideColors.seaFoam, TideColors.whiteHot, pulse)!
                            : rusted
                                ? const Color(0xFFB0643A)
                                : lit
                                    ? TideColors.whiteHot.withValues(alpha: 0.8)
                                    : (widget.ropeColor ?? TideColors.wetSand),
                        width: widget.hinted ? 4 : (rusted ? 3 : 1.5),
                      ),
                      boxShadow: [
                        if (lit)
                          BoxShadow(
                              color: glow.withValues(alpha: 0.65),
                              blurRadius: s * 0.3,
                              spreadRadius: 1),
                        if (widget.hinted)
                          BoxShadow(
                              color: TideColors.seaFoam.withValues(alpha: 0.3 + 0.4 * pulse),
                              blurRadius: 20,
                              spreadRadius: 2),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Icon(
                    lit ? iconLit : iconDark,
                    size: s * 0.42,
                    color: lit
                        ? TideColors.tideNight.withValues(alpha: 0.7)
                        : (rusted
                            ? const Color(0xFFB0643A).withValues(alpha: 0.7)
                            : TideColors.driftwood.withValues(alpha: 0.35)),
                  ),
                ),
                // Three-colour pips: the number of dots = taps still needed
                // is NOT shown; dots show the lamp's step (1 amber, 2 red) so
                // colour is never the only cue.
                if (widget.modulus == 3 && lit)
                  Positioned(
                    bottom: s * 0.08,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _shown,
                        (_) => Container(
                          width: s * 0.1,
                          height: s * 0.1,
                          margin: EdgeInsets.symmetric(horizontal: s * 0.03),
                          decoration: const BoxDecoration(
                            color: TideColors.tideNight,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (rusted) _corner(s, Icons.lock_rounded, const Color(0xFFB0643A)),
                if (t.isTappable && t.lens != Lens.cross)
                  _badge(s, switch (t.lens) {
                    Lens.diagonal => '✕',
                    Lens.row => '↔',
                    Lens.column => '↕',
                    Lens.cross => '',
                  }),
                if (t.isBuoy)
                  _corner(s, Icons.anchor_rounded, widget.ropeColor ?? TideColors.seaFoam),
              ],
            );
          }),
        );
      },
    );

    return Semantics(
      button: t.isTappable,
      label: _semantics,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: t.isTappable ? widget.onTap : null,
        child: body,
      ),
    );
  }

  Widget _corner(double s, IconData icon, Color color) => Positioned(
        top: s * 0.04,
        right: s * 0.04,
        child: Icon(icon, size: s * 0.24, color: color),
      );

  Widget _badge(double s, String glyph) => Positioned(
        top: s * 0.02,
        left: s * 0.08,
        child: Text(
          glyph,
          style: TextStyle(
            fontSize: s * 0.24,
            fontWeight: FontWeight.w700,
            color: _shown != 0 ? TideColors.tideNight : TideColors.seaFoam,
          ),
        ),
      );
}
