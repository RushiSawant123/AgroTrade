import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyHelperNumberOtpScreen extends StatefulWidget {
  final String verificationId;
  final String newPhoneNumber;

  const VerifyHelperNumberOtpScreen({
    super.key,
    required this.verificationId,
    required this.newPhoneNumber,
  });

  @override
  State<VerifyHelperNumberOtpScreen> createState() =>
      _VerifyHelperNumberOtpScreenState();
}

class _VerifyHelperNumberOtpScreenState
    extends State<VerifyHelperNumberOtpScreen> {
  final TextEditingController _otpCtrl = TextEditingController();

  late String _verificationId; // ✅ always keep latest here

  bool loading = false;
  int _secondsRemaining = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _startTimer();
  }

  @override
  void dispose() {
    _otpCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // ---------------- TIMER ----------------
  void _startTimer() {
    _secondsRemaining = 30;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      if (_secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  // ---------------- VERIFY OTP ----------------
  Future<void> _verifyOtp() async {
    final otp = _otpCtrl.text.trim();

    if (otp.length != 6) {
      _showSnack('Enter valid OTP');
      return;
    }

    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: otp,
      );

      // 1️⃣ Update Firebase phone
      final user = FirebaseAuth.instance.currentUser!;
      await user.updatePhoneNumber(credential);
      await user.reload(); // 🔑 important

      // 2️⃣ Update Supabase phone
      await Supabase.instance.client
          .from('helpers')
          .update({'phone': widget.newPhoneNumber})
          .eq('firebase_uid', user.uid);

      if (!mounted) return;

      // 3️⃣ Notify Account screen to refresh
      Navigator.pop(context, true);
    } catch (e) {
      _showSnack('Invalid OTP');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- RESEND OTP ----------------
  Future<void> _resendOtp() async {
    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.newPhoneNumber,

        verificationCompleted: (_) {},

        verificationFailed: (e) {
          _showSnack(e.message ?? 'Failed to resend OTP');
        },

        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId; // ✅ update locally
          _startTimer();
        },

        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (e) {
      _showSnack('Failed to resend OTP');
    } finally {
      if (mounted) setState(() => loading = false);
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
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Enter OTP',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : _verifyOtp,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Verify'),
              ),
            ),

            const SizedBox(height: 16),

            _secondsRemaining > 0
                ? Text('Resend OTP in $_secondsRemaining sec')
                : TextButton(
                    onPressed: loading ? null : _resendOtp,
                    child: const Text('Resend OTP'),
                  ),
          ],
        ),
      ),
    );
  }
}
