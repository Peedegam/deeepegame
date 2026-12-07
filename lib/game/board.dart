/// The lamp-board model for Harbor Lights.
///
/// A board is a rectangular grid where every slot is either a hole (water or
/// rock — not part of the puzzle) or a lamp. Lamps hold a value in
/// `0 .. modulus-1`; 0 is dark. Tapping a lamp adds 1 (mod [BoardSpec.modulus])
/// to every lamp in its *effect set*. The board is solved when every lamp is 0.
///
/// Because every tap is a linear operation, any board can be solved (or proven
/// unsolvable) by Gaussian elimination — see `solver.dart`.
library;

/// What occupies a grid slot.
enum TileKind {
  /// Water/rock: not a lamp, never affected, never tappable.
  hole,

  /// A normal lamp the player can tap.
  lamp,

  /// A rusted lamp: it still has to go dark, but it cannot be tapped — only
  /// flipped by its neighbours.
  rusted,
}

/// The shape of lamps a tap affects.
enum Lens {
  /// Self plus the four orthogonal neighbours (the classic plus shape).
  cross,

  /// Self plus the four diagonal neighbours.
  diagonal,

  /// Every lamp in the same row.
  row,

  /// Every lamp in the same column.
  column,
}

class Tile {
  const Tile(this.kind, {this.lens = Lens.cross, this.partner});

  static const hole = Tile(TileKind.hole);

  final TileKind kind;
  final Lens lens;

  /// For a buoy: index of the buoy it is roped to. Tapping a buoy also flips
  /// its partner.
  final int? partner;

  bool get isLamp => kind != TileKind.hole;
  bool get isTappable => kind == TileKind.lamp;
  bool get isBuoy => partner != null;
}

/// The fixed layout of a board: its shape, tile types and rules.
class BoardSpec {
  BoardSpec({
    required this.width,
    required this.height,
    required List<Tile> tiles,
    this.modulus = 2,
  })  : assert(tiles.length == width * height),
        assert(modulus == 2 || modulus == 3),
        tiles = List.unmodifiable(tiles) {
    effects = List.unmodifiable(
      List.generate(tiles.length, (i) => List<int>.unmodifiable(_effectOf(i))),
    );
  }

  final int width;
  final int height;
  final List<Tile> tiles;

  /// 2 = lamps are on/off. 3 = lamps cycle dark → amber → red → dark.
  final int modulus;

  /// For each tile index, the lamp indices a tap there changes. Empty for
  /// holes and rusted lamps.
  late final List<List<int>> effects;

  int get length => tiles.length;
  int indexOf(int r, int c) => r * width + c;
  int rowOf(int i) => i ~/ width;
  int colOf(int i) => i % width;

  bool _isLampAt(int r, int c) =>
      r >= 0 && r < height && c >= 0 && c < width && tiles[indexOf(r, c)].isLamp;

  Iterable<int> get lampIndices sync* {
    for (var i = 0; i < tiles.length; i++) {
      if (tiles[i].isLamp) yield i;
    }
  }

  Iterable<int> get tappableIndices sync* {
    for (var i = 0; i < tiles.length; i++) {
      if (tiles[i].isTappable) yield i;
    }
  }

  List<int> _effectOf(int i) {
    final t = tiles[i];
    if (!t.isTappable) return const [];
    final r = rowOf(i), c = colOf(i);
    final out = <int>[];
    void add(int rr, int cc) {
      if (_isLampAt(rr, cc)) out.add(indexOf(rr, cc));
    }

    switch (t.lens) {
      case Lens.cross:
        add(r, c);
        add(r - 1, c);
        add(r + 1, c);
        add(r, c - 1);
        add(r, c + 1);
      case Lens.diagonal:
        add(r, c);
        add(r - 1, c - 1);
        add(r - 1, c + 1);
        add(r + 1, c - 1);
        add(r + 1, c + 1);
      case Lens.row:
        for (var cc = 0; cc < width; cc++) {
          add(r, cc);
        }
      case Lens.column:
        for (var rr = 0; rr < height; rr++) {
          add(rr, c);
        }
    }
    final p = t.partner;
    if (p != null && !out.contains(p)) out.add(p);
    return out;
  }

