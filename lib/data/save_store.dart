import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Device-local persistence. Offline only — nothing leaves the device.
/// See docs/COMPLIANCE.md.
class SaveStore {
  SaveStore._(this._prefs);

  final SharedPreferences _prefs;

  static const _kShells = 'shells';
  static const _kOil = 'oil';
  static const _kStars = 'stars_v2';
  static const _kDaily = 'dailySolved';
  static const _kNightBest = 'nightBest';
  static const _kStats = 'stats';
  static const _kAchievements = 'achievements';
  static const _kOwned = 'owned';
  static const _kEquipped = 'equipped';
  static const _kSeenIntro = 'seenIntro';
  static const _kSoundOn = 'soundOn';
  static const _kHapticsOn = 'hapticsOn';

  /// Keys from the first prototype, cleared on wipe.
  static const _legacy = [
    'unlockedColors',
    'activeColor',
    'currentTide',
    'unlockedTools',
    'equippedTool',
    'curioShelf',
  ];

  static Future<SaveStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return SaveStore._(prefs);
  }

  Map<String, dynamic> _map(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {
      return {};
    }
  }

  Future<void> _setMap(String key, Map<String, dynamic> v) =>
      _prefs.setString(key, jsonEncode(v));

  int get shells => _prefs.getInt(_kShells) ?? 0;
  Future<void> setShells(int v) => _prefs.setInt(_kShells, v);

  int get oil => _prefs.getInt(_kOil) ?? 5;
  Future<void> setOil(int v) => _prefs.setInt(_kOil, v);

  /// Best stars per campaign level id.
  Map<String, int> get stars =>
      _map(_kStars).map((k, v) => MapEntry(k, (v as num).toInt()));
  Future<void> setStars(Map<String, int> v) => _setMap(_kStars, v);

  /// Day keys (yyyy-mm-dd) on which the Daily Lamp was solved.
  List<String> get dailySolved => _prefs.getStringList(_kDaily) ?? <String>[];
  Future<void> setDailySolved(List<String> v) => _prefs.setStringList(_kDaily, v);

  int get nightBest => _prefs.getInt(_kNightBest) ?? 0;
  Future<void> setNightBest(int v) => _prefs.setInt(_kNightBest, v);

  Map<String, int> get stats =>
      _map(_kStats).map((k, v) => MapEntry(k, (v as num).toInt()));
  Future<void> setStats(Map<String, int> v) => _setMap(_kStats, v);

  List<String> get achievements =>
      _prefs.getStringList(_kAchievements) ?? <String>[];
  Future<void> setAchievements(List<String> v) =>
      _prefs.setStringList(_kAchievements, v);

  /// Owned cosmetic ids. Free defaults are always owned (see cosmetics.dart).
  List<String> get owned => _prefs.getStringList(_kOwned) ?? <String>[];
  Future<void> setOwned(List<String> v) => _prefs.setStringList(_kOwned, v);

  /// Equipped cosmetic id per slot (color / style / theme).
  Map<String, String> get equipped =>
      _map(_kEquipped).map((k, v) => MapEntry(k, v as String));
  Future<void> setEquipped(Map<String, String> v) => _setMap(_kEquipped, v);

  List<String> get seenIntro => _prefs.getStringList(_kSeenIntro) ?? <String>[];
  Future<void> setSeenIntro(List<String> v) =>
      _prefs.setStringList(_kSeenIntro, v);

  bool get soundOn => _prefs.getBool(_kSoundOn) ?? true;
  Future<void> setSoundOn(bool v) => _prefs.setBool(_kSoundOn, v);

  bool get hapticsOn => _prefs.getBool(_kHapticsOn) ?? true;
  Future<void> setHapticsOn(bool v) => _prefs.setBool(_kHapticsOn, v);

  /// Reset all progress. Sound/haptic preferences are kept.
  Future<void> wipe() async {
    for (final k in [
      _kShells,
      _kOil,
      _kStars,
      _kDaily,
      _kNightBest,
      _kStats,
      _kAchievements,
      _kOwned,
      _kEquipped,
      _kSeenIntro,
      ..._legacy,
    ]) {
      await _prefs.remove(k);
    }
  }
}
