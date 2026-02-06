import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:agrotrade_new/auth/auth_wrapper.dart';
import 'package:agrotrade_new/screens/helper/change_number/change_helper_number_screen.dart';
import 'package:agrotrade_new/screens/helper/profile/helper_user_info_screen.dart';
import 'package:agrotrade_new/services/profile_image_service.dart';

import '../../../../localization/app_language.dart';

class HelperAccountScreen extends StatefulWidget {
  const HelperAccountScreen({super.key});

  @override
  State<HelperAccountScreen> createState() => _HelperAccountScreenState();
}

class _HelperAccountScreenState extends State<HelperAccountScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  String helperName = '';
  String phoneNumber = '';
  String? profileImageUrl;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHelperProfile();
  }

  // ---------------- LOAD PROFILE ----------------
  Future<void> _loadHelperProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('helpers')
          .select('first_name, last_name, phone, profile_image')
          .eq('firebase_uid', user.uid)
          .single();

      if (!mounted) return;

      final first = data['first_name'] ?? '';
      final last = data['last_name'] ?? '';

      setState(() {
        helperName =
            ('$first $last').trim().isEmpty ? 'Helper' : ('$first $last').trim();
        phoneNumber = data['phone'] ?? '';
        profileImageUrl = data['profile_image'];
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Profile load error: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ---------------- HELP ----------------
  Future<void> _launchPhone() async {
    final uri = Uri.parse('tel:+919819142253');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail() async {
    final uri = Uri.parse('mailto:agrowaste1@gmail.com');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showHelpDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
            const SizedBox(height: 16),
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
              onTap: _launchPhone,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- LANGUAGE (NON-FUNCTIONAL) ----------------
  void _showLanguageSheet() {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select Language',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          _languageOption(
            title: 'English',
            locale: const Locale('en'),
          ),

          _languageOption(
            title: 'मराठी',
            locale: const Locale('mr'),
          ),
        ],
      ),
    ),
  );
}


  Widget _languageOption({
  required String title,
  required Locale locale,
}) {
  final isSelected = AppLanguage.localeNotifier.value.languageCode ==
      locale.languageCode;

  return ListTile(
    leading: const Icon(Icons.language),
    title: Text(title),
    trailing: isSelected
        ? const Icon(Icons.check_circle, color: Colors.green)
        : null,
    onTap: () {
      AppLanguage.localeNotifier.value = locale;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Language changed to $title'),
        ),
      );
    },
  );
}


  // ---------------- LOGOUT ----------------
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
      (route) => false,
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Account'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // ---------------- PROFILE ----------------
              Stack(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.blue,
                    backgroundImage: profileImageUrl != null
                        ? NetworkImage(profileImageUrl!)
                        : null,
                    child: profileImageUrl == null
                        ? const Icon(Icons.person,
                            size: 50, color: Colors.white)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () async {
                        final url = await ProfileImageService
                            .pickCropAndUploadHelperImage();

                        if (url != null && mounted) {
                          setState(() {
                            profileImageUrl =
                                '$url?t=${DateTime.now().millisecondsSinceEpoch}';
                          });
                        }
                      },
                      child: const CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.green,
                        child: Icon(Icons.camera_alt,
                            size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Text(
                helperName,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                phoneNumber,
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 30),

              // ---------------- SETTINGS ----------------
              _tile(Icons.person_outline, 'User Information', () {
                Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HelperUserInfoScreen(),
                  ),
                ).then((changed) {
                  if (changed == true) _loadHelperProfile();
                });
              }),

              _tile(Icons.phone_android, 'Change Number', () {
                Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChangeHelperNumberScreen(),
                  ),
                ).then((changed) {
                  if (changed == true) _loadHelperProfile();
                });
              }),

              _tile(Icons.language, 'Language', _showLanguageSheet),

              _tile(Icons.notifications_outlined, 'Notifications', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notifications coming soon')),
                );
              }),

              _tile(Icons.help_outline, 'Help', _showHelpDialog),

              _tile(Icons.logout, 'Logout', _logout, isLogout: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isLogout = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.red : Colors.black),
      title: Text(
        title,
        style: TextStyle(color: isLogout ? Colors.red : Colors.black),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
