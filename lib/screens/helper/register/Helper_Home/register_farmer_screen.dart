import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterFarmerScreen extends StatefulWidget {
  const RegisterFarmerScreen({super.key});

  @override
  State<RegisterFarmerScreen> createState() => _RegisterFarmerScreenState();
}

class _RegisterFarmerScreenState extends State<RegisterFarmerScreen> {
  final supabase = Supabase.instance.client;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final _formKey = GlobalKey<FormState>();

  // -------- BASIC INFO --------
  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  // -------- ADDRESS --------
  final addressCtrl = TextEditingController();
  final pincodeCtrl = TextEditingController();

  int? stateId;
  int? districtId;
  int? talukaId;

  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> districts = [];
  List<Map<String, dynamic>> talukas = [];

  // -------- OTP --------
  final otpCtrl = TextEditingController();
  String? verificationId;
  bool otpSent = false;
  bool loading = false;

  late int helperDistrictId;

  @override
  void initState() {
    super.initState();
    _loadHelperContext();
  }

  // ================= LOAD HELPER CONTEXT =================
  Future<void> _loadHelperContext() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final helper = await supabase
        .from('helpers')
        .select('state_id, district_id')
        .eq('firebase_uid', uid)
        .single();

    stateId = helper['state_id'];
    helperDistrictId = helper['district_id'];
    districtId = helperDistrictId;

    await _fetchStates();
    await _fetchDistricts();
    await _fetchTalukas();
  }

  // ================= FETCH STATES =================
  Future<void> _fetchStates() async {
    final res =
        await supabase.from('states').select('state_id, state_name');
    states = List<Map<String, dynamic>>.from(res);
    setState(() {});
  }

  // ================= FETCH DISTRICTS =================
Future<void> _fetchDistricts() async {
  if (stateId == null) return; // ✅ FIX

  final res = await supabase
      .from('districts')
      .select('district_id, district_name')
      .eq('state_id', stateId!); // safe now

  districts = List<Map<String, dynamic>>.from(res);
  setState(() {});
}


  // ================= FETCH TALUKAS =================
  Future<void> _fetchTalukas() async {
    final res = await supabase
        .from('talukas')
        .select('taluka_id, taluka_name')
        .eq('district_id', helperDistrictId);

    talukas = List<Map<String, dynamic>>.from(res);
    setState(() {});
  }

  // ================= SEND OTP =================
  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    await _auth.verifyPhoneNumber(
      phoneNumber: "+91${phoneCtrl.text.trim()}",
      verificationCompleted: (cred) async {
        await _auth.signInWithCredential(cred);
        await _saveFarmer();
      },
      verificationFailed: (e) {
        setState(() => loading = false);
        _showSnack(e.message ?? "OTP failed");
      },
      codeSent: (id, _) {
        setState(() {
          verificationId = id;
          otpSent = true;
          loading = false;
        });
      },
      codeAutoRetrievalTimeout: (id) => verificationId = id,
    );
  }

  // ================= VERIFY OTP =================
  Future<void> _verifyOtp() async {
    if (otpCtrl.text.length != 6) {
      _showSnack("Invalid OTP");
      return;
    }

    setState(() => loading = true);

    final cred = PhoneAuthProvider.credential(
      verificationId: verificationId!,
      smsCode: otpCtrl.text,
    );

    await _auth.signInWithCredential(cred);
    await _saveFarmer();
  }

  // ================= SAVE FARMER =================
  Future<void> _saveFarmer() async {
    try {
      final uid = _auth.currentUser!.uid;

      final existing = await supabase
          .from('farmers')
          .select('id')
          .eq('firebase_uid', uid)
          .maybeSingle();

      if (existing == null) {
        final farmer = await supabase
            .from('farmers')
            .insert({
              'firebase_uid': uid,
              'first_name': firstNameCtrl.text.trim(),
              'last_name': lastNameCtrl.text.trim(),
              'phone': "+91${phoneCtrl.text.trim()}",
              'role': 'farmer',
            })
            .select()
            .single();

        await supabase.from('farmer_addresses').insert({
          'farmer_id': farmer['id'],
          'farm_address': addressCtrl.text.trim(),
          'pincode': pincodeCtrl.text.trim(),
          'state_id': stateId,
          'district_id': districtId,
          'taluka_id': talukaId,
          'is_default': true,
        });
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showSnack("Failed to register farmer");
    } finally {
      setState(() => loading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register Farmer")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input(firstNameCtrl, "First Name"),
              _input(lastNameCtrl, "Last Name"),
              _input(phoneCtrl, "Phone Number", isNumber: true),

              const SizedBox(height: 12),

              _dropdown(
                "Taluka",
                talukas,
                talukaId,
                (v) => setState(() => talukaId = v),
              ),

              _input(addressCtrl, "Farm Address"),
              _input(pincodeCtrl, "Pincode", isNumber: true),

              if (otpSent)
                _input(otpCtrl, "Enter OTP", isNumber: true),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: loading
                    ? null
                    : otpSent
                        ? _verifyOtp
                        : _sendOtp,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(otpSent ? "Verify OTP" : "Send OTP"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _input(TextEditingController c, String label,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: isNumber ? TextInputType.number : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) =>
            v == null || v.trim().isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _dropdown(
    String label,
    List<Map<String, dynamic>> items,
    int? value,
    ValueChanged<int?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items
            .map(
              (i) => DropdownMenuItem(
                value: i.values.first as int,
                child: Text(i.values.last.toString()),
              ),
            )
            .toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? "Required" : null,
      ),
    );
  }
}
