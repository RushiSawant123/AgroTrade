import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


import '../../../../l10n/app_localizations.dart';
import 'add_listing_screen.dart';
import 'register_farmer_screen.dart';
import 'helper_farmer_listings_screen.dart';

class HelperHomeScreen extends StatefulWidget {
  const HelperHomeScreen({super.key});

  @override
  State<HelperHomeScreen> createState() => _HelperHomeScreenState();
}

class _HelperHomeScreenState extends State<HelperHomeScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;

  int? helperDistrictId;
  int? selectedTalukaId;

  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  List<Map<String, dynamic>> talukas = [];
  List<Map<String, dynamic>> allFarmers = [];
  List<Map<String, dynamic>> farmers = [];

  @override
  void initState() {
    super.initState();
    _loadHelperContext();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ---------------- LOAD HELPER CONTEXT ----------------
  Future<void> _loadHelperContext() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnackKey('sessionExpired');
        return;
      }

      final helper = await supabase
          .from('helpers')
          .select('district_id')
          .eq('firebase_uid', user.uid)
          .single();

      helperDistrictId = helper['district_id'];

      await _fetchTalukas();
      await _fetchDistrictFarmers();
    } catch (e) {
      _showSnackKey('failedToLoadHelper');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- FETCH TALUKAS ----------------
  Future<void> _fetchTalukas() async {
    final res = await supabase
        .from('talukas')
        .select('taluka_id, taluka_name')
        .eq('district_id', helperDistrictId!)
        .order('taluka_name');

    talukas = List<Map<String, dynamic>>.from(res);
  }

  // ---------------- FETCH FARMERS ----------------
  Future<void> _fetchDistrictFarmers() async {
    final res = await supabase
        .from('farmers')
        .select('''
          id,
          first_name,
          last_name,
          phone,
          farmer_addresses (
            id,
            farm_address,
            taluka_id,
            taluka_name,
            district_id
          )
        ''')
        .eq('farmer_addresses.district_id', helperDistrictId!);

    allFarmers = List<Map<String, dynamic>>.from(res);
    _applyFilters();
  }

  // ---------------- APPLY FILTERS ----------------
  void _applyFilters() {
    farmers = allFarmers.where((f) {
      if (f['farmer_addresses'] == null ||
          (f['farmer_addresses'] as List).isEmpty) {
        return false;
      }

      final addr = f['farmer_addresses'][0];

      final fullName =
          "${f['first_name']} ${f['last_name']}".toLowerCase();
      final phone = (f['phone'] ?? '').toString();

      final matchesTaluka =
          selectedTalukaId == null || addr['taluka_id'] == selectedTalukaId;

      final matchesSearch =
          searchQuery.isEmpty ||
          fullName.contains(searchQuery) ||
          phone.contains(searchQuery);

      return matchesTaluka && matchesSearch;
    }).toList();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.helperDashboard),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: t.registerFarmer,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RegisterFarmerScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _searchBar(t),
                _talukaDropdown(t),
                const SizedBox(height: 8),
                Expanded(
                  child: farmers.isEmpty
                      ? Center(child: Text(t.noFarmersFound))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: farmers.length,
                          itemBuilder: (_, i) =>
                              _farmerCard(farmers[i], t),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _searchBar(AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: t.searchByNameOrPhone,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (v) {
          setState(() {
            searchQuery = v.toLowerCase();
            _applyFilters();
          });
        },
      ),
    );
  }

  Widget _talukaDropdown(AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: DropdownButtonFormField<int>(
        initialValue: selectedTalukaId,
        decoration: InputDecoration(
          labelText: t.selectTaluka,
          border: const OutlineInputBorder(),
        ),
        hint: Text(t.allTalukas),
        items: talukas.map((tq) {
          return DropdownMenuItem<int>(
            value: tq['taluka_id'],
            child: Text(tq['taluka_name']),
          );
        }).toList(),
        onChanged: (v) {
          setState(() {
            selectedTalukaId = v;
            _applyFilters();
          });
        },
      ),
    );
  }

  Widget _farmerCard(Map<String, dynamic> f, AppLocalizations t) {
    final address = f['farmer_addresses'][0];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${f['first_name']} ${f['last_name']}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text("📞 ${f['phone'] ?? t.notAvailable}"),
            Text("📍 ${address['farm_address']}"),
            Text("${t.taluka}: ${address['taluka_name']}"),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(t.addListing),
                onPressed: () async {
                  final added = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddListingScreen(
                        farmer: {
                          'id': f['id'],
                          'phone': f['phone'],
                          'farm_id': address['id'],
                        },
                      ),
                    ),
                  );

                  if (added == true && mounted) {
                    _showSnackKey('listingAddedSuccess');
                  }
                },
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.list_alt),
                label: Text(t.viewListings),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HelperFarmerListingsScreen(
                        farmerId: f['id'],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- SAFE LOCALIZED SNACK ----------------
  void _showSnackKey(String key) {
    if (!mounted) return;
    final t = AppLocalizations.of(context)!;

    final msg = {
      'sessionExpired': t.sessionExpired,
      'failedToLoadHelper': t.failedToLoadHelper,
      'listingAddedSuccess': t.listingAddedSuccess,
    }[key]!;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
