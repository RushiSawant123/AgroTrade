import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:agrotrade_new/l10n/app_localizations.dart';
import 'package:agrotrade_new/localization/app_language.dart';

import '../../auth/phone_otp_screen.dart';
import 'Models/helper_registration_data.dart';

class HelperAddressScreen extends StatefulWidget {
  final HelperRegistrationData helperData;

  const HelperAddressScreen({
    super.key,
    required this.helperData,
  });

  @override
  State<HelperAddressScreen> createState() => _HelperAddressScreenState();
}

class _HelperAddressScreenState extends State<HelperAddressScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();

  List<Map<String, dynamic>> _states = [];
  List<Map<String, dynamic>> _districts = [];

  int? _selectedStateId;
  String? _selectedStateName;

  int? _selectedDistrictId;
  String? _selectedDistrictName;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchStates();
  }

  // ================= FETCH STATES =================
  Future<void> _fetchStates() async {
    final data = await supabase
        .from('states')
        .select('state_id, state_name')
        .order('state_name');

    if (!mounted) return;
    setState(() {
      _states = List<Map<String, dynamic>>.from(data);
    });
  }

  // ================= FETCH DISTRICTS =================
  Future<void> _fetchDistricts(int stateId) async {
    final data = await supabase
        .from('districts')
        .select('district_id, district_name')
        .eq('state_id', stateId)
        .order('district_name');

    if (!mounted) return;
    setState(() {
      _districts = List<Map<String, dynamic>>.from(data);
      _selectedDistrictId = null;
      _selectedDistrictName = null;
    });
  }

  // ================= CONTINUE =================
  void _continue(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    widget.helperData.fullAddress = _addressController.text.trim();
    widget.helperData.stateId = _selectedStateId?.toString();
    widget.helperData.stateName = _selectedStateName;
    widget.helperData.districtId = _selectedDistrictId?.toString();
    widget.helperData.districtName = _selectedDistrictName;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PhoneOtpScreen(
          helperData: widget.helperData,
          isLogin: false,
          role: 'helper',
        ),
      ),
    );
  }

  // ================= LANGUAGE SWITCH =================
  void _showLanguageSheet() {
    showModalBottomSheet(
      context: context,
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
    _addressController.dispose();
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
                  title: Text(t.helperAddress),
                  centerTitle: true,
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
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _addressController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: t.fullAddress,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? t.addressRequired
                                  : null,
                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<int>(
                          initialValue: _selectedStateId,
                          decoration: InputDecoration(
                            labelText: t.selectState,
                            border: const OutlineInputBorder(),
                          ),
                          items: _states.map((state) {
                            return DropdownMenuItem<int>(
                              value: state['state_id'],
                              child: Text(state['state_name']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            final selected = _states
                                .firstWhere((e) => e['state_id'] == value);

                            setState(() {
                              _selectedStateId = value;
                              _selectedStateName = selected['state_name'];
                              _districts = [];
                            });

                            _fetchDistricts(value!);
                          },
                          validator: (value) =>
                              value == null ? t.selectState : null,
                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<int>(
                          initialValue: _selectedDistrictId,
                          decoration: InputDecoration(
                            labelText: t.selectDistrict,
                            border: const OutlineInputBorder(),
                          ),
                          items: _districts.map((district) {
                            return DropdownMenuItem<int>(
                              value: district['district_id'],
                              child: Text(district['district_name']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            final selected = _districts.firstWhere(
                                (e) => e['district_id'] == value);

                            setState(() {
                              _selectedDistrictId = value;
                              _selectedDistrictName =
                                  selected['district_name'];
                            });
                          },
                          validator: (value) =>
                              value == null ? t.selectDistrict : null,
                        ),

                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed:
                                _loading ? null : () => _continue(context),
                            child: _loading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : Text(t.continueButton),
                          ),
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