  /// Parses an ASCII layout. Every row must be the same length.
  ///
  /// Legend:
  /// - `.` hole (water/rock)
  /// - `o` lamp (plus-shaped tap)
  /// - `#` rusted lamp (cannot be tapped)
  /// - `x` diagonal lens (flips the ✕ corners)
  /// - `-` row beam (flips its whole row)
  /// - `|` column beam (flips its whole column)
  /// - `a`–`e` buoys: two cells with the same letter are roped together
  static BoardSpec parse(List<String> rows, {int modulus = 2}) {
    if (rows.isEmpty) throw const FormatException('empty layout');
    final width = rows.first.length;
    final height = rows.length;
    final tiles = List<Tile>.filled(width * height, Tile.hole);
    final buoys = <String, List<int>>{};
    for (var r = 0; r < height; r++) {
      final row = rows[r];
      if (row.length != width) {
        throw FormatException('row $r has length ${row.length}, expected $width');
      }
      for (var c = 0; c < width; c++) {
        final ch = row[c];
        final i = r * width + c;
        switch (ch) {
          case '.':
            tiles[i] = Tile.hole;
          case 'o':
            tiles[i] = const Tile(TileKind.lamp);
          case '#':
            tiles[i] = const Tile(TileKind.rusted);
          case 'x':
            tiles[i] = const Tile(TileKind.lamp, lens: Lens.diagonal);
          case '-':
            tiles[i] = const Tile(TileKind.lamp, lens: Lens.row);
          case '|':
            tiles[i] = const Tile(TileKind.lamp, lens: Lens.column);
          case 'a' || 'b' || 'c' || 'd' || 'e':
            (buoys[ch] ??= []).add(i);
          default:
            throw FormatException('unknown tile "$ch" at row $r col $c');
        }
      }
    }
    buoys.forEach((letter, cells) {
      if (cells.length != 2) {
        throw FormatException('buoy "$letter" appears ${cells.length} times, expected 2');
      }
      tiles[cells[0]] = Tile(TileKind.lamp, partner: cells[1]);
      tiles[cells[1]] = Tile(TileKind.lamp, partner: cells[0]);
    });
    return BoardSpec(width: width, height: height, tiles: tiles, modulus: modulus);
  }

  /// Which special mechanics this board uses (for tips and the daily).
  Set<String> get features {
    final f = <String>{};
    if (tiles.any((t) => t.kind == TileKind.hole)) f.add('holes');
    if (tiles.any((t) => t.kind == TileKind.rusted)) f.add('rusted');
    if (tiles.any((t) => t.isTappable && t.lens != Lens.cross)) f.add('lens');
    if (tiles.any((t) => t.isBuoy)) f.add('buoy');
    if (modulus == 3) f.add('tricolor');
    return f;
  }
}

/// A live board: a [BoardSpec] plus lamp values, tap count and undo history.
class Board {
  Board(this.spec, List<int> start, {this.par = 0})
      : assert(start.length == spec.length),
        start = List.unmodifiable(start),
        values = List<int>.from(start);

  final BoardSpec spec;

  /// The values the board started with (for Restart).
  final List<int> start;
  final List<int> values;

  /// Fewest taps that solve [start]. Set by the solver when the board spawns.
  int par;

  int moves = 0;

  /// True once the player has used Undo on this board.
  bool usedUndo = false;

  final List<int> _history = [];

  int get modulus => spec.modulus;
  bool get canUndo => _history.isNotEmpty;
  bool get isSolved => values.every((v) => v == 0);
  int get litCount => values.where((v) => v != 0).length;

  void _apply(int i, int times) {
    for (final e in spec.effects[i]) {
      values[e] = (values[e] + times) % modulus;
    }
  }

  /// Player taps tile [i]. Returns false if the tile can't be tapped.
  bool tap(int i) {
    if (!spec.tiles[i].isTappable || isSolved) return false;
    _apply(i, 1);
    _history.add(i);
    moves++;
    return true;
  }

  /// Reverses the last tap. Returns the tile index undone, or null.
  int? undo() {
    if (_history.isEmpty) return null;
    final i = _history.removeLast();
    _apply(i, modulus - 1);
    moves--;
    usedUndo = true;
    return i;
  }

  /// Back to the starting layout; tap count and history cleared.
  void restart() {
    for (var i = 0; i < values.length; i++) {
      values[i] = start[i];
    }
    _history.clear();
    moves = 0;
  }
}
