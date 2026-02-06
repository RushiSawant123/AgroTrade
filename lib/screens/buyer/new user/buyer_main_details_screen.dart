import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../localization/app_language.dart';
import 'buyer_delivery_address_screen.dart';

class BuyerMainDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> buyerBasicData;

  const BuyerMainDetailsScreen({
    super.key,
    required this.buyerBasicData,
  });

  @override
  State<BuyerMainDetailsScreen> createState() =>
      _BuyerMainDetailsScreenState();
}

class _BuyerMainDetailsScreenState extends State<BuyerMainDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  String? buyerType;

  final _companyNameController = TextEditingController();
  final _gstinController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _companyPincodeController = TextEditingController();

  final RegExp gstinRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
  );
  final RegExp pincodeRegex = RegExp(r'^[0-9]{6}$');

  bool get isCompany =>
      buyerType == "Company" || buyerType == "Startup";

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final fullBuyerData = {
      ...widget.buyerBasicData,
      "buyer_type": buyerType,
      "company_details": isCompany
          ? {
              "company_name": _companyNameController.text.trim(),
              "gstin": _gstinController.text.trim(),
              "company_address":
                  _companyAddressController.text.trim(),
              "company_pincode":
                  _companyPincodeController.text.trim(),
            }
          : null,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuyerDeliveryAddressScreen(
          buyerData: fullBuyerData,
        ),
      ),
    );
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
                  title: Text(t.buyer),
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
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: t.buyerType,
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: "Individual",
                              child: Text(t.individual),
                            ),
                            DropdownMenuItem(
                              value: "Company",
                              child: Text(t.company),
                            ),
                            DropdownMenuItem(
                              value: "Startup",
                              child: Text(t.startup),
                            ),
                          ],
                          onChanged: (v) => setState(() => buyerType = v),
                          validator: (v) =>
                              v == null ? t.selectBuyerType : null,
                        ),

                        const SizedBox(height: 20),

                        if (isCompany) ...[
                          Text(
                            t.companyDetails,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _companyNameController,
                            decoration: InputDecoration(
                              labelText: t.companyName,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty
                                    ? t.required
                                    : null,
                          ),

                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _gstinController,
                            decoration: InputDecoration(
                              labelText: t.gstin,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (!gstinRegex.hasMatch(v ?? "")) {
                                return t.invalidGstin;
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _companyAddressController,
                            decoration: InputDecoration(
                              labelText: t.companyAddress,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty
                                    ? t.addressRequired
                                    : null,
                          ),

                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _companyPincodeController,
                            decoration: InputDecoration(
                              labelText: t.companyPincode,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                !pincodeRegex.hasMatch(v ?? "")
                                    ? t.invalidPincode
                                    : null,
                          ),
                        ],

                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: _submit,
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
}
