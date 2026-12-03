import 'package:flutter/material.dart';

class PackEditorScreen extends StatefulWidget {
  const PackEditorScreen({super.key});

  static const routeName = '/pack-editor';

  @override
  State<PackEditorScreen> createState() => _PackEditorScreenState();
}

class _PackEditorScreenState extends State<PackEditorScreen> {
  int correctOption = 0;

  final questions = [
    'Who won the 2014 World Cup?',
    'How many players are on a football team?',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pack Editor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TextField(
            decoration: InputDecoration(
              labelText: 'Pack title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          const Text('New question'),
          const SizedBox(height: 12),
          const TextField(
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Question',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Option A',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Option B',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Option C',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Option D',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Correct answer'),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('A'),
                selected: correctOption == 0,
                onSelected: (value) {
                  setState(() {
                    correctOption = 0;
                  });
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('B'),
                selected: correctOption == 1,
                onSelected: (value) {
                  setState(() {
                    correctOption = 1;
                  });
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('C'),
                selected: correctOption == 2,
                onSelected: (value) {
                  setState(() {
                    correctOption = 2;
                  });
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('D'),
                selected: correctOption == 3,
                onSelected: (value) {
                  setState(() {
                    correctOption = 3;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Add question'),
          ),
          const SizedBox(height: 24),
          const Text('Questions in this pack'),
          const SizedBox(height: 8),
          for (final q in questions)
            Card(
              child: ListTile(
                title: Text(q),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(onPressed: () {}, child: const Text('Save pack')),
        ],
      ),
    );
  }
}
