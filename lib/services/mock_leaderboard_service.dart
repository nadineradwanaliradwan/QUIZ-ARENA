
import '../models/leaderboard_user.dart';

class MockLeaderboardService {
  Future<List<LeaderboardUser>> fetchUsers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final users = List.generate(10, (i) => LeaderboardUser(name: 'Player ${i + 1}', score: 1000 - i * 75));
    users.sort((a, b) => b.score.compareTo(a.score));
    return users;
  }
}