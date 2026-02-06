import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'verify_helper_number_otp_screen.dart';

class ChangeHelperNumberScreen extends StatefulWidget {
  const ChangeHelperNumberScreen({super.key});

  @override
  State<ChangeHelperNumberScreen> createState() =>
      _ChangeHelperNumberScreenState();
}

class _ChangeHelperNumberScreenState
    extends State<ChangeHelperNumberScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  // ---------------- SEND OTP ----------------
  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();

    if (phone.length != 10) {
      _showSnack('Enter valid 10-digit phone number');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$phone',

        // Auto-verification (Android)
        verificationCompleted: (PhoneAuthCredential credential) async {
          // We do nothing here (manual OTP flow)
        },

        verificationFailed: (FirebaseAuthException e) {
          _showSnack(e.message ?? 'Verification failed');
          setState(() => loading = false);
        },

        // OTP sent
        codeSent: (String verificationId, int? resendToken) {
          setState(() => loading = false);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VerifyHelperNumberOtpScreen(
                verificationId: verificationId,
                newPhoneNumber: '+91$phone',
              ),
            ),
          );
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() => loading = false);
        },
      );
    } catch (e) {
      _showSnack('Failed to send OTP');
      setState(() => loading = false);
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
      appBar: AppBar(
        title: const Text('Change Number'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'New Phone Number',
                prefixText: '+91 ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : _sendOtp,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Send OTP'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
