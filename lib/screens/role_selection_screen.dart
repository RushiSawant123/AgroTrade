import 'package:flutter/material.dart';
import 'farmer/farmer_basic_details_screen.dart';
import 'auth/phone_otp_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _onRoleSelected(BuildContext context, String role) {
    if (role == "farmer") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const FarmerBasicDetailsScreen(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$role role coming soon")),
    );
  }

  void _onLoginTap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PhoneOtpScreen(
          farmerData: {},
          isLogin: true, // ✅ EXPLICIT LOGIN MODE
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Your Role"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text(
              "Who are you?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Choose the role that best describes you",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            RoleCard(
              icon: Icons.agriculture,
              title: "Farmer",
              subtitle: "Sell crops & agricultural waste",
              color: Colors.green,
              onTap: () => _onRoleSelected(context, "farmer"),
            ),

            RoleCard(
              icon: Icons.shopping_cart,
              title: "Buyer",
              subtitle: "Buy directly from farmers",
              color: Colors.blue,
              onTap: () => _onRoleSelected(context, "buyer"),
            ),

            RoleCard(
              icon: Icons.support_agent,
              title: "Helper",
              subtitle: "Assist farmers and buyers",
              color: Colors.orange,
              onTap: () => _onRoleSelected(context, "helper"),
            ),

            const Spacer(),

            TextButton(
              onPressed: () => _onLoginTap(context),
              child: const Text("Already a user? Login"),
            ),
          ],
        ),
      ),
    );
  }
}

class RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
