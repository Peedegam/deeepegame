import 'package:flutter_test/flutter_test.dart';
import 'package:harbor_lights/game/board.dart';
import 'package:harbor_lights/game/levels.dart';
import 'package:harbor_lights/game/solver.dart';

Board _boardFromTaps(List<String> layout, List<List<int>> taps,
        {int modulus = 2}) =>
    buildBoardFrom(BoardSpec.parse(layout, modulus: modulus), taps: taps);

void main() {
  group('parsing', () {
    test('holes are not lamps and never change', () {
      final spec = BoardSpec.parse(['.o.', 'ooo', '.o.']);
      expect(spec.lampIndices.length, 5);
      expect(spec.effects[spec.indexOf(1, 1)].length, 5);
      expect(spec.effects[spec.indexOf(0, 1)].length, 2); // self + below
    });

    test('rejects ragged rows, unknown tiles and unpaired buoys', () {
      expect(() => BoardSpec.parse(['oo', 'o']), throwsFormatException);
      expect(() => BoardSpec.parse(['oz']), throwsFormatException);
      expect(() => BoardSpec.parse(['ao', 'oo']), throwsFormatException);
    });
  });

  group('tile rules', () {
    test('rusted lamps cannot be tapped but are flipped by neighbours', () {
      final b = _boardFromTaps(['ooo', 'o#o', 'ooo'], [
        [0, 1]
      ]);
      final rusted = b.spec.indexOf(1, 1);
      expect(b.values[rusted], 1);
      expect(b.tap(rusted), isFalse);
      expect(b.par, 1);
    });

    test('diagonal lens flips the corners', () {
      final spec = BoardSpec.parse(['ooo', 'oxo', 'ooo']);
      final e = spec.effects[spec.indexOf(1, 1)].toSet();
      expect(e, {0, 2, 4, 6, 8});
    });

    test('row and column beams flip whole lines, skipping holes', () {
      final spec = BoardSpec.parse(['o-.o', 'oooo', 'o|oo']);
      expect(spec.effects[spec.indexOf(0, 1)].toSet(), {0, 1, 3});
      expect(spec.effects[spec.indexOf(2, 1)].toSet(),
          {spec.indexOf(0, 1), spec.indexOf(1, 1), spec.indexOf(2, 1)});
    });

    test('buoys flip their roped partner', () {
      final spec = BoardSpec.parse(['aoo', 'ooo', 'ooa']);
      expect(spec.effects[0].toSet(), {0, 1, 3, 8});
    });

    test('three-colour lamps cycle and need the right number of taps', () {
      final b = _boardFromTaps(['.o.', 'ooo', '.o.'], [
        [1, 1]
      ], modulus: 3);
      // Each lamp is at 1 (amber); two more taps on the centre clear it.
      expect(b.par, 2);
      b.tap(b.spec.indexOf(1, 1));
      expect(b.values[b.spec.indexOf(1, 1)], 2);
      b.tap(b.spec.indexOf(1, 1));
      expect(b.isSolved, isTrue);
    });
  });

  group('board state', () {
    test('undo reverses a tap and counts down', () {
      final b = _boardFromTaps(['ooo', 'ooo', 'ooo'], [
        [0, 0]
      ]);
      final before = List<int>.from(b.values);
      b.tap(4);
      expect(b.moves, 1);
      expect(b.undo(), 4);
      expect(b.values, before);
      expect(b.moves, 0);
      expect(b.usedUndo, isTrue);
    });

    test('undo works for three-colour lamps', () {
      final b = _boardFromTaps(['ooo', 'ooo'], [
        [0, 0]
      ], modulus: 3);
      final before = List<int>.from(b.values);
      b.tap(2);
      b.tap(2);
      b.undo();
      b.undo();
      expect(b.values, before);
    });

    test('restart returns to the start', () {
      final b = _boardFromTaps(['ooo', 'ooo', 'ooo'], [
        [1, 1]
      ]);
      b.tap(0);
      b.tap(8);
      b.restart();
      expect(b.values, b.start);
      expect(b.moves, 0);
    });
  });

  group('solver', () {
    test('finds the true minimum, not just the scramble length', () {
      // Tapping the same cell twice cancels out: par should be 1.
      final b = _boardFromTaps(['ooo', 'ooo', 'ooo'], [
        [0, 0],
        [1, 1],
        [1, 1]
      ]);
      expect(b.par, 1);
    });

    test('solves generated 5×5 boards exactly', () {
      for (var seed = 1; seed < 30; seed++) {
        final b = buildBoardFrom(
            BoardSpec.parse(['ooooo', 'ooooo', 'ooooo', 'ooooo', 'ooooo']),
            scramble: 8,
            seed: seed);
        final s = Solver.solve(b.spec, b.values)!;
        expect(s.fold<int>(0, (a, x) => a + x), b.par);
        for (var i = 0; i < s.length; i++) {
          if (s[i] == 1) b.tap(i);
        }
        expect(b.isSolved, isTrue, reason: 'seed $seed');
      }
    });

    test('reports unsolvable boards', () {
      // 1×2 with one rusted lamp: the rusted lamp alone can never change alone.
      final spec = BoardSpec.parse(['o#', '..']);
      expect(Solver.solve(spec, [0, 1, 0, 0]), isNull);
    });

    test('hint is the first step of a minimal solution', () {
      final b = _boardFromTaps(['ooo', 'ooo', 'ooo'], [
        [2, 2]
      ]);
      expect(Solver.hint(b), 8);
    });
  });
}
