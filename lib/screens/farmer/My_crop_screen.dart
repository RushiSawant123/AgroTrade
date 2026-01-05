import 'package:flutter/material.dart';

class MyCropScreen extends StatelessWidget {
  const MyCropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Crop"),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          "Add Crop Form Coming Soon 🌾",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
