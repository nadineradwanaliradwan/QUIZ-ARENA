import 'package:flutter/material.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  static const routeName = '/challenges';
  static const received = [
    {'friend': 'Philo', 'board': '4 x 5', 'score': 1800, 'status': 'new'},
    {'friend': 'Mariam', 'board': '4 x 4', 'score': 1450, 'status': 'won'},
    {'friend': 'Yousif', 'board': '5 x 5', 'score': 2300, 'status': 'lost'},
  ];

  static const sent = [
    {'friend': 'Philo', 'board': '4 x 5', 'score': 1950, 'status': 'waiting'},
    {'friend': 'Mariam', 'board': '4 x 4', 'score': 1600, 'status': 'draw'},
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Challenges'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Received'),
              Tab(text: 'Sent'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: received.length,
              itemBuilder: (context, index) {
                final c = received[index];
                return Card(
                  child: ListTile(
                    title: Text(c['friend'] as String),
                    subtitle: Text(
                      'Board ${c['board']} - their score ${c['score']}',
                    ),
                    trailing: c['status'] == 'new'
                        ? FilledButton(
                            onPressed: () {},
                            child: const Text('Play to beat'),
                          )
                        : Chip(label: Text(c['status'] as String)),
                  ),
                );
              },
            ),
            ListView.builder(
              itemCount: sent.length,
              itemBuilder: (context, index) {
                final c = sent[index];
                return Card(
                  child: ListTile(
                    title: Text(c['friend'] as String),
                    subtitle: Text(
                      'Board ${c['board']} - your score ${c['score']}',
                    ),
                    trailing: Chip(label: Text(c['status'] as String)),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
