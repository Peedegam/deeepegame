import 'package:flutter_test/flutter_test.dart';
import 'package:harbor_lights/game/board.dart';
import 'package:harbor_lights/game/levels.dart';
import 'package:harbor_lights/game/solver.dart';

void main() {
  test('five districts in the expected order', () {
    expect(kDistricts.map((d) => d.id).toList(),
        ['pier', 'market', 'oldtown', 'shipyard', 'lighthouse']);
  });

  test('every district has 15 boards with unique names', () {
    for (final d in kDistricts) {
      expect(d.levels.length, 15, reason: d.id);
      final names = d.levels.map((l) => l.name).toSet();
      expect(names.length, 15, reason: '${d.id} has duplicate names');
    }
  });

  test('every board parses, is unsolved at start, and has a sane par', () {
    for (final d in kDistricts) {
      for (var i = 0; i < d.levels.length; i++) {
        final id = d.levelId(i);
        final board = buildLevelBoard(d, i);
        expect(board.isSolved, isFalse, reason: '$id starts solved');
        expect(board.par, greaterThan(0), reason: '$id par');
        expect(board.par, lessThanOrEqualTo(30), reason: '$id par too big');
        expect(board.spec.width, lessThanOrEqualTo(7), reason: '$id width');
        expect(board.spec.height, lessThanOrEqualTo(8), reason: '$id height');
        // Applying the solver's answer really solves it.
        final s = Solver.solve(board.spec, board.values)!;
        for (var t = 0; t < s.length; t++) {
          for (var k = 0; k < s[t]; k++) {
            board.tap(t);
          }
        }
        expect(board.isSolved, isTrue, reason: '$id solver answer');
      }
    }
  });

  test('par never decreases badly: last board of each district is a challenge',
      () {
    for (final d in kDistricts) {
      final first = buildLevelBoard(d, 0).par;
      final last = buildLevelBoard(d, 14).par;
      expect(last, greaterThan(first), reason: d.id);
    }
  });

  test('each district actually uses its mechanic', () {
    const mech = {
      'market': 'rusted',
      'oldtown': 'lens',
      'shipyard': 'buoy',
      'lighthouse': 'tricolor',
    };
    mech.forEach((id, feature) {
      final d = districtById(id);
      final using = d.levels
          .where((l) => BoardSpec.parse(l.layout, modulus: d.modulus)
              .features
              .contains(feature))
          .length;
      expect(using, greaterThanOrEqualTo(12), reason: '$id uses $feature');
    });
  });

  test('pier boards are not all plain squares', () {
    final shaped = districtById('pier')
        .levels
        .where((l) => BoardSpec.parse(l.layout).features.contains('holes'))
        .length;
    expect(shaped, greaterThanOrEqualTo(8));
  });
}
