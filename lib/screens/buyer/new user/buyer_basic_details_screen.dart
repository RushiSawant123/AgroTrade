import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../localization/app_language.dart';
import 'buyer_main_details_screen.dart';

class BuyerBasicDetailsScreen extends StatefulWidget {
  const BuyerBasicDetailsScreen({super.key});

  @override
  State<BuyerBasicDetailsScreen> createState() =>
      _BuyerBasicDetailsScreenState();
}

class _BuyerBasicDetailsScreenState extends State<BuyerBasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController =
      TextEditingController();
  final TextEditingController _lastNameController =
      TextEditingController();

  int? selectedDay;
  int? selectedMonth;
  int? selectedYear;
  int? calculatedAge;

  final RegExp nameRegex = RegExp(r'^[A-Za-z ]+$');

  final List<int> days = List.generate(31, (i) => i + 1);
  final List<int> months = List.generate(12, (i) => i + 1);
  final List<int> years =
      List.generate(80, (i) => DateTime.now().year - i);

  // ---------------- AGE CALC ----------------
  void _calculateAge() {
    if (selectedDay != null &&
        selectedMonth != null &&
        selectedYear != null) {
      final dob = DateTime(
        selectedYear!,
        selectedMonth!,
        selectedDay!,
      );

      final today = DateTime.now();
      int age = today.year - dob.year;

      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }

      setState(() => calculatedAge = age);
    }
  }

  // ---------------- SUBMIT ----------------
  void _submit(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;

    if (calculatedAge == null || calculatedAge! < 18) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.ageRangeError)),
      );
      return;
    }

    final buyerBasicData = {
      "first_name": _firstNameController.text.trim(),
      "last_name": _lastNameController.text.trim(),
      "dob": "$selectedYear-$selectedMonth-$selectedDay",
      "age": calculatedAge,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuyerMainDetailsScreen(
          buyerBasicData: buyerBasicData,
        ),
      ),
    );
  }

  // ---------------- LANGUAGE ----------------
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
                  title: Text(t.basicDetails),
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
                        TextFormField(
                          controller: _firstNameController,
                          decoration: InputDecoration(
                            labelText: t.firstName,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return t.firstNameRequired;
                            }
                            if (!nameRegex.hasMatch(v)) {
                              return t.onlyAlphabets;
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _lastNameController,
                          decoration: InputDecoration(
                            labelText: t.lastName,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return t.lastNameRequired;
                            }
                            if (!nameRegex.hasMatch(v)) {
                              return t.onlyAlphabets;
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        Text(
                          t.dateOfBirth,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: selectedDay,
                                decoration: InputDecoration(
                                  labelText: t.day,
                                  border: const OutlineInputBorder(),
                                ),
                                items: days
                                    .map((d) => DropdownMenuItem(
                                          value: d,
                                          child: Text(d.toString()),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  selectedDay = v;
                                  _calculateAge();
                                },
                                validator: (v) =>
                                    v == null ? t.required : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: selectedMonth,
                                decoration: InputDecoration(
                                  labelText: t.month,
                                  border: const OutlineInputBorder(),
                                ),
                                items: months
                                    .map((m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(m.toString()),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  selectedMonth = v;
                                  _calculateAge();
                                },
                                validator: (v) =>
                                    v == null ? t.required : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: selectedYear,
                                decoration: InputDecoration(
                                  labelText: t.year,
                                  border: const OutlineInputBorder(),
                                ),
                                items: years
                                    .map((y) => DropdownMenuItem(
                                          value: y,
                                          child: Text(y.toString()),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  selectedYear = v;
                                  _calculateAge();
                                },
                                validator: (v) =>
                                    v == null ? t.required : null,
                              ),
                            ),
                          ],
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
