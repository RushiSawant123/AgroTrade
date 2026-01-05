import 'package:flutter/material.dart';

class BuyerHome extends StatelessWidget {
  final String name;

  const BuyerHome({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buyer Dashboard")),
      body: Center(child: Text("Welcome Buyer $name")),
    );
  }
}
