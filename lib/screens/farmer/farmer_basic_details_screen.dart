import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../localization/app_language.dart';
import 'farmer_farm_address_screen.dart';

class FarmerBasicDetailsScreen extends StatefulWidget {
  const FarmerBasicDetailsScreen({super.key});

  @override
  State<FarmerBasicDetailsScreen> createState() =>
      _FarmerBasicDetailsScreenState();
}

class _FarmerBasicDetailsScreenState extends State<FarmerBasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  final RegExp _nameRegex = RegExp(r'^[A-Za-z ]+$');

  int? _selectedDay;
  int? _selectedMonth;
  int? _selectedYear;

  final List<int> _days = List.generate(31, (i) => i + 1);
  final List<int> _months = List.generate(12, (i) => i + 1);
  final List<int> _years =
      List.generate(76, (i) => DateTime.now().year - 18 - i);

  @override
  void initState() {
    super.initState();
    // ✅ Load cached language
    AppLanguage.loadLanguage();
  }

  int _calculateAge(DateTime dob) {
    final today = DateTime.now();
    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  void _submit(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate() ||
        _selectedDay == null ||
        _selectedMonth == null ||
        _selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.completeAllFields)),
      );
      return;
    }

    final dob = DateTime(
      _selectedYear!,
      _selectedMonth!,
      _selectedDay!,
    );

    final age = _calculateAge(dob);

    if (age < 18 || age > 75) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.ageRangeError)),
      );
      return;
    }

    final farmerBasicData = {
      "firstName": _firstNameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "dob": DateFormat('yyyy-MM-dd').format(dob),
      "age": age,
      "role": "farmer",
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FarmerFarmAddressScreen(
          farmerBasicData: farmerBasicData,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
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
                  title: Text(t.farmerRegistration),
                  centerTitle: true,
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        Text(
                          t.basicDetails,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _firstNameController,
                          maxLength: 50,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: t.firstName,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return t.firstNameRequired;
                            }
                            if (value.trim().length < 2) {
                              return t.minTwoChars;
                            }
                            if (!_nameRegex.hasMatch(value)) {
                              return t.onlyAlphabets;
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _lastNameController,
                          maxLength: 50,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: t.lastName,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return t.lastNameRequired;
                            }
                            if (value.trim().length < 2) {
                              return t.minTwoChars;
                            }
                            if (!_nameRegex.hasMatch(value)) {
                              return t.onlyAlphabets;
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        Text(
                          t.dateOfBirth,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                decoration: InputDecoration(
                                  labelText: t.day,
                                  border: const OutlineInputBorder(),
                                ),
                                initialValue: _selectedDay,
                                items: _days
                                    .map((d) => DropdownMenuItem(
                                          value: d,
                                          child: Text(d.toString()),
                                        ))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedDay = v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                decoration: InputDecoration(
                                  labelText: t.month,
                                  border: const OutlineInputBorder(),
                                ),
                                initialValue: _selectedMonth,
                                items: _months
                                    .map((m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(m.toString()),
                                        ))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedMonth = v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                decoration: InputDecoration(
                                  labelText: t.year,
                                  border: const OutlineInputBorder(),
                                ),
                                initialValue: _selectedYear,
                                items: _years
                                    .map((y) => DropdownMenuItem(
                                          value: y,
                                          child: Text(y.toString()),
                                        ))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedYear = v),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _submit(context),
                            child: Text(t.next),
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
