import 'package:flutter/material.dart';
import 'package:agrotrade_new/screens/helper/register/Helper_Home/helper_main_screen.dart';

import '../farmer/farmer_dashboard.dart';
import 'buyer_home.dart';

class MainDashboard extends StatelessWidget {
  final String role;
  final String name;

  const MainDashboard({
    super.key,
    required this.role,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    switch (role) {
      case "farmer":
        return FarmerDashboard(name: name);

      case "buyer":
        return BuyerHome(name: name);

      case "helper":
        // ✅ Helper must land on Main screen with bottom nav
        return const HelperMainScreen();

      default:
        return const Scaffold(
          body: Center(
            child: Text(
              "Invalid user role",
              style: TextStyle(fontSize: 18),
            ),
          ),
        );
    }
  }
}
