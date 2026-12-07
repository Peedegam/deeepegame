import 'app_state.dart';

/// A local, offline achievement. [progress] reads the player's current value;
/// it unlocks when progress reaches [target].
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
  });

  final String id;
  final String title;
  final String description;
  final int target;
  final int Function(AppState app) progress;
}

/// Shells granted when any achievement unlocks.
const int kAchievementReward = 20;

int _districtDone(AppState a, String id) => a.isDistrictCompleteId(id) ? 1 : 0;

final List<Achievement> kAchievements = [
  Achievement(id: 'first_light', title: 'First Light', description: 'Solve your first board.', target: 1, progress: (a) => a.stat('solved')),
  Achievement(id: 'ten_boards', title: 'Night Shift', description: 'Solve 10 boards.', target: 10, progress: (a) => a.stat('solved')),
  Achievement(id: 'fifty_boards', title: 'Old Hand', description: 'Solve 50 boards.', target: 50, progress: (a) => a.stat('solved')),
  Achievement(id: 'hundred_boards', title: 'Harbour Legend', description: 'Solve 100 boards.', target: 100, progress: (a) => a.stat('solved')),
  Achievement(id: 'par_10', title: 'Sharp Eye', description: 'Solve 10 boards at par.', target: 10, progress: (a) => a.stat('parSolves')),
  Achievement(id: 'par_50', title: 'Beacon Master', description: 'Solve 50 boards at par.', target: 50, progress: (a) => a.stat('parSolves')),
  Achievement(id: 'steady_hand', title: 'Steady Hand', description: 'Solve 10 boards without using Undo.', target: 10, progress: (a) => a.stat('noUndoSolves')),
  Achievement(id: 'self_reliant', title: 'Self-Reliant', description: 'Clear a Keeper’s Challenge without a hint.', target: 1, progress: (a) => a.stat('finaleNoHint')),
  Achievement(id: 'pier_lit', title: 'The Pier Glows', description: 'Complete The Pier.', target: 1, progress: (a) => _districtDone(a, 'pier')),
  Achievement(id: 'market_lit', title: 'Market Day', description: 'Complete the Fish Market.', target: 1, progress: (a) => _districtDone(a, 'market')),
  Achievement(id: 'oldtown_lit', title: 'Through the Glass', description: 'Complete Old Town.', target: 1, progress: (a) => _districtDone(a, 'oldtown')),
  Achievement(id: 'shipyard_lit', title: 'Knots and Ropes', description: 'Complete the Shipyard.', target: 1, progress: (a) => _districtDone(a, 'shipyard')),
  Achievement(id: 'lighthouse_lit', title: 'Keeper of the Light', description: 'Complete the Lighthouse.', target: 1, progress: (a) => _districtDone(a, 'lighthouse')),
  Achievement(id: 'full_district', title: 'Every Star', description: 'Earn all 45 stars in one district.', target: 45, progress: (a) => a.bestDistrictStars),
  Achievement(id: 'star_100', title: 'Constellation', description: 'Collect 100 stars.', target: 100, progress: (a) => a.totalStars),
  Achievement(id: 'daily_1', title: 'Morning Round', description: 'Solve a Daily Lamp.', target: 1, progress: (a) => a.dailyCount),
  Achievement(id: 'daily_streak_7', title: 'Faithful Keeper', description: 'Reach a 7-day Daily Lamp streak.', target: 7, progress: (a) => a.stat('bestDailyStreak')),
  Achievement(id: 'daily_30', title: 'A Month of Mornings', description: 'Solve 30 Daily Lamps.', target: 30, progress: (a) => a.dailyCount),
  Achievement(id: 'night_10', title: 'Long Watch', description: 'Clear 10 boards in one Night Watch.', target: 10, progress: (a) => a.nightBest),
  Achievement(id: 'night_25', title: 'Until Dawn', description: 'Clear 25 boards in one Night Watch.', target: 25, progress: (a) => a.nightBest),
  Achievement(id: 'collector', title: 'Collector', description: 'Own 8 items from the Lamp Shop.', target: 8, progress: (a) => a.purchasedCount),
];
