import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../screens/auth/auth_landing_screen.dart';
import '../screens/dashboard/main_dashboard.dart';
import '../screens/buyer/buyer_bottom_nav.dart';
import '../core/network/offline_popup.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool _loading = true;
  String? _role; // farmer | buyer | helper | unregistered
  String _name = "User";

  @override
  void initState() {
    super.initState();
    _initAuth();
  }

  Future<bool> _hasInternet() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> _initAuth() async {
    final user = FirebaseAuth.instance.currentUser;

    // 🔴 NOT LOGGED IN
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _role = null;
      });
      return;
    }

    // 🚫 NO INTERNET → show popup & stop execution
    if (!await _hasInternet()) {
      if (mounted) {
        OfflinePopup.show(context);
        setState(() => _loading = false);
      }
      return;
    }

    try {
      final uid = user.uid;

      // ================= FARMER =================
      final farmer = await supabase
          .from('farmers')
          .select('first_name, last_name, role')
          .eq('firebase_uid', uid)
          .maybeSingle();

      if (!mounted) return;

      if (farmer != null) {
        final first = farmer['first_name'] ?? '';
        final last = farmer['last_name'] ?? '';

        setState(() {
          _role = farmer['role'] ?? 'farmer';
          _name = ('$first $last').trim().isEmpty
              ? 'Farmer'
              : ('$first $last').trim();
          _loading = false;
        });
        return;
      }

      // ================= BUYER =================
      final buyer = await supabase
          .from('buyers')
          .select('first_name, last_name, role')
          .eq('firebase_uid', uid)
          .maybeSingle();

      if (!mounted) return;

      if (buyer != null) {
        final first = buyer['first_name'] ?? '';
        final last = buyer['last_name'] ?? '';

        setState(() {
          _role = buyer['role'] ?? 'buyer';
          _name = ('$first $last').trim().isEmpty
              ? 'Buyer'
              : ('$first $last').trim();
          _loading = false;
        });
        return;
      }

      // ================= HELPER =================
      final helper = await supabase
          .from('helpers')
          .select('first_name, last_name, role')
          .eq('firebase_uid', uid)
          .maybeSingle();

      if (!mounted) return;

      if (helper != null) {
        final first = helper['first_name'] ?? '';
        final last = helper['last_name'] ?? '';

        setState(() {
          _role = helper['role'] ?? 'helper';
          _name = ('$first $last').trim().isEmpty
              ? 'Helper'
              : ('$first $last').trim();
          _loading = false;
        });
        return;
      }

      // 🔐 LOGGED IN BUT NOT REGISTERED
      setState(() {
        _role = 'unregistered';
        _loading = false;
      });
    } catch (e) {
      // ❗ NETWORK / SUPABASE ERROR — DO NOT CRASH
      debugPrint("AUTH WRAPPER ERROR: $e");

      if (mounted) {
        OfflinePopup.show(context);
        setState(() => _loading = false);
      }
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

    // 🔐 LOGGED IN BUT NOT REGISTERED
    if (_role == 'unregistered') {
      return const AuthLandingScreen();
    }

    // 🛒 BUYER
    if (_role == 'buyer') {
      return const BuyerBottomNav();
    }

    // 🧑‍🌾 FARMER / 🧑‍🔧 HELPER
    return MainDashboard(
      role: _role!,
      name: _name,
    );
  }
}
