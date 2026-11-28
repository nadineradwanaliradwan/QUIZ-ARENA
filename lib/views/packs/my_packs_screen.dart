import 'package:flutter/material.dart';

class MyPacksScreen extends StatelessWidget {
  const MyPacksScreen({super.key});

  static const routeName = '/packs';

  static const packs = [
    {
      'title': 'Football Legends',
      'category': 'Sports',
      'questions': 10,
      'creator': 'Nadine',
    },
    {
      'title': 'Disney Movies',
      'category': 'Film',
      'questions': 8,
      'creator': 'Mariam',
    },
    {
      'title': 'Egyptian History',
      'category': 'History',
      'questions': 12,
      'creator': 'Yousif',
    },
    {
      'title': 'Flutter Basics',
      'category': 'Tech',
      'questions': 6,
      'creator': 'Philo',
    },
    {
      'title': 'Space and Planets',
      'category': 'Science',
      'questions': 15,
      'creator': 'Nadine',
    },
    {
      'title': 'Haikyuu',
      'category': 'Series',
      'questions': 9,
      'creator': 'Mariam',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Packs')),
      body: ListView.builder(
        itemCount: packs.length,
        itemBuilder: (context, index) {
          final pack = packs[index];
          return Card(
            child: ListTile(
              title: Text(pack['title'] as String),
              subtitle: Text(
                ' ${pack['category']} - ${pack['questions']}  questions - by ${pack['creator']} ',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: Icon(Icons.play_arrow), onPressed: () {}),
                  IconButton(icon: Icon(Icons.edit), onPressed: () {}),
                  IconButton(icon: Icon(Icons.delete), onPressed: () {}),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
