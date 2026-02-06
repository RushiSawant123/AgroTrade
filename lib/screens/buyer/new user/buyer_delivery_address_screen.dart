import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agrotrade_new/l10n/app_localizations.dart';
import 'package:agrotrade_new/localization/app_language.dart';
import 'package:agrotrade_new/screens/auth/phone_otp_screen.dart';

class BuyerDeliveryAddressScreen extends StatefulWidget {
  final Map<String, dynamic> buyerData;

  const BuyerDeliveryAddressScreen({
    super.key,
    required this.buyerData,
  });

  @override
  State<BuyerDeliveryAddressScreen> createState() =>
      _BuyerDeliveryAddressScreenState();
}

class _BuyerDeliveryAddressScreenState
    extends State<BuyerDeliveryAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final SupabaseClient supabase = Supabase.instance.client;
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  List<Map<String, dynamic>> states = [];
  int? selectedStateId;
  String? selectedStateName;
  bool loading = true;
  final RegExp pincodeRegex = RegExp(r'^[0-9]{6}$');

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  Future<void> _loadStates() async {
    try {
      final response = await supabase
          .from('states')
          .select('state_id, state_name')
          .order('state_name');

      if (!mounted) return;

      setState(() {
        states = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.failedToLoadStates),
        ),
      );
    }
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final updatedBuyerData = {
      ...widget.buyerData,
      "delivery_address": {
        "full_address": _addressController.text.trim(),
        "state_id": selectedStateId,
        "state_name": selectedStateName,
        "city": _cityController.text.trim(),
        "pincode": _pincodeController.text.trim(),
      },
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhoneOtpScreen(
          farmerData: updatedBuyerData,
          isLogin: false,
          role: 'buyer',
        ),
      ),
    );
  }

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
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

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
                  title: Text(t.deliveryAddress),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.language),
                      onPressed: _showLanguageSheet,
                    ),
                  ],
                ),
                body: loading
                    ? const Center(child: CircularProgressIndicator())
                    : Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: ListView(
                            children: [
                              TextFormField(
                                controller: _addressController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: t.fullAddress,
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? t.required : null,
                              ),
                              const SizedBox(height: 16),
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
                                onChanged: (value) {
                                  final s = states.firstWhere(
                                      (e) => e['state_id'] == value);
                                  setState(() {
                                    selectedStateId = s['state_id'];
                                    selectedStateName = s['state_name'];
                                  });
                                },
                                validator: (v) => v == null ? t.selectState : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _cityController,
                                decoration: InputDecoration(
                                  labelText: t.city,
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? t.required : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _pincodeController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: t.pincode,
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    !pincodeRegex.hasMatch(v ?? '')
                                        ? t.invalidPincode
                                        : null,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () => _submit(context),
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