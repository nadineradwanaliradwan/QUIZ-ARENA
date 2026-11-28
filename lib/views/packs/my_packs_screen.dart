import 'package:flutter/material.dart';

class MyPacksScreen extends StatelessWidget {
  const MyPacksScreen({super.key});

  static const routeName = '/packs';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Packs')),
      body: const Center(child: Text('My Packs Screen')),
    );
  }
}
