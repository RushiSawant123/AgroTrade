import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'my_farm_tab/my_farms_screen.dart';
import '/auth/auth_wrapper.dart';

class FarmerProfileScreen extends StatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final supabase = Supabase.instance.client;

  String? farmerId;
  String fullName = "";
  String? profileImage;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final farmer = await supabase
        .from('farmers')
        .select()
        .eq('firebase_uid', uid)
        .single();

    setState(() {
      farmerId = farmer['id'];
      fullName = "${farmer['first_name']} ${farmer['last_name']}";
      profileImage = farmer['profile_image'];
      loading = false;
    });
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    final file = File(image.path);
    final path = "farmers/$farmerId/profile.jpg";

    await supabase.storage
        .from('profile-images')
        .upload(path, file, fileOptions: const FileOptions(upsert: true));

    await supabase
        .from('farmers')
        .update({'profile_image': path}).eq('id', farmerId!);

    setState(() => profileImage = path);
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final imageUrl = profileImage == null
        ? null
        : supabase.storage.from('profile-images').getPublicUrl(profileImage!);

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      imageUrl == null ? null : NetworkImage(imageUrl),
                  child: imageUrl == null
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: _pickAndUploadImage,
                    child: const CircleAvatar(
                      radius: 18,
                      child: Icon(Icons.camera_alt, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Center(
            child: Text(
              fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 32),

          _tile(Icons.agriculture, "My Farms / Manage Addresses", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyFarmsScreen()),
            );
          }),

          _tile(Icons.help_outline, "Help", () {}),
          _tile(Icons.notifications, "Notifications", () {}),

          const SizedBox(height: 24),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: _logout,
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
