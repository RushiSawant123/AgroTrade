import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/auth_wrapper.dart';
import '../../l10n/app_localizations.dart';
import '../../localization/app_language.dart';
import '../helper/register/Models/helper_registration_data.dart';

class PhoneOtpScreen extends StatefulWidget {
  final Map<String, dynamic>? farmerData;
  final HelperRegistrationData? helperData;
  final bool isLogin;
  final String role;

  const PhoneOtpScreen({
    super.key,
    this.farmerData,
    this.helperData,
    required this.isLogin,
    required this.role,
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

  // ================= SEND OTP =================
  Future<void> _sendOtp(BuildContext context) async {
    final t = AppLocalizations.of(context)!;

    if (_phoneController.text.trim().length != 10) {
      _showSnack(t.invalidNumber);
      return;
    }

    setState(() => _loading = true);

    await _auth.verifyPhoneNumber(
      phoneNumber: "+91${_phoneController.text.trim()}",
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async {
        await _auth.signInWithCredential(cred);
        await _onAuthSuccess();
      },
      verificationFailed: (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        _showSnack(e.message ?? t.phoneAuthFailed);
      },
      codeSent: (id, _) {
        if (!mounted) return;
        setState(() {
          _verificationId = id;
          _otpSent = true;
          _loading = false;
        });
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
  }

  // ================= VERIFY OTP =================
  Future<void> _verifyOtp(BuildContext context) async {
    final t = AppLocalizations.of(context)!;

    if (_otpController.text.trim().length != 6) {
      _showSnack(t.invalidNumber);
      return;
    }

    setState(() => _loading = true);

    try {
      final cred = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      );

      await _auth.signInWithCredential(cred);
      await _onAuthSuccess();
    } catch (_) {
      setState(() => _loading = false);
      _showSnack(t.otpFailed);
    }
  }

  // ================= AUTH SUCCESS =================
  Future<void> _onAuthSuccess() async {
    final phone = "+91${_phoneController.text.trim()}";
    final t = AppLocalizations.of(context)!;

    if (widget.isLogin) {
      _goToHome();
      return;
    }

    try {
      switch (widget.role) {
        case 'farmer':
          await _registerFarmer(phone);
          break;
        case 'buyer':
          await _registerBuyer(phone);
          break;
        case 'helper':
          await _registerHelper(phone);
          break;
      }
      _goToHome();
    } catch (_) {
      _showSnack(t.registrationFailed);
    }
  }

  // ================= REGISTRATIONS =================
  Future<void> _registerFarmer(String phone) async {
    final uid = _auth.currentUser!.uid;
    final data = widget.farmerData!;
    final exists = await supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', uid)
        .maybeSingle();
    if (exists != null) return;

    final farmer = await supabase.from('farmers').insert({
      'firebase_uid': uid,
      'first_name': data['firstName'],
      'last_name': data['lastName'],
      'dob': data['dob'],
      'age': data['age'],
      'phone': phone,
      'role': 'farmer',
    }).select().single();

    await supabase.from('farmer_addresses').insert({
      'farmer_id': farmer['id'],
      'farm_address': data['farm_address'],
      'state_id': data['state_id'],
      'state_name': data['state_name'],
      'district_id': data['district_id'],
      'district_name': data['district_name'],
      'taluka_id': data['taluka_id'],
      'taluka_name': data['taluka_name'],
      'pincode': data['pincode'],
      'is_default': true,
    });
  }

  Future<void> _registerBuyer(String phone) async {
    final uid = _auth.currentUser!.uid;
    final data = widget.farmerData!;
    final exists = await supabase
        .from('buyers')
        .select('id')
        .eq('firebase_uid', uid)
        .maybeSingle();
    if (exists != null) return;

    final buyer = await supabase.from('buyers').insert({
      'firebase_uid': uid,
      'role': 'buyer',
      'first_name': data['first_name'],
      'last_name': data['last_name'],
      'dob': data['dob'],
      'age': data['age'],
      'buyer_type': data['buyer_type'],
    }).select().single();

    final address = data['delivery_address'];
    await supabase.from('buyer_addresses').insert({
      'buyer_id': buyer['id'],
      'full_address': address['full_address'],
      'state_id': address['state_id'],
      'state_name': address['state_name'],
      'city': address['city'],
      'pincode': address['pincode'],
      'is_default': true,
    });
  }

  Future<void> _registerHelper(String phone) async {
    final uid = _auth.currentUser!.uid;
    final data = widget.helperData!;
    final exists = await supabase
        .from('helpers')
        .select('id')
        .eq('firebase_uid', uid)
        .maybeSingle();
    if (exists != null) return;

    await supabase.from('helpers').insert({
      'firebase_uid': uid,
      'first_name': data.firstName,
      'last_name': data.lastName,
      'full_address': data.fullAddress,
      'state_id': data.stateId,
      'state_name': data.stateName,
      'district_id': data.districtId,
      'district_name': data.districtName,
      'phone': phone,
      'role': 'helper',
    });
  }

  void _goToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
      (_) => false,
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.localeNotifier,
      builder: (context, locale, _) {
        final t = AppLocalizations.of(context)!;

        return Localizations.override(
          context: context,
          locale: locale,
          child: Scaffold(
            backgroundColor: const Color(0xFFFDF1E6),
            body: SafeArea(
              child: Column(
                children: [
                  _topBar(),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 16),
                            Text(
                              _otpSent
                                  ? t.verificationCodeTitle
                                  : t.otpVerificationTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _otpSent
                                  ? t.otpSubtitleVerify
                                  : t.otpSubtitleSend,
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 32),
                            if (!_otpSent) _phoneInput(t),
                            if (_otpSent) _otpInput(t),
                            const SizedBox(height: 32),
                            _primaryButton(context, t),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            onPressed: () {
              AppLanguage.localeNotifier.value =
                  AppLanguage.localeNotifier.value.languageCode == 'en'
                      ? const Locale('mr')
                      : const Locale('en');
            },
            child: const Text("EN | मराठी"),
          ),
        ],
      ),
    );
  }

  Widget _phoneInput(AppLocalizations t) {
    return TextField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      decoration: InputDecoration(
        counterText: "",
        prefixText: "+91 ",
        hintText: t.phoneHint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _otpInput(AppLocalizations t) {
    return TextField(
      controller: _otpController,
      maxLength: 6,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        counterText: "",
        hintText: t.otpHint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(
        letterSpacing: 12,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _primaryButton(BuildContext context, AppLocalizations t) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _loading
            ? null
            : () => _otpSent
                ? _verifyOtp(context)
                : _sendOtp(context),
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF8A50), Color(0xFFFF6A3D)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Center(
            child: _loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    t.continueButton,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
