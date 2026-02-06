import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../localization/app_language.dart';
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

  final SupabaseClient supabase = Supabase.instance.client;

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

  // ================= FETCH STATES =================
  Future<void> _fetchStates() async {
    final res = await supabase
        .from('states')
        .select('state_id, state_name')
        .order('state_name');

    if (!mounted) return;

    setState(() {
      states = List<Map<String, dynamic>>.from(res);
      loadingStates = false;
    });
  }

  // ================= FETCH DISTRICTS =================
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

    if (!mounted) return;

    setState(() {
      districts = List<Map<String, dynamic>>.from(res);
      loadingDistricts = false;
    });
  }

  // ================= FETCH TALUKAS =================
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

    if (!mounted) return;

    setState(() {
      talukas = List<Map<String, dynamic>>.from(res);
      loadingTalukas = false;
    });
  }

  // ================= SUBMIT =================
  void _onContinue(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate() ||
        selectedStateId == null ||
        selectedDistrictId == null ||
        selectedTalukaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.selectAllFields)),
      );
      return;
    }

    final farmerData = {
      ...widget.farmerBasicData,
      'farm_address': _farmAddressController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'state_id': selectedStateId,
      'state_name': selectedStateName,
      'district_id': selectedDistrictId,
      'district_name': selectedDistrictName,
      'taluka_id': selectedTalukaId,
      'taluka_name': selectedTalukaName,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhoneOtpScreen(
          farmerData: farmerData,
          isLogin: false,
          role: 'farmer',
        ),
      ),
    );
  }

  // ================= LANGUAGE SWITCH =================
  void _showLanguageSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('English'),
            onTap: () {
              AppLanguage.localeNotifier.value = const Locale('en');
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('मराठी'),
            onTap: () {
              AppLanguage.localeNotifier.value = const Locale('mr');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _farmAddressController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.localeNotifier,
      builder: (context, locale, _) {
        return Localizations.override(
          context: context,
          locale: locale,
          child: Builder(
            builder: (context) {
              final t = AppLocalizations.of(context)!;

              return Scaffold(
                appBar: AppBar(
                  title: Text(t.farmAddressTitle),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.language),
                      onPressed: _showLanguageSheet,
                    ),
                  ],
                ),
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
                          decoration: InputDecoration(
                            labelText: t.farmFullAddress,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? t.addressRequired
                                  : null,
                        ),

                        const SizedBox(height: 16),

                        // PINCODE
                        TextFormField(
                          controller: _pincodeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            labelText: t.pincode,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return t.pincodeRequired;
                            }
                            if (!RegExp(r'^\d{6}$').hasMatch(v)) {
                              return t.invalidPincode;
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // STATE
                        DropdownButtonFormField<int>(
                          initialValue: selectedStateId,
                          decoration: InputDecoration(
                            labelText: t.selectState,
                            border: const OutlineInputBorder(),
                          ),
                          items: states.map((s) {
                            return DropdownMenuItem<int>(
                              value: s['state_id'],
                              child: Text(s['state_name']),
                            );
                          }).toList(),
                          onChanged: loadingStates
                              ? null
                              : (v) {
                                  final state = states.firstWhere(
                                      (e) => e['state_id'] == v);

                                  setState(() {
                                    selectedStateId = v;
                                    selectedStateName =
                                        state['state_name'];
                                  });

                                  _fetchDistricts(v!);
                                },
                          validator: (v) =>
                              v == null ? t.selectState : null,
                        ),

                        const SizedBox(height: 16),

                        // DISTRICT
                        DropdownButtonFormField<int>(
                          initialValue: selectedDistrictId,
                          decoration: InputDecoration(
                            labelText: t.selectDistrict,
                            border: const OutlineInputBorder(),
                          ),
                          items: districts.map((d) {
                            return DropdownMenuItem<int>(
                              value: d['district_id'],
                              child: Text(d['district_name']),
                            );
                          }).toList(),
                          onChanged: districts.isEmpty
                              ? null
                              : (v) {
                                  final district = districts.firstWhere(
                                      (e) => e['district_id'] == v);

                                  setState(() {
                                    selectedDistrictId = v;
                                    selectedDistrictName =
                                        district['district_name'];
                                  });

                                  _fetchTalukas(v!);
                                },
                          validator: (v) =>
                              v == null ? t.selectDistrict : null,
                        ),

                        const SizedBox(height: 16),

                        // TALUKA
                        DropdownButtonFormField<int>(
                          initialValue: selectedTalukaId,
                          decoration: InputDecoration(
                            labelText: t.selectTaluka,
                            border: const OutlineInputBorder(),
                          ),
                          items: talukas.map((tItem) {
                            return DropdownMenuItem<int>(
                              value: tItem['taluka_id'],
                              child: Text(tItem['taluka_name']),
                            );
                          }).toList(),
                          onChanged: talukas.isEmpty
                              ? null
                              : (v) {
                                  final taluka = talukas.firstWhere(
                                      (e) => e['taluka_id'] == v);

                                  setState(() {
                                    selectedTalukaId = v;
                                    selectedTalukaName =
                                        taluka['taluka_name'];
                                  });
                                },
                          validator: (v) =>
                              v == null ? t.selectTaluka : null,
                        ),

                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: () => _onContinue(context),
                          child: Text(t.continueButton),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
