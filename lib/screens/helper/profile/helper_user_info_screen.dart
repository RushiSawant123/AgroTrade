import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HelperUserInfoScreen extends StatefulWidget {
  const HelperUserInfoScreen({super.key});

  @override
  State<HelperUserInfoScreen> createState() => _HelperUserInfoScreenState();
}

class _HelperUserInfoScreenState extends State<HelperUserInfoScreen> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();

  bool loading = true;
  bool saving = false;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  // ---------------- LOAD USER INFO ----------------
  Future<void> _loadUserInfo() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('helpers')
          .select('first_name, last_name')
          .eq('firebase_uid', user.uid)
          .single();

      _firstNameCtrl.text = data['first_name'] ?? '';
      _lastNameCtrl.text = data['last_name'] ?? '';
    } catch (e) {
      _showSnack('Failed to load user info');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- SAVE ----------------
  Future<void> _save() async {
    final first = _firstNameCtrl.text.trim();
    final last = _lastNameCtrl.text.trim();

    if (first.isEmpty) {
      _showSnack('First name is required');
      return;
    }

    setState(() => saving = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      await supabase.from('helpers').update({
        'first_name': first,
        'last_name': last,
      }).eq('firebase_uid', user.uid);

      if (!mounted) return;

      Navigator.pop(context, true); // ✅ notify Account screen
    } catch (e) {
      _showSnack('Failed to save');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Information')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: _firstNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'First Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _lastNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Last Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saving ? null : _save,
                      child: saving
                          ? const CircularProgressIndicator()
                          : const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
