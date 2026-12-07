import 'dart:math' as math;

import 'board.dart';
import 'district_data.dart';
import 'solver.dart';

/// One hand-designed campaign board.
///
/// The [layout] is ASCII (see [BoardSpec.parse] for the legend). The starting
/// lamps are produced by tapping cells on an all-dark board, so every board is
/// solvable by construction:
/// - [taps]: exact `[row, col]` cells tapped to build the start (tutorials), or
/// - [scramble] distinct random tappable cells, picked with [seed].
class LevelDef {
  const LevelDef({
    required this.name,
    required this.layout,
    this.taps,
    this.scramble = 0,
    this.seed = 1,
    this.minPar = 1,
    this.tip,
    this.guided = false,
  });

  final String name;
  final List<String> layout;
  final List<List<int>>? taps;
  final int scramble;
  final int seed;

  /// Re-roll the scramble until the true par is at least this.
  final int minPar;

  /// One-line lesson shown above the board (tutorial boards).
  final String? tip;

  /// Show the first correct tap glowing before the player starts.
  final bool guided;
}

/// A harbour district: one chapter of 15 boards that introduces one idea.
class District {
  const District({
    required this.id,
    required this.name,
    required this.building,
    required this.intro,
    required this.mechanic,
    required this.starsToUnlock,
    required this.levels,
    this.modulus = 2,
  });

  final String id;
  final String name;

  /// What lights up on the harbour map when boards here are solved.
  final String building;

  /// Shown when the district opens.
  final String intro;

  /// Short name of the new mechanic.
  final String mechanic;

  /// Total stars (across the campaign) needed to open this district.
  final int starsToUnlock;
  final List<LevelDef> levels;
  final int modulus;

  int get index => kDistricts.indexOf(this);
  String levelId(int i) => '$id-${i + 1}';
}

/// All five districts in order.
List<District> get kDistricts => districtData;

District districtById(String id) => kDistricts.firstWhere((d) => d.id == id);

/// Builds the playable board for a campaign level.
Board buildLevelBoard(District d, int levelIndex) {
  final def = d.levels[levelIndex];
  final spec = BoardSpec.parse(def.layout, modulus: d.modulus);
  return buildBoardFrom(spec,
      taps: def.taps, scramble: def.scramble, seed: def.seed, minPar: def.minPar);
}

/// Shared start-state builder for campaign and generated boards.
Board buildBoardFrom(
  BoardSpec spec, {
  List<List<int>>? taps,
  int scramble = 0,
  int seed = 1,
  int minPar = 1,
}) {
  List<int> values;
  if (taps != null) {
    values = List<int>.filled(spec.length, 0);
    for (final t in taps) {
      final i = spec.indexOf(t[0], t[1]);
      for (final e in spec.effects[i]) {
        values[e] = (values[e] + 1) % spec.modulus;
      }
    }
  } else {
    final tappable = spec.tappableIndices.toList();
    final want = scramble.clamp(1, tappable.length);
    var best = <int>[];
    var bestPar = -1;
    for (var attempt = 0; attempt < 40; attempt++) {
      final rng = math.Random(seed * 7919 + attempt);
      final v = List<int>.filled(spec.length, 0);
      final picks = (List<int>.from(tappable)..shuffle(rng)).take(want);
      for (final i in picks) {
        final times = spec.modulus == 3 ? 1 + rng.nextInt(2) : 1;
        for (final e in spec.effects[i]) {
          v[e] = (v[e] + times) % spec.modulus;
        }
      }
      if (v.every((x) => x == 0)) continue;
      final par = Solver.minimalTaps(spec, v);
      if (par > bestPar) {
        best = v;
        bestPar = par;
      }
      if (par >= minPar) break;
    }
    values = best.isEmpty ? _fallback(spec) : best;
  }
  final par = Solver.minimalTaps(spec, values);
  return Board(spec, values, par: par < 0 ? 0 : par);
}

List<int> _fallback(BoardSpec spec) {
  final v = List<int>.filled(spec.length, 0);
  final i = spec.tappableIndices.first;
  for (final e in spec.effects[i]) {
    v[e] = 1;
  }
  return v;
}
