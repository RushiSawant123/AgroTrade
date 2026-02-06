import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditFarmAddressScreen extends StatefulWidget {
  final Map<String, dynamic> farm;

  const EditFarmAddressScreen({
    super.key,
    required this.farm,
  });

  @override
  State<EditFarmAddressScreen> createState() =>
      _EditFarmAddressScreenState();
}

class _EditFarmAddressScreenState extends State<EditFarmAddressScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();

  int? stateId;
  int? districtId;
  int? talukaId;

  String? stateName;
  String? districtName;
  String? talukaName;

  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> districts = [];
  List<Map<String, dynamic>> talukas = [];

  bool loading = true;

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    _prefill();
  }

  // ================= PREFILL =================
  Future<void> _prefill() async {
    _addressController.text = widget.farm['farm_address'] ?? '';
    _pincodeController.text = widget.farm['pincode']?.toString() ?? '';

    stateId = widget.farm['state_id'];
    districtId = widget.farm['district_id'];
    talukaId = widget.farm['taluka_id'];

    stateName = widget.farm['state_name'];
    districtName = widget.farm['district_name'];
    talukaName = widget.farm['taluka_name'];

    await _loadStates();

    if (stateId != null) {
      await _loadDistricts(stateId!);
    }

    if (districtId != null) {
      await _loadTalukas(districtId!);
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  // ================= LOAD STATES =================
  Future<void> _loadStates() async {
    final data = await supabase
        .from('states')
        .select('state_id, state_name')
        .order('state_name');

    states = List<Map<String, dynamic>>.from(data);
  }

  // ================= LOAD DISTRICTS =================
  Future<void> _loadDistricts(int stateId) async {
    if (!mounted) return;

    setState(() {
      districts.clear();
      talukas.clear();
      districtId = null;
      talukaId = null;
      districtName = null;
      talukaName = null;
    });

    final data = await supabase
        .from('districts')
        .select('district_id, district_name')
        .eq('state_id', stateId)
        .order('district_name');

    if (!mounted) return;

    setState(() {
      districts = List<Map<String, dynamic>>.from(data);
    });
  }

  // ================= LOAD TALUKAS =================
  Future<void> _loadTalukas(int districtId) async {
    if (!mounted) return;

    setState(() {
      talukas.clear();
      talukaId = null;
      talukaName = null;
    });

    final data = await supabase
        .from('talukas')
        .select('taluka_id, taluka_name')
        .eq('district_id', districtId)
        .order('taluka_name');

    if (!mounted) return;

    setState(() {
      talukas = List<Map<String, dynamic>>.from(data);
    });
  }

  // ================= UPDATE =================
  Future<void> _update() async {
    if (stateId == null || districtId == null || talukaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select State, District and Taluka")),
      );
      return;
    }

    try {
      await supabase.from('farmer_addresses').update({
        'farm_address': _addressController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'state_id': stateId,
        'state_name': stateName,
        'district_id': districtId,
        'district_name': districtName,
        'taluka_id': talukaId,
        'taluka_name': talukaName,
      }).eq('id', widget.farm['id']);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update address")),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Farm Address")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // ADDRESS
            TextField(
              controller: _addressController,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: "Farm Full Address",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // PINCODE
            TextField(
              controller: _pincodeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: "Pincode",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // STATE
            DropdownButtonFormField<int>(
              initialValue: stateId,
              items: states
                  .map((s) => DropdownMenuItem<int>(
                        value: s['state_id'],
                        child: Text(s['state_name']),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;

                stateId = v;
                stateName = states
                    .firstWhere((e) => e['state_id'] == v)['state_name'];

                _loadDistricts(v);
              },
              decoration: const InputDecoration(
                labelText: "State",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // DISTRICT
            DropdownButtonFormField<int>(
              initialValue: districtId,
              items: districts
                  .map((d) => DropdownMenuItem<int>(
                        value: d['district_id'],
                        child: Text(d['district_name']),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;

                districtId = v;
                districtName = districts
                    .firstWhere((e) => e['district_id'] == v)['district_name'];

                _loadTalukas(v);
              },
              decoration: const InputDecoration(
                labelText: "District",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // TALUKA
            DropdownButtonFormField<int>(
              initialValue: talukaId,
              items: talukas
                  .map((t) => DropdownMenuItem<int>(
                        value: t['taluka_id'],
                        child: Text(t['taluka_name']),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;

                talukaId = v;
                talukaName = talukas
                    .firstWhere((e) => e['taluka_id'] == v)['taluka_name'];
              },
              decoration: const InputDecoration(
                labelText: "Taluka",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _update,
                child: const Text("Update Address"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
