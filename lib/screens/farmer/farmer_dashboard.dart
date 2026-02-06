import 'package:flutter/material.dart';

import 'buyer list/farmer_buyer_list_screen.dart';
import 'farmer_home.dart';
import 'crop/MyCropListingsScreen.dart';

import 'farmer profile tab/farmer_profile.dart';

class FarmerDashboard extends StatefulWidget {
  final String name;

  const FarmerDashboard({super.key, required this.name});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    _screens = [
      FarmerHome(name: widget.name),      // 0️⃣ Home
      const MyCropListingsScreen(),        // 1️⃣ Add Crop
      const FarmerBuyerListScreen(),       // 2️⃣ Buyer  ✅ NEW
      const FarmerProfileScreen(),         // 3️⃣ Profile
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
          setState(() => _currentIndex = index);
        },
        selectedItemColor: Colors.green,
        type: BottomNavigationBarType.fixed, // ✅ IMPORTANT (4 tabs)

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: "Add Crop",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline), // 👥 Buyer
            label: "Demands",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
