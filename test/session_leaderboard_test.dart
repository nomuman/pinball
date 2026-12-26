import 'package:flutter_test/flutter_test.dart';
import 'package:leaderboard_repository/leaderboard_repository.dart';
import 'package:pinball/session_leaderboard.dart';

void main() {
  LeaderboardEntryData entry(int score, [String initials = 'AAA']) =>
      LeaderboardEntryData(
        playerInitials: initials,
        score: score,
        character: CharacterType.dash,
      );

  test('keeps the first tied score and isolates sessions', () async {
    final board = SessionLeaderboard();
    for (var score = 10; score > 0; score--) {
      await board.addLeaderboardEntry(entry(score));
    }
    await board.addLeaderboardEntry(entry(1, 'BBB'));
    final before = await board.fetchTop10Leaderboard();
    expect(before, hasLength(10));
    expect(before.last, entry(1));
    await board.addLeaderboardEntry(entry(10, 'CCC'));
    final after = await board.fetchTop10Leaderboard();
    expect(after, hasLength(10));
    expect(after.first, entry(10));
    expect(after[1], entry(10, 'CCC'));
    expect(after.last, entry(2));
    expect(before.last, entry(1));
    expect(await SessionLeaderboard().fetchTop10Leaderboard(), isEmpty);
  });
}
