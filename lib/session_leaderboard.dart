import 'package:leaderboard_repository/leaderboard_repository.dart';

/// Scores belong to this instance only. Refreshing the page clears the table.
class SessionLeaderboard implements LeaderboardRepository {
  final _scores = <LeaderboardEntryData>[];

  @override
  Future<List<LeaderboardEntryData>> fetchTop10Leaderboard() async =>
      List.unmodifiable(_scores);

  @override
  Future<void> addLeaderboardEntry(LeaderboardEntryData entry) async {
    // Earlier players keep their place on a tie, including at the cut.
    final index = _scores.indexWhere((other) => other.score < entry.score);
    if (index < 0) {
      if (_scores.length < 10) _scores.add(entry);
      return;
    }
    _scores.insert(index, entry);
    if (_scores.length > 10) _scores.removeLast();
  }
}
