import 'package:flutter/material.dart';

import '../farmer/farmer_dashboard.dart';
import 'buyer_home.dart';
import 'helper_home.dart';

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
        // ✅ Farmer uses bottom navigation dashboard
        return FarmerDashboard(name: name);

      case "buyer":
        return BuyerHome(name: name);

      case "helper":
        return HelperHome(name: name);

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
