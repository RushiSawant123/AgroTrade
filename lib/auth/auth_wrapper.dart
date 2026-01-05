import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/auth/auth_landing_screen.dart';
import '../screens/dashboard/main_dashboard.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _loading = true;
  String _role = "farmer";
  String _name = "User";

  final SupabaseClient supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _initAuth();
  }

  Future<void> _initAuth() async {
    final user = FirebaseAuth.instance.currentUser;

    // 🔴 NOT LOGGED IN
    if (user == null) {
      if (!mounted) return;
      setState(() => _loading = false);
      return;
    }

    try {
      // 🟢 FETCH FARMER FROM SUPABASE
      final profile = await supabase
          .from('farmers')
          .select('first_name, last_name, role')
          .eq('firebase_uid', user.uid)
          .maybeSingle();

      if (!mounted) return;

      if (profile != null) {
        final firstName = profile['first_name'] ?? "";
        final lastName = profile['last_name'] ?? "";

        setState(() {
          _role = profile['role'] ?? "farmer";
          _name = ("$firstName $lastName").trim().isEmpty
              ? "User"
              : ("$firstName $lastName").trim();
          _loading = false;
        });
      } else {
        // ⚠️ Firebase user exists but no DB record
        setState(() {
          _role = "farmer";
          _name = "User";
          _loading = false;
        });
      }
    } catch (e) {
      // ❗ DO NOT LOGOUT USER ON DB FAILURE
      if (!mounted) return;
      setState(() {
        _role = "farmer";
        _name = "User";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ⏳ LOADING
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 🔴 NOT LOGGED IN
    if (FirebaseAuth.instance.currentUser == null) {
      return const AuthLandingScreen();
    }

    // 🟢 LOGGED IN
    return MainDashboard(
      role: _role,
      name: _name,
    );
  }
}
