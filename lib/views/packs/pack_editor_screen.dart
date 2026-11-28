import 'package:flutter/material.dart';

class PackEditorScreen extends StatefulWidget {
  const PackEditorScreen({super.key});

  static const routeName = '/pack-editor';

  @override
  State<PackEditorScreen> createState() => _PackEditorScreenState();
}

class _PackEditorScreenState extends State<PackEditorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pack Editor')),
      body: const Center(child: Text('Pack Editor')),
    );
  }
}
