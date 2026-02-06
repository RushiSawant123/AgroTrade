import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'buyer_edit_profile_screen.dart';

class BuyerUserInformationScreen extends StatefulWidget {
  const BuyerUserInformationScreen({super.key});

  @override
  State<BuyerUserInformationScreen> createState() =>
      _BuyerUserInformationScreenState();
}

class _BuyerUserInformationScreenState
    extends State<BuyerUserInformationScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;
  Map<String, dynamic>? buyer;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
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
      appBar: AppBar(
        title: const Text("User Information"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: buyer == null
                ? null
                : () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            BuyerEditProfileScreen(profile: buyer!),
                      ),
                    );

                    if (updated == true) {
                      setState(() => loading = true);
                      _loadProfile();
                    }
                  },
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : buyer == null
              ? const Center(child: Text("Failed to load user info"))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _infoCard(
                        icon: Icons.person,
                        label: "Full Name",
                        value:
                            "${buyer!['first_name']} ${buyer!['last_name']}",
                      ),
                      _infoCard(
                        icon: Icons.email,
                        label: "Email",
                        value: user?.email ?? "—",
                      ),
                      _infoCard(
                        icon: Icons.phone,
                        label: "Phone",
                        value: buyer!['phone'] ?? "—",
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.withOpacity(0.15),
            child: Icon(icon, color: Colors.green),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
