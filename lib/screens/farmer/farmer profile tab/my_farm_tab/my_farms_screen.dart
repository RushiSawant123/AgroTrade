import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'edit_farm_address_screen.dart';
import 'add_farm_address_screen.dart';

class MyFarmsScreen extends StatefulWidget {
  const MyFarmsScreen({super.key});

  @override
  State<MyFarmsScreen> createState() => _MyFarmsScreenState();
}

class _MyFarmsScreenState extends State<MyFarmsScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> farms = [];
  String? farmerId;

  static const int maxFarms = 5;

  @override
  void initState() {
    super.initState();
    _fetchFarms();
  }

  // ---------------- FETCH FARMS ----------------
  Future<void> _fetchFarms() async {
    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        _showSnack("User not logged in");
        setState(() => loading = false);
        return;
      }

      // 🔍 Get farmer safely
      final farmer = await supabase
          .from('farmers')
          .select('id')
          .eq('firebase_uid', user.uid)
          .maybeSingle();

      if (farmer == null) {
        _showSnack("Farmer profile not found");
        setState(() => loading = false);
        return;
      }

      farmerId = farmer['id'];

      // 🔍 Fetch farms
      final data = await supabase
          .from('farmer_addresses')
          .select()
          .eq('farmer_id', farmerId!)
          .order('is_default', ascending: false)
          .order('created_at');

      setState(() {
        farms = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      debugPrint("FETCH FARMS ERROR: $e");
      _showSnack("Failed to load farms");
      setState(() => loading = false);
    }
  }

  // ---------------- DELETE FARM ----------------
  Future<void> _deleteFarm(String farmId) async {
    if (farms.length <= 1) {
      _showSnack("At least one farm is required");
      return;
    }

    await supabase.from('farmer_addresses').delete().eq('id', farmId);
    _fetchFarms();
  }

  // ---------------- SET DEFAULT FARM ----------------
  Future<void> _setDefaultFarm(String farmId) async {
    await supabase
        .from('farmer_addresses')
        .update({'is_default': false})
        .eq('farmer_id', farmerId!);

    await supabase
        .from('farmer_addresses')
        .update({'is_default': true})
        .eq('id', farmId);

    _fetchFarms();
  }

  // ---------------- ADD FARM ----------------
  Future<void> _addFarm() async {
    if (farms.length >= maxFarms) {
      _showSnack("You can add maximum $maxFarms farms only");
      return;
    }

    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddFarmAddressScreen()),
    );

    if (added == true) _fetchFarms();
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Farms")),

      floatingActionButton: FloatingActionButton(
        onPressed: _addFarm,
        child: const Icon(Icons.add),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : farms.isEmpty
              ? const Center(child: Text("No farms added"))
              : ListView.builder(
                  itemCount: farms.length,
                  itemBuilder: (_, i) {
                    final f = farms[i];
                    final isDefault = f['is_default'] == true;

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Row(
                          children: [
                            Expanded(child: Text(f['farm_address'])),
                            if (isDefault)
                              const Chip(
                                label: Text(
                                  "DEFAULT",
                                  style: TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.green,
                              ),
                          ],
                        ),
                        subtitle: Text(
                          "${f['taluka_name']}, ${f['district_name']}, ${f['state_name']} - ${f['pincode']}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.star,
                                color:
                                    isDefault ? Colors.orange : Colors.grey,
                              ),
                              onPressed: isDefault
                                  ? null
                                  : () => _setDefaultFarm(f['id']),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () async {
                                final updated = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EditFarmAddressScreen(farm: f),
                                  ),
                                );
                                if (updated == true) _fetchFarms();
                              },
                            ),
                            IconButton(
                              icon:
                                  const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteFarm(f['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
