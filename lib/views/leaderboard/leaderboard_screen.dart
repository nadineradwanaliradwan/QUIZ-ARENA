import 'package:flutter/material.dart';
import 'package:quiz_arena/models/leaderboard_user.dart';
import '../../services/mock_leaderboard_service.dart';

class LeaderboardsScreen extends StatelessWidget {
  const LeaderboardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController( // keeps track of which tab is selected (length: 2 = two tabs).
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(icon: Icon(Icons.public), text: 'Global'),
              Tab(icon: Icon(Icons.calendar_today), text: 'Weekly'),
            ],
          ),
          Expanded(
            child: TabBarView( // one page per tab, and you can swipe between them.
              children: [
                LeaderboardList(),
                LeaderboardList(),
              ],
            ),
          ),
        ],
      ),
    );

  }

}

class LeaderboardList extends StatelessWidget {
  const LeaderboardList({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LeaderboardUser>>(
      future: MockLeaderboardService().fetchUsers(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final users = snap.data!;
        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (_, i) => Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(users[i].name),
              trailing: Text('${users[i].score} pts'),
            ),
          ),
        );
      },
    );
  }
}