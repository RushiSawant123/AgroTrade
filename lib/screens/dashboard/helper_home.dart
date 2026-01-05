import 'package:flutter/material.dart';

class HelperHome extends StatelessWidget {
  final String name;

  const HelperHome({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Helper Dashboard")),
      body: Center(child: Text("Welcome Helper $name")),
    );
  }
}
