import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddFarmAddressScreen extends StatefulWidget {
  const AddFarmAddressScreen({super.key});

  @override
  State<AddFarmAddressScreen> createState() => _AddFarmAddressScreenState();
}

class _AddFarmAddressScreenState extends State<AddFarmAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  final _farmAddressController = TextEditingController();
  final _pincodeController = TextEditingController();

  final SupabaseClient supabase = Supabase.instance.client;

  // dropdown data
  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> districts = [];
  List<Map<String, dynamic>> talukas = [];

  int? stateId;
  int? districtId;
  int? talukaId;

  String? stateName;
  String? districtName;
  String? talukaName;

  bool loadingStates = true;
  bool loadingDistricts = false;
  bool loadingTalukas = false;
  bool saving = false;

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
  Future<void> _fetchDistricts(int sid) async {
    setState(() {
      loadingDistricts = true;
      districts.clear();
      talukas.clear();
      districtId = null;
      talukaId = null;
    });

    final res = await supabase
        .from('districts')
        .select('district_id, district_name')
        .eq('state_id', sid)
        .order('district_name');

    setState(() {
      districts = List<Map<String, dynamic>>.from(res);
      loadingDistricts = false;
    });
  }

  // ---------------- FETCH TALUKAS ----------------
  Future<void> _fetchTalukas(int did) async {
    setState(() {
      loadingTalukas = true;
      talukas.clear();
      talukaId = null;
    });

    final res = await supabase
        .from('talukas')
        .select('taluka_id, taluka_name')
        .eq('district_id', did)
        .order('taluka_name');

    setState(() {
      talukas = List<Map<String, dynamic>>.from(res);
      loadingTalukas = false;
    });
  }

  // ---------------- SAVE FARM ----------------
  Future<void> _saveFarm() async {
    if (!_formKey.currentState!.validate() ||
        stateId == null ||
        districtId == null ||
        talukaId == null) {
      _show("Please complete all fields");
      return;
    }

    setState(() => saving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final farmer = await supabase
          .from('farmers')
          .select('id')
          .eq('firebase_uid', uid)
          .single();

      final farmerId = farmer['id'];

      // 🔒 MAX 5 FARMS RULE
      final farms = await supabase
          .from('farmer_addresses')
          .select('id')
          .eq('farmer_id', farmerId);

      if (farms.length >= 5) {
        _show("You can add maximum 5 farms only");
        setState(() => saving = false);
        return;
      }

      await supabase.from('farmer_addresses').insert({
        'farmer_id': farmerId,
        'farm_address': _farmAddressController.text.trim(),
        'pincode': int.parse(_pincodeController.text.trim()),
        'state_id': stateId,
        'state_name': stateName,
        'district_id': districtId,
        'district_name': districtName,
        'taluka_id': talukaId,
        'taluka_name': talukaName,
        'is_default': false,
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _show("Failed to save farm");
    }

    setState(() => saving = false);
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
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
      appBar: AppBar(title: const Text("Add Farm Address")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // FARM ADDRESS
              TextFormField(
                controller: _farmAddressController,
                decoration: const InputDecoration(
                  labelText: "Farm Address",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Required" : null,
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
                validator: (v) =>
                    v != null && RegExp(r'^\d{6}$').hasMatch(v)
                        ? null
                        : "Invalid pincode",
              ),

              const SizedBox(height: 16),

              // STATE
              DropdownButtonFormField<int>(
                initialValue: stateId,
                hint: loadingStates
                    ? const Text("Loading states...")
                    : const Text("Select State"),
                items: states.map<DropdownMenuItem<int>>((s) {
                  return DropdownMenuItem<int>(
                    value: s['state_id'] as int,
                    child: Text(s['state_name']),
                    onTap: () => stateName = s['state_name'],
                  );
                }).toList(),
                onChanged: loadingStates
                    ? null
                    : (v) {
                        setState(() => stateId = v);
                        _fetchDistricts(v!);
                      },
                validator: (v) => v == null ? "Select state" : null,
              ),

              const SizedBox(height: 16),

              // DISTRICT
              DropdownButtonFormField<int>(
                initialValue: districtId,
                hint: loadingDistricts
                    ? const Text("Loading districts...")
                    : const Text("Select District"),
                items: districts.map<DropdownMenuItem<int>>((d) {
                  return DropdownMenuItem<int>(
                    value: d['district_id'] as int,
                    child: Text(d['district_name']),
                    onTap: () => districtName = d['district_name'],
                  );
                }).toList(),
                onChanged: districts.isEmpty
                    ? null
                    : (v) {
                        setState(() => districtId = v);
                        _fetchTalukas(v!);
                      },
                validator: (v) => v == null ? "Select district" : null,
              ),

              const SizedBox(height: 16),

              // TALUKA
              DropdownButtonFormField<int>(
                initialValue: talukaId,
                hint: loadingTalukas
                    ? const Text("Loading talukas...")
                    : const Text("Select Taluka"),
                items: talukas.map<DropdownMenuItem<int>>((t) {
                  return DropdownMenuItem<int>(
                    value: t['taluka_id'] as int,
                    child: Text(t['taluka_name']),
                    onTap: () => talukaName = t['taluka_name'],
                  );
                }).toList(),
                onChanged: talukas.isEmpty
                    ? null
                    : (v) => setState(() => talukaId = v),
                validator: (v) => v == null ? "Select taluka" : null,
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: saving ? null : _saveFarm,
                child: saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save Farm"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
