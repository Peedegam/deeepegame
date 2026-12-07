import 'dart:math' as math;

import 'board.dart';
import 'levels.dart';

/// Builds random (but always solvable) boards for the Daily Lamp and
/// Night Watch. Deterministic for a given seed.
class BoardGenerator {
  BoardGenerator._();

  /// [difficulty] starts at 1 and grows without bound; [features] limits which
  /// mechanics may appear: holes, rusted, lens, buoy, tricolor.
  static Board generate({
    required int seed,
    required int difficulty,
    required Set<String> features,
  }) {
    final rng = math.Random(seed);
    final tricolor = features.contains('tricolor') &&
        (features.length == 1 || rng.nextDouble() < 0.35);
    final maxSide = tricolor ? 5 : 6;
    final w = (3 + difficulty ~/ 3).clamp(3, maxSide);
    final h = (w + (rng.nextBool() ? 1 : 0)).clamp(3, maxSide + 1);
    final grid = List.generate(h, (_) => List<String>.filled(w, 'o'));

    // Mirror-symmetric holes so shapes look designed, not noisy.
    if (features.contains('holes') && w >= 4) {
      final holes = rng.nextInt((w * h) ~/ 8 + 1);
      for (var k = 0; k < holes; k++) {
        final r = rng.nextInt(h);
        final c = rng.nextInt((w + 1) ~/ 2);
        grid[r][c] = '.';
        grid[r][w - 1 - c] = '.';
      }
    }

    List<List<int>> lamps() => [
          for (var r = 0; r < h; r++)
            for (var c = 0; c < w; c++)
              if (grid[r][c] == 'o') [r, c]
        ];

    if (features.contains('rusted')) {
      final n = 1 + rng.nextInt(2 + difficulty ~/ 6);
      for (var k = 0; k < n; k++) {
        final l = lamps();
        if (l.length < 6) break;
        final p = l[rng.nextInt(l.length)];
        grid[p[0]][p[1]] = '#';
      }
    }
    if (features.contains('lens')) {
      const lenses = ['x', '-', '|'];
      final n = 1 + rng.nextInt(3);
      for (var k = 0; k < n; k++) {
        final l = lamps();
        if (l.isEmpty) break;
        final p = l[rng.nextInt(l.length)];
        grid[p[0]][p[1]] = lenses[rng.nextInt(lenses.length)];
      }
    }
    if (features.contains('buoy')) {
      const letters = ['a', 'b', 'c'];
      final pairs = 1 + rng.nextInt(2);
      for (var k = 0; k < pairs; k++) {
        final l = lamps();
        if (l.length < 4) break;
        final a = l[rng.nextInt(l.length)];
        // Partner at least 2 steps away so the rope matters.
        final far = l
            .where((p) => (p[0] - a[0]).abs() + (p[1] - a[1]).abs() >= 2)
            .toList();
        if (far.isEmpty) break;
        final b = far[rng.nextInt(far.length)];
        grid[a[0]][a[1]] = letters[k];
        grid[b[0]][b[1]] = letters[k];
      }
    }

    final spec = BoardSpec.parse(
      [for (final row in grid) row.join()],
      modulus: tricolor ? 3 : 2,
    );
    final tappable = spec.tappableIndices.length;
    final scramble = (2 + difficulty).clamp(2, (tappable * 0.6).ceil());
    return buildBoardFrom(
      spec,
      scramble: scramble,
      seed: seed,
      minPar: (scramble * 0.6).floor().clamp(1, 30),
    );
  }

  /// Mechanic of the day: a different flavour each weekday.
  static Set<String> dailyFeatures(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return {'holes'};
      case DateTime.tuesday:
        return {'holes', 'rusted'};
      case DateTime.wednesday:
        return {'lens'};
      case DateTime.thursday:
        return {'buoy'};
      case DateTime.friday:
        return {'rusted', 'lens'};
      case DateTime.saturday:
        return {'holes', 'buoy', 'lens'};
      default:
        return {'tricolor'};
    }
  }

  static String dailyFlavour(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Shaped pier';
      case DateTime.tuesday:
        return 'Rusted lamps';
      case DateTime.wednesday:
        return 'Lenses';
      case DateTime.thursday:
        return 'Roped buoys';
      case DateTime.friday:
        return 'Rust and glass';
      case DateTime.saturday:
        return 'Busy harbour';
      default:
        return 'Three-colour lamps';
    }
  }

  /// Today's Daily Lamp — the same board for everyone on the same date.
  static Board daily(DateTime d) => generate(
        seed: d.year * 10000 + d.month * 100 + d.day,
        difficulty: 6,
        features: dailyFeatures(d),
      );
}
