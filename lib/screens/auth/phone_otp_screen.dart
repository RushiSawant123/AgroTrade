import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/auth_wrapper.dart';

class PhoneOtpScreen extends StatefulWidget {
  final Map<String, dynamic> farmerData;
  final bool isLogin;

  const PhoneOtpScreen({
    super.key,
    required this.farmerData,
    required this.isLogin,
  });

  @override
  State<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

class _PhoneOtpScreenState extends State<PhoneOtpScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SupabaseClient supabase = Supabase.instance.client;

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  bool _otpSent = false;
  bool _loading = false;

  Timer? _timer;
  int _seconds = 30;

  // ---------------- SEND OTP ----------------
  Future<void> _sendOtp() async {
    if (_phoneController.text.trim().length != 10) {
      _showSnack("Enter valid 10-digit phone number");
      return;
    }

    setState(() => _loading = true);

    await _auth.verifyPhoneNumber(
      phoneNumber: "+91${_phoneController.text.trim()}",
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
        await _onAuthSuccess();
      },
      verificationFailed: (e) {
        setState(() => _loading = false);
        _showSnack(e.message ?? "OTP failed");
      },
      codeSent: (id, _) {
        setState(() {
          _verificationId = id;
          _otpSent = true;
          _loading = false;
        });
        _startTimer();
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
  }

  // ---------------- VERIFY OTP ----------------
  Future<void> _verifyOtp() async {
    if (_otpController.text.trim().length != 6) {
      _showSnack("Enter valid OTP");
      return;
    }

    setState(() => _loading = true);

    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: _otpController.text.trim(),
    );

    await _auth.signInWithCredential(credential);
    await _onAuthSuccess();
  }

  // ---------------- AUTH SUCCESS ----------------
  Future<void> _onAuthSuccess() async {
    final uid = _auth.currentUser!.uid;
    final phone = "+91${_phoneController.text.trim()}";

    final existingFarmer = await supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', uid)
        .maybeSingle();

    String farmerId;

    if (existingFarmer == null) {
      final farmer = await supabase.from('farmers').insert({
        'firebase_uid': uid,
        'first_name': widget.farmerData['firstName'],
        'last_name': widget.farmerData['lastName'],
        'phone': phone,
        'role': 'farmer',
      }).select().single();

      farmerId = farmer['id'];
    } else {
      farmerId = existingFarmer['id'];
    }

    // SAVE FARM ADDRESS
    await supabase.from('farmer_addresses').insert({
      'farmer_id': farmerId,
      'farm_address': widget.farmerData['farm_address'],
      'pincode': widget.farmerData['pincode'],

      'state_id': widget.farmerData['state_id'],
      'state_name': widget.farmerData['state_name'],

      'district_id': widget.farmerData['district_id'],
      'district_name': widget.farmerData['district_name'],

      'taluka_id': widget.farmerData['taluka_id'],
      'taluka_name': widget.farmerData['taluka_name'],
    });

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
      (_) => false,
    );
  }

  // ---------------- TIMER ----------------
  void _startTimer() {
    _timer?.cancel();
    _seconds = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) timer.cancel();
      setState(() => _seconds--);
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Phone Verification")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_otpSent) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  prefixText: "+91 ",
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _sendOtp,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text("Send OTP"),
              ),
            ],
            if (_otpSent) ...[
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(labelText: "OTP"),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _verifyOtp,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text("Verify OTP"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
