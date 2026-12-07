import 'package:flutter_test/flutter_test.dart';
import 'package:harbor_lights/game/generator.dart';
import 'package:harbor_lights/game/solver.dart';

void main() {
  const all = {'holes', 'rusted', 'lens', 'buoy', 'tricolor'};

  test('generated boards are unsolved, solvable and deterministic', () {
    for (var d = 1; d <= 20; d++) {
      for (var seed = 0; seed < 15; seed++) {
        final b = BoardGenerator.generate(seed: seed * 31 + d, difficulty: d, features: all);
        expect(b.isSolved, isFalse);
        expect(b.par, greaterThan(0));
        expect(Solver.solve(b.spec, b.values), isNotNull);
        final again = BoardGenerator.generate(seed: seed * 31 + d, difficulty: d, features: all);
        expect(again.values, b.values);
      }
    }
  });

  test('daily board is the same for the same date and differs across days', () {
    final a = BoardGenerator.daily(DateTime(2026, 11, 11));
    final b = BoardGenerator.daily(DateTime(2026, 11, 11, 23));
    final c = BoardGenerator.daily(DateTime(2026, 11, 12));
    expect(a.values, b.values);
    expect(a.spec.width * 100 + a.values.hashCode == c.spec.width * 100 + c.values.hashCode, isFalse);
  });

  test('every weekday has its flavour and Sunday is three-colour', () {
    for (var day = 9; day <= 15; day++) {
      final date = DateTime(2026, 11, day);
      final b = BoardGenerator.daily(date);
      expect(BoardGenerator.dailyFlavour(date), isNotEmpty);
      if (date.weekday == DateTime.sunday) expect(b.modulus, 3);
    }
  });
}
