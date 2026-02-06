import 'package:flutter/material.dart';

import 'helper_home.dart';
import 'helper_account_screen.dart';

class HelperMainScreen extends StatefulWidget {
  const HelperMainScreen({super.key});

  @override
  State<HelperMainScreen> createState() => _HelperMainScreenState();
}

class _HelperMainScreenState extends State<HelperMainScreen> {
  int _currentIndex = 0;

  // ❌ DO NOT use const here
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HelperHomeScreen(),
      const HelperAccountScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
