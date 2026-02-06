import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'buyer_edit_profile_screen.dart';
import 'buyer_manage_address_screen.dart';
import '../research/buyer_research_screen.dart';
import 'buyer_user_information_screen.dart';
import 'buyer_help_screen.dart';
import '../orders/orders_screen.dart';


class BuyerProfileScreen extends StatefulWidget {
  const BuyerProfileScreen({super.key});

  @override
  State<BuyerProfileScreen> createState() => _BuyerProfileScreenState();
}

class _BuyerProfileScreenState extends State<BuyerProfileScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  Map<String, dynamic>? buyer;

  @override
  void initState() {
    super.initState();
    _loadBuyer();
  }

  Future<void> _loadBuyer() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      buyer = await supabase
          .from('buyers')
          .select()
          .eq('firebase_uid', uid)
          .single();
    } catch (_) {
      buyer = null;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FFF8),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : buyer == null
              ? const Center(child: Text("Failed to load profile"))
              : SafeArea(
                  child: Column(
                    children: [
                      /// 🔝 PROFILE HEADER
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                const CircleAvatar(
                                  radius: 42,
                                  backgroundColor: Color(0xFFE0F2E9),
                                  child: Icon(
                                    Icons.person,
                                    size: 42,
                                    color: Colors.green,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Colors.green,
                                    child: const Icon(
                                      Icons.camera_alt,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${buyer!['first_name']} ${buyer!['last_name']}",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () async {
                                    final updated =
                                        await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            BuyerEditProfileScreen(
                                          profile: buyer!,
                                        ),
                                      ),
                                    );
                                    if (updated == true) {
                                      setState(() => loading = true);
                                      _loadBuyer();
                                    }
                                  },
                                  child:
                                      const Icon(Icons.edit, size: 18),
                                )
                              ],
                            ),
                            if (user?.email != null)
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 4),
                                child: Text(
                                  user!.email!,
                                  style: const TextStyle(
                                      color: Colors.grey),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const Divider(height: 1),

                      /// ⚙️ SETTINGS
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16),
                          children: [
                            const SizedBox(height: 12),
                            const Text(
                              "Settings",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),

                            _tile(
                              Icons.person_outline,
                              "User Information",
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BuyerUserInformationScreen(), // ✅ FIXED
                                  ),
                                );
                              },
                            ),

                            _tile(
                              Icons.location_on_outlined,
                              "Manage Address",
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const BuyerManageAddressScreen(),
                                  ),
                                );
                              },
                            ),

                            _tile(
                              Icons.analytics_outlined,
                              "Research",
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const BuyerResearchScreen(),
                                  ),
                                );
                              },
                            ),

                            _tile(
  Icons.shopping_cart_outlined,
  "My Orders",
  () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OrdersScreen(),
      ),
    );
  },
),


                            _tile(
                              Icons.notifications_none,
                              "Notification",
                              () => _blank(context),
                            ),

                            _tile(
  Icons.help_outline,
  "Help",
  () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BuyerHelpScreen(),
      ),
    );
  },
),


                            _tile(
                              Icons.logout,
                              "Logout",
                              () async {
                                await FirebaseAuth.instance.signOut();
                                if (!mounted) return;
                                Navigator.of(context)
                                    .pushNamedAndRemoveUntil(
                                        '/', (_) => false);
                              },
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
    );
  }

  Widget _tile(
      IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap,
    );
  }

  void _blank(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const _BlankScreen(),
      ),
    );
  }
}

/// 🚧 PLACEHOLDER SCREEN
class _BlankScreen extends StatelessWidget {
  const _BlankScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          "Coming Soon",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
