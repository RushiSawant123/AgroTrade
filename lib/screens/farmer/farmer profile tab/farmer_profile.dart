import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:agrotrade_new/l10n/app_localizations.dart';
import '../../../localization/app_language.dart';

import 'my_farm_tab/my_farms_screen.dart';
import '/auth/auth_wrapper.dart';
import '../farmer_info/farmer_information_screen.dart';
import '../bank/bank_account_screen.dart';
import '../orders/farmer_orders_screen.dart';

class FarmerProfileScreen extends StatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

  String fullName = '';
  String? profileImageUrl;
  bool loading = true;
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ---------------- LOAD PROFILE ----------------
  Future<void> _loadProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final farmer = await supabase
          .from('farmers')
          .select('first_name, last_name, profile_image')
          .eq('firebase_uid', user.uid)
          .single();

      setState(() {
        fullName =
            '${farmer['first_name'] ?? ''} ${farmer['last_name'] ?? ''}'.trim();
        profileImageUrl = farmer['profile_image'];
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ Load profile error: $e');
      setState(() => loading = false);
    }
  }

  // ---------------- IMAGE PICK + UPLOAD ----------------
  Future<void> _pickAndUploadImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => uploading = true);

    try {
      final File file = File(picked.path);
      final String path = 'farmers/${user.uid}/profile.jpg';

      // 🔼 Upload
      await supabase.storage.from('farmer-profile-images').upload(
            path,
            file,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      // 🌐 Get public URL
      final String publicUrl = supabase.storage
          .from('farmer-profile-images')
          .getPublicUrl(path);

      // 🗄 Save URL in DB
      await supabase
          .from('farmers')
          .update({'profile_image': publicUrl})
          .eq('firebase_uid', user.uid);

      setState(() {
        profileImageUrl =
            '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
      });
    } catch (e) {
      debugPrint('❌ Image upload failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image upload failed')),
        );
      }
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  // ---------------- LOGOUT ----------------
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
      (_) => false,
    );
  }

  // ---------------- HELP ----------------
  Future<void> _launchCall() async {
    await launchUrl(Uri.parse('tel:+919819142253'));
  }

  Future<void> _launchEmail() async {
    await launchUrl(Uri.parse('mailto:agrowaste1@gmail.com'));
  }

  void _showHelpSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Help & Support',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Email'),
              subtitle: const Text('agrowaste1@gmail.com'),
              onTap: _launchEmail,
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Call'),
              subtitle: const Text('+91 9819142253'),
              onTap: _launchCall,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- LANGUAGE ----------------
  void _showLanguageBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('English'),
            onTap: () {
              AppLanguage.localeNotifier.value = const Locale('en');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('मराठी'),
            onTap: () {
              AppLanguage.localeNotifier.value = const Locale('mr');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: profileImageUrl != null
                      ? NetworkImage(profileImageUrl!)
                      : null,
                  child: profileImageUrl == null
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                if (uploading)
                  const Positioned.fill(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: _pickAndUploadImage,
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.green,
                      child: Icon(Icons.camera_alt,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              fullName.isEmpty ? 'Farmer' : fullName,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 32),
          _tile(Icons.language, t.changeLanguage, _showLanguageBottomSheet),
          _tile(Icons.person, t.editProfile, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FarmerInformationScreen(),
              ),
            );
          }),
          _tile(Icons.account_balance, t.bankDetails, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BankAccountScreen(),
              ),
            );
          }),
          _tile(Icons.location_on_outlined, t.orders, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FarmerOrdersScreen(),
              ),
            );
          }),
          _tile(Icons.agriculture, t.myFarms, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyFarmsScreen()),
            );
          }),
          _tile(Icons.help_outline, 'Help', _showHelpSheet),
          const SizedBox(height: 24),
          _tile(Icons.logout, t.logout, _logout, color: Colors.red),
        ],
      ),
    );
  }
}
