import 'package:flutter/foundation.dart';

import '../game/board.dart';
import '../game/levels.dart';
import 'achievements.dart';
import 'cosmetics.dart';
import 'save_store.dart';

/// Stars for a solved board: 3 at/under par, 2 within par + 2, else 1.
int starsFor(int moves, int par) {
  if (moves <= par) return 3;
  if (moves <= par + 2) return 2;
  return 1;
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// What happened when a board was solved — drives the result screen.
class SolveResult {
  SolveResult({
    required this.stars,
    required this.previousStars,
    required this.shells,
    required this.oil,
    required this.moves,
    required this.par,
    this.districtCompleted,
    this.unlockedAchievements = const [],
  });

  final int stars;
  final int previousStars;
  final int shells;
  final int oil;
  final int moves;
  final int par;

  /// Set when this solve completed a district for the first time.
  final District? districtCompleted;
  final List<Achievement> unlockedAchievements;

  bool get firstClear => previousStars == 0;
}

/// Central, persistent game state. Single source of truth, backed by SaveStore.
class AppState extends ChangeNotifier {
  AppState(this._store, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final SaveStore _store;
  final DateTime Function() _clock;

  static const int maxOil = 10;

  DateTime get now => _clock();
  String get todayKey => dayKey(now);

  // ---------------------------------------------------------------- basics
  int get shells => _store.shells;
  int get oil => _store.oil;
  bool get soundOn => _store.soundOn;
  bool get hapticsOn => _store.hapticsOn;
  int get nightBest => _store.nightBest;
  int stat(String key) => _store.stats[key] ?? 0;
  Map<String, int> get stats => _store.stats;

  Future<void> _bumpStats(Map<String, int> deltas) async {
    final s = Map<String, int>.from(_store.stats);
    deltas.forEach((k, v) => s[k] = (s[k] ?? 0) + v);
    await _store.setStats(s);
  }

  Future<void> _maxStat(String key, int value) async {
    final s = Map<String, int>.from(_store.stats);
    if ((s[key] ?? 0) < value) {
      s[key] = value;
      await _store.setStats(s);
    }
  }

  Future<void> _addShells(int n) async {
    if (n <= 0) return;
    await _store.setShells(shells + n);
    await _bumpStats({'shellsEarned': n});
  }

  Future<int> _addOil(int n) async {
    final before = oil;
    final after = (before + n).clamp(0, maxOil);
    await _store.setOil(after);
    return after - before;
  }

  /// Spend one lantern oil for a hint. False if none left.
  Future<bool> spendOil() async {
    if (oil <= 0) return false;
    await _store.setOil(oil - 1);
    await _bumpStats({'hintsUsed': 1});
    notifyListeners();
    return true;
  }

  // ---------------------------------------------------------------- campaign
  int starsForLevel(String levelId) => _store.stars[levelId] ?? 0;

  int get totalStars => _store.stars.values.fold(0, (a, b) => a + b);

  int districtStars(District d) {
    final s = _store.stars;
    var total = 0;
    for (var i = 0; i < d.levels.length; i++) {
      total += s[d.levelId(i)] ?? 0;
    }
    return total;
  }

  int districtSolvedCount(District d) {
    final s = _store.stars;
    var n = 0;
    for (var i = 0; i < d.levels.length; i++) {
      if ((s[d.levelId(i)] ?? 0) > 0) n++;
    }
    return n;
  }

  int get bestDistrictStars =>
      kDistricts.map(districtStars).fold(0, (a, b) => a > b ? a : b);

  bool isDistrictComplete(District d) =>
      starsForLevel(d.levelId(d.levels.length - 1)) > 0;

  bool isDistrictCompleteId(String id) =>
      kDistricts.any((d) => d.id == id && isDistrictComplete(d));

  /// Why a district is locked, or null when it is open.
  String? districtLockReason(District d) {
    final i = d.index;
    if (i <= 0) return null;
    final prev = kDistricts[i - 1];
    if (!isDistrictComplete(prev)) return 'Finish ${prev.name} first';
    if (totalStars < d.starsToUnlock) {
      return 'Needs ${d.starsToUnlock} ★ (you have $totalStars)';
    }
    return null;
  }

  bool isDistrictUnlocked(District d) => districtLockReason(d) == null;

  bool isLevelUnlocked(District d, int i) =>
      isDistrictUnlocked(d) && (i == 0 || starsForLevel(d.levelId(i - 1)) > 0);

  /// The next unsolved, unlocked campaign level (for "Continue").
  ({District district, int level})? get nextLevel {
    for (final d in kDistricts) {
      if (!isDistrictUnlocked(d)) return null;
      for (var i = 0; i < d.levels.length; i++) {
        if (starsForLevel(d.levelId(i)) == 0) return (district: d, level: i);
      }
    }
    return null;
  }

  bool hasSeenIntro(String districtId) => _store.seenIntro.contains(districtId);
  Future<void> markIntroSeen(String districtId) async {
    if (hasSeenIntro(districtId)) return;
    await _store.setSeenIntro([..._store.seenIntro, districtId]);
  }

  Future<void> _recordSolveStats(Board b, {required bool usedHint}) async {
    await _bumpStats({
      'solved': 1,
      'taps': b.moves,
      if (b.moves <= b.par) 'parSolves': 1,
      if (!b.usedUndo) 'noUndoSolves': 1,
      if (!usedHint) 'noHintSolves': 1,
    });
  }

  Future<SolveResult> recordCampaignSolve(
    District d,
    int levelIndex,
    Board board, {
    bool usedHint = false,
  }) async {
    final id = d.levelId(levelIndex);
    final prev = starsForLevel(id);
    final stars = starsFor(board.moves, board.par);
    final wasComplete = isDistrictComplete(d);

    var shells = 0;
    var oilGain = 0;
    if (prev == 0) {
      shells = 10 + 5 * stars + 2 * d.index;
    } else if (stars > prev) {
      shells = 5 * (stars - prev);
    } else {
      shells = 2;
    }
    if (stars > prev) {
      final s = Map<String, int>.from(_store.stars)..[id] = stars;
      await _store.setStars(s);
      if (stars == 3) oilGain = await _addOil(1);
    }
    await _addShells(shells);
    await _recordSolveStats(board, usedHint: usedHint);
    if (levelIndex == d.levels.length - 1 && !usedHint) {
      await _maxStat('finaleNoHint', 1);
    }
    final completed = !wasComplete && isDistrictComplete(d) ? d : null;
    final ach = await _checkAchievements();
    notifyListeners();
    return SolveResult(
      stars: stars,
      previousStars: prev,
      shells: shells,
      oil: oilGain,
      moves: board.moves,
      par: board.par,
      districtCompleted: completed,
      unlockedAchievements: ach,
    );
  }

  // ---------------------------------------------------------------- daily
  List<String> get dailySolved => _store.dailySolved;
  int get dailyCount => dailySolved.length;
  bool isDailySolved(String key) => dailySolved.contains(key);

  /// The Daily Lamp opens once the first three Pier boards are done.
  bool get dailyUnlocked =>
      starsForLevel(kDistricts.first.levelId(2)) > 0 || dailyCount > 0;

  /// Consecutive days solved, ending today (or yesterday if today isn't
  /// solved yet).
  int get dailyStreak {
    final set = dailySolved.toSet();
    var day = DateTime(now.year, now.month, now.day);
    if (!set.contains(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var n = 0;
    while (set.contains(dayKey(day))) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  Future<SolveResult> recordDailySolve(String key, Board board,
      {bool usedHint = false}) async {
    final first = !isDailySolved(key);
    final stars = starsFor(board.moves, board.par);
    var shells = 3;
    var oilGain = 0;
    if (first) {
      await _store.setDailySolved([...dailySolved, key]);
      shells = 25 + 5 * stars;
      oilGain = await _addOil(1);
      await _maxStat('bestDailyStreak', dailyStreak);
    }
    await _addShells(shells);
    await _recordSolveStats(board, usedHint: usedHint);
    final ach = await _checkAchievements();
    notifyListeners();
    return SolveResult(
      stars: stars,
      previousStars: first ? 0 : stars,
      shells: shells,
      oil: oilGain,
      moves: board.moves,
      par: board.par,
      unlockedAchievements: ach,
    );
  }

  // ---------------------------------------------------------------- night
  /// Night Watch opens after the Fish Market is complete.
  bool get nightWatchUnlocked => isDistrictCompleteId('market');

  Future<({int shells, bool newBest, List<Achievement> achievements})>
      recordNightRun(int boards, {required int parBoards}) async {
    final newBest = boards > nightBest;
    if (newBest) await _store.setNightBest(boards);
    final shells = boards * 3 + parBoards * 2 + (newBest && boards > 0 ? 10 : 0);
    await _addShells(shells);
    await _bumpStats({'nightRuns': 1, 'solved': boards, 'parSolves': parBoards});
    final ach = await _checkAchievements();
    notifyListeners();
    return (shells: shells, newBest: newBest, achievements: ach);
  }

  // ---------------------------------------------------------------- shop
  bool owns(String id) => cosmeticById(id).isFree || _store.owned.contains(id);
  int get purchasedCount => _store.owned.length;

  String equippedId(CosmeticSlot slot) =>
      _store.equipped[slot.name] ?? kDefaultEquipped[slot] ?? '';

  Cosmetic equipped(CosmeticSlot slot) => cosmeticById(equippedId(slot));

  List<Cosmetic> get ownedDecorations => cosmeticsIn(CosmeticSlot.decoration)
      .where((c) => owns(c.id))
      .toList(growable: false);

  /// Buy a cosmetic with shells. Returns false if not enough shells.
  Future<bool> buy(Cosmetic c) async {
    if (owns(c.id)) return true;
    if (shells < c.price) return false;
    await _store.setShells(shells - c.price);
    await _store.setOwned([..._store.owned, c.id]);
    if (c.slot != CosmeticSlot.decoration) await equip(c);
    await _checkAchievements();
    notifyListeners();
    return true;
  }

  Future<void> equip(Cosmetic c) async {
    if (!owns(c.id) || c.slot == CosmeticSlot.decoration) return;
    final e = Map<String, String>.from(_store.equipped)..[c.slot.name] = c.id;
    await _store.setEquipped(e);
    notifyListeners();
  }

  // ---------------------------------------------------------------- achievements
  bool hasAchievement(String id) => _store.achievements.contains(id);

  Future<List<Achievement>> _checkAchievements() async {
    final got = _store.achievements.toSet();
    final fresh = <Achievement>[];
    for (final a in kAchievements) {
      if (!got.contains(a.id) && a.progress(this) >= a.target) fresh.add(a);
    }
    if (fresh.isNotEmpty) {
      await _store.setAchievements([...got, ...fresh.map((a) => a.id)]);
      await _store.setShells(shells + kAchievementReward * fresh.length);
    }
    return fresh;
  }

  // ---------------------------------------------------------------- settings
  Future<void> setSound(bool v) async {
    await _store.setSoundOn(v);
    notifyListeners();
  }

  Future<void> setHaptics(bool v) async {
    await _store.setHapticsOn(v);
    notifyListeners();
  }

  Future<void> wipe() async {
    await _store.wipe();
    notifyListeners();
  }
}
