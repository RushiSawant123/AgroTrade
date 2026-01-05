import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/phone_otp_screen.dart';

class FarmerFarmAddressScreen extends StatefulWidget {
  final Map<String, dynamic> farmerBasicData;

  const FarmerFarmAddressScreen({
    super.key,
    required this.farmerBasicData,
  });

  @override
  State<FarmerFarmAddressScreen> createState() =>
      _FarmerFarmAddressScreenState();
}

class _FarmerFarmAddressScreenState extends State<FarmerFarmAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  final _farmAddressController = TextEditingController();
  final _pincodeController = TextEditingController();

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> districts = [];
  List<Map<String, dynamic>> talukas = [];

  int? selectedStateId;
  String? selectedStateName;

  int? selectedDistrictId;
  String? selectedDistrictName;

  int? selectedTalukaId;
  String? selectedTalukaName;

  bool loadingStates = true;
  bool loadingDistricts = false;
  bool loadingTalukas = false;

  @override
  void initState() {
    super.initState();
    _fetchStates();
  }

  // ---------------- FETCH STATES ----------------
  Future<void> _fetchStates() async {
    final res = await supabase
        .from('states')
        .select('state_id, state_name')
        .order('state_name');

    setState(() {
      states = List<Map<String, dynamic>>.from(res);
      loadingStates = false;
    });
  }

  // ---------------- FETCH DISTRICTS ----------------
  Future<void> _fetchDistricts(int stateId) async {
    setState(() {
      loadingDistricts = true;
      districts.clear();
      talukas.clear();
      selectedDistrictId = null;
      selectedTalukaId = null;
    });

    final res = await supabase
        .from('districts')
        .select('district_id, district_name')
        .eq('state_id', stateId)
        .order('district_name');

    setState(() {
      districts = List<Map<String, dynamic>>.from(res);
      loadingDistricts = false;
    });
  }

  // ---------------- FETCH TALUKAS ----------------
  Future<void> _fetchTalukas(int districtId) async {
    setState(() {
      loadingTalukas = true;
      talukas.clear();
      selectedTalukaId = null;
    });

    final res = await supabase
        .from('talukas')
        .select('taluka_id, taluka_name')
        .eq('district_id', districtId)
        .order('taluka_name');

    setState(() {
      talukas = List<Map<String, dynamic>>.from(res);
      loadingTalukas = false;
    });
  }

  // ---------------- SUBMIT ----------------
  void _onContinue() {
    if (!_formKey.currentState!.validate() ||
        selectedStateId == null ||
        selectedDistrictId == null ||
        selectedTalukaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    final farmerData = {
      ...widget.farmerBasicData,

      // ADDRESS
      'farm_address': _farmAddressController.text.trim(),
      'pincode': _pincodeController.text.trim(),

      // STATE
      'state_id': selectedStateId,
      'state_name': selectedStateName,

      // DISTRICT
      'district_id': selectedDistrictId,
      'district_name': selectedDistrictName,

      // TALUKA
      'taluka_id': selectedTalukaId,
      'taluka_name': selectedTalukaName,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhoneOtpScreen(
          farmerData: farmerData,
          isLogin: false,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _farmAddressController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Farm Address")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // FARM ADDRESS
              TextFormField(
                controller: _farmAddressController,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: "Farm Full Address",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Address required" : null,
              ),

              const SizedBox(height: 16),

              // PINCODE
              TextFormField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: "Pincode",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Pincode required";
                  }
                  if (!RegExp(r'^\d{6}$').hasMatch(v)) {
                    return "Enter valid 6-digit pincode";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // STATE
              DropdownButtonFormField<int>(
                value: selectedStateId,
                hint: loadingStates
                    ? const Text("Loading states...")
                    : const Text("Select State"),
                items: states.map((s) {
                  return DropdownMenuItem<int>(
                    value: s['state_id'],
                    child: Text(s['state_name']),
                    onTap: () => selectedStateName = s['state_name'],
                  );
                }).toList(),
                onChanged: loadingStates
                    ? null
                    : (v) {
                        setState(() => selectedStateId = v);
                        _fetchDistricts(v!);
                      },
                validator: (v) => v == null ? "Select state" : null,
              ),

              const SizedBox(height: 16),

              // DISTRICT
              DropdownButtonFormField<int>(
                value: selectedDistrictId,
                hint: loadingDistricts
                    ? const Text("Loading districts...")
                    : const Text("Select District"),
                items: districts.map((d) {
                  return DropdownMenuItem<int>(
                    value: d['district_id'],
                    child: Text(d['district_name']),
                    onTap: () =>
                        selectedDistrictName = d['district_name'],
                  );
                }).toList(),
                onChanged: districts.isEmpty
                    ? null
                    : (v) {
                        setState(() => selectedDistrictId = v);
                        _fetchTalukas(v!);
                      },
                validator: (v) => v == null ? "Select district" : null,
              ),

              const SizedBox(height: 16),

              // TALUKA
              DropdownButtonFormField<int>(
                value: selectedTalukaId,
                hint: loadingTalukas
                    ? const Text("Loading talukas...")
                    : const Text("Select Taluka"),
                items: talukas.map((t) {
                  return DropdownMenuItem<int>(
                    value: t['taluka_id'],
                    child: Text(t['taluka_name']),
                    onTap: () => selectedTalukaName = t['taluka_name'],
                  );
                }).toList(),
                onChanged:
                    talukas.isEmpty ? null : (v) => selectedTalukaId = v,
                validator: (v) => v == null ? "Select taluka" : null,
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _onContinue,
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
