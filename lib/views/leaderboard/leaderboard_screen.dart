import 'package:flutter/material.dart';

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
                Center(child: Text('Global list here')),
                Center(child: Text('Weekly list here')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}