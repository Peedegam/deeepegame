import 'board.dart';

/// Solves lamp boards exactly with Gaussian elimination over GF(p), p = 2 or 3.
///
/// Unknowns: how many times each tappable tile is tapped (0..p-1).
/// Equations: for every lamp, start value + Σ taps affecting it ≡ 0 (mod p).
///
/// Boards can have several solutions (the matrix may have a null space). To
/// find the *fewest taps* we enumerate the null space when it is small enough,
/// which it always is for the board sizes used in the game.
class Solver {
  Solver._();

  /// Max null-space combinations to search for the minimal solution.
  static const int _searchCap = 1 << 14;

  /// Taps per tile index (length = spec.length) that solve [values] with the
  /// fewest total taps, or null if unsolvable.
  static List<int>? solve(BoardSpec spec, List<int> values) {
    final p = spec.modulus;
    final vars = spec.tappableIndices.toList();
    final eqs = spec.lampIndices.toList();
    final nv = vars.length;
    final ne = eqs.length;
    if (eqs.every((e) => values[e] == 0)) return List.filled(spec.length, 0);
    if (nv == 0) return null;

    final eqRow = <int, int>{for (var k = 0; k < ne; k++) eqs[k]: k};
    // Augmented matrix ne × (nv + 1).
    final m = List.generate(ne, (_) => List<int>.filled(nv + 1, 0));
    for (var j = 0; j < nv; j++) {
      for (final cell in spec.effects[vars[j]]) {
        final k = eqRow[cell]!;
        m[k][j] = (m[k][j] + 1) % p;
      }
    }
    for (var k = 0; k < ne; k++) {
      m[k][nv] = (p - values[eqs[k]] % p) % p;
    }

    int inv(int a) => p == 2 ? 1 : (a == 1 ? 1 : 2); // inverses in GF(2)/GF(3)

    final pivotColOfRow = <int>[];
    var row = 0;
    for (var col = 0; col < nv && row < ne; col++) {
      var piv = -1;
      for (var r = row; r < ne; r++) {
        if (m[r][col] != 0) {
          piv = r;
          break;
        }
      }
      if (piv < 0) continue;
      final tmp = m[piv];
      m[piv] = m[row];
      m[row] = tmp;
      final s = inv(m[row][col]);
      if (s != 1) {
        for (var c = col; c <= nv; c++) {
          m[row][c] = (m[row][c] * s) % p;
        }
      }
      for (var r = 0; r < ne; r++) {
        if (r == row || m[r][col] == 0) continue;
        final f = m[r][col];
        for (var c = col; c <= nv; c++) {
          m[r][c] = ((m[r][c] - f * m[row][c]) % p + p) % p;
        }
      }
      pivotColOfRow.add(col);
      row++;
    }
    // Inconsistent row → unsolvable.
    for (var r = row; r < ne; r++) {
      if (m[r][nv] != 0) return null;
    }

    final isPivot = List<bool>.filled(nv, false);
    for (final c in pivotColOfRow) {
      isPivot[c] = true;
    }
    final free = [for (var j = 0; j < nv; j++) if (!isPivot[j]) j];

    // Solution for a given assignment of the free variables.
    List<int> build(List<int> freeVals) {
      final x = List<int>.filled(nv, 0);
      for (var f = 0; f < free.length; f++) {
        x[free[f]] = freeVals[f];
      }
      for (var r = pivotColOfRow.length - 1; r >= 0; r--) {
        final pc = pivotColOfRow[r];
        var v = m[r][nv];
        for (final fj in free) {
          if (m[r][fj] != 0) v -= m[r][fj] * x[fj];
        }
        x[pc] = ((v % p) + p) % p;
      }
      return x;
    }

    int weight(List<int> x) => x.fold(0, (a, b) => a + b);

    var best = build(List.filled(free.length, 0));
    var combos = 1;
    for (var i = 0; i < free.length && combos <= _searchCap; i++) {
      combos *= p;
    }
    if (free.isNotEmpty && combos <= _searchCap) {
      var bestW = weight(best);
      final fv = List<int>.filled(free.length, 0);
      for (var n = 1; n < combos; n++) {
        var t = n;
        for (var f = 0; f < free.length; f++) {
          fv[f] = t % p;
          t ~/= p;
        }
        final x = build(fv);
        final w = weight(x);
        if (w < bestW) {
          bestW = w;
          best = x;
        }
      }
    }

    final out = List<int>.filled(spec.length, 0);
    for (var j = 0; j < nv; j++) {
      out[vars[j]] = best[j];
    }
    return out;
  }

  /// Fewest taps that solve the board's current values (-1 if unsolvable).
  static int minimalTaps(BoardSpec spec, List<int> values) {
    final s = solve(spec, values);
    return s == null ? -1 : s.fold(0, (a, b) => a + b);
  }

  /// A tile index that is part of a fewest-taps solution from the current
  /// state, or null if solved/unsolvable.
  static int? hint(Board board) {
    final s = solve(board.spec, board.values);
    if (s == null) return null;
    for (var i = 0; i < s.length; i++) {
      if (s[i] > 0) return i;
    }
    return null;
  }
}
