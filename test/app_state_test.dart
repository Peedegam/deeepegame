import 'package:flutter_test/flutter_test.dart';
import 'package:harbor_lights/data/app_state.dart';
import 'package:harbor_lights/data/cosmetics.dart';
import 'package:harbor_lights/data/save_store.dart';
import 'package:harbor_lights/game/board.dart';
import 'package:harbor_lights/game/levels.dart';
import 'package:harbor_lights/game/solver.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Solves a board with exactly [extra] wasted taps beyond par.
Board solvedBoard(District d, int i, {int extra = 0}) {
  final b = buildLevelBoard(d, i);
  // Waste taps in pairs (tap + tap again is a no-op for mod 2; mod 3 needs 3).
  final t = b.spec.tappableIndices.first;
  for (var k = 0; k < extra; k++) {
    b.tap(t);
  }
  final s = Solver.solve(b.spec, b.values)!;
  for (var j = 0; j < s.length; j++) {
    for (var k = 0; k < s[j]; k++) {
      b.tap(j);
    }
  }
  expect(b.isSolved, isTrue);
  return b;
}

Future<AppState> freshState({DateTime? now}) async {
  SharedPreferences.setMockInitialValues({});
  final store = await SaveStore.open();
  return AppState(store, clock: now == null ? null : () => now);
}

void main() {
  test('stars from taps vs par', () {
    expect(starsFor(4, 5), 3);
    expect(starsFor(5, 5), 3);
    expect(starsFor(7, 5), 2);
    expect(starsFor(8, 5), 1);
  });

  test('levels unlock in order; districts need finale + stars', () async {
    final app = await freshState();
    final pier = kDistricts[0];
    final market = kDistricts[1];
    expect(app.isLevelUnlocked(pier, 0), isTrue);
    expect(app.isLevelUnlocked(pier, 1), isFalse);
    expect(app.isDistrictUnlocked(market), isFalse);

    await app.recordCampaignSolve(pier, 0, solvedBoard(pier, 0));
    expect(app.isLevelUnlocked(pier, 1), isTrue);

    for (var i = 1; i < 15; i++) {
      await app.recordCampaignSolve(pier, i, solvedBoard(pier, i));
    }
    expect(app.isDistrictComplete(pier), isTrue);
    expect(app.totalStars, 45);
    expect(app.isDistrictUnlocked(market), isTrue);
  });

  test('first clear pays more than a replay, improvements pay the difference',
      () async {
    final app = await freshState();
    final pier = kDistricts[0];
    final r1 = await app.recordCampaignSolve(pier, 3, solvedBoard(pier, 3, extra: 4));
    expect(r1.firstClear, isTrue);
    expect(r1.stars, lessThan(3));
    final r2 = await app.recordCampaignSolve(pier, 3, solvedBoard(pier, 3));
    expect(r2.stars, 3);
    expect(r2.shells, 5 * (3 - r1.stars));
    final r3 = await app.recordCampaignSolve(pier, 3, solvedBoard(pier, 3));
    expect(r3.shells, 2);
    expect(app.starsForLevel(pier.levelId(3)), 3);
  });

  test('3-star first clears give lantern oil, capped at 10', () async {
    final app = await freshState();
    expect(app.oil, 5);
    final pier = kDistricts[0];
    for (var i = 0; i < 8; i++) {
      await app.recordCampaignSolve(pier, i, solvedBoard(pier, i));
    }
    expect(app.oil, 10);
    expect(await app.spendOil(), isTrue);
    expect(app.oil, 9);
  });

  test('daily streak counts consecutive days', () async {
    var now = DateTime(2026, 11, 10, 9);
    SharedPreferences.setMockInitialValues({});
    final store = await SaveStore.open();
    final app = AppState(store, clock: () => now);
    final b = solvedBoard(kDistricts[0], 0);
    await app.recordDailySolve('2026-11-08', b);
    await app.recordDailySolve('2026-11-09', b);
    expect(app.dailyStreak, 2); // today not solved yet: counts to yesterday
    final r = await app.recordDailySolve('2026-11-10', b);
    expect(r.oil, 1);
    expect(app.dailyStreak, 3);
    final again = await app.recordDailySolve('2026-11-10', b);
    expect(again.shells, 3); // replays pay a token amount
    now = DateTime(2026, 11, 12);
    expect(app.dailyStreak, 0);
  });

  test('shop: cannot buy without shells; buying equips; no randomness', () async {
    final app = await freshState();
    final aqua = cosmeticById('color:aqua');
    expect(await app.buy(aqua), isFalse);
    expect(app.owns('color:seafoam'), isTrue);
    final pier = kDistricts[0];
    for (var i = 0; i < 4; i++) {
      await app.recordCampaignSolve(pier, i, solvedBoard(pier, i));
    }
    final before = app.shells;
    expect(before, greaterThanOrEqualTo(aqua.price));
    expect(await app.buy(aqua), isTrue);
    expect(app.shells, before - aqua.price);
    expect(app.equippedId(CosmeticSlot.color), 'color:aqua');
  });

  test('achievements unlock once and pay shells', () async {
    final app = await freshState();
    final pier = kDistricts[0];
    final r = await app.recordCampaignSolve(pier, 0, solvedBoard(pier, 0));
    expect(r.unlockedAchievements.map((a) => a.id), contains('first_light'));
    final r2 = await app.recordCampaignSolve(pier, 0, solvedBoard(pier, 0));
    expect(r2.unlockedAchievements.map((a) => a.id), isNot(contains('first_light')));
  });

  test('night watch best and rewards', () async {
    final app = await freshState();
    final s = await app.recordNightRun(6, parBoards: 2);
    expect(s.newBest, isTrue);
    expect(s.shells, 6 * 3 + 2 * 2 + 10);
    expect(app.nightBest, 6);
    final s2 = await app.recordNightRun(3, parBoards: 0);
    expect(s2.newBest, isFalse);
  });

  test('wipe clears progress but keeps settings', () async {
    final app = await freshState();
    await app.setSound(false);
    await app.recordCampaignSolve(kDistricts[0], 0, solvedBoard(kDistricts[0], 0));
    await app.wipe();
    expect(app.totalStars, 0);
    expect(app.shells, 0);
    expect(app.soundOn, isFalse);
  });
}
