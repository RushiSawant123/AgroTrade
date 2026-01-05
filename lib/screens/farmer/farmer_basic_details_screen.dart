import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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

  int _calculateAge(DateTime dob) {
    final today = DateTime.now();
    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  void _submit() {
    if (!_formKey.currentState!.validate() ||
        _selectedDay == null ||
        _selectedMonth == null ||
        _selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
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
        const SnackBar(
          content: Text("Age must be between 18 and 75 years"),
        ),
      );
      return;
    }

    // ✅ BASIC FARMER DATA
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
          farmerBasicData: farmerBasicData, // ✅ CORRECT PARAM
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Farmer Registration"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                "Basic Details",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // FIRST NAME
              TextFormField(
                controller: _firstNameController,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: "First Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "First name is required";
                  }
                  if (value.trim().length < 2) {
                    return "Minimum 2 characters required";
                  }
                  if (!_nameRegex.hasMatch(value)) {
                    return "Only alphabets allowed";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // LAST NAME
              TextFormField(
                controller: _lastNameController,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: "Last Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Last name is required";
                  }
                  if (value.trim().length < 2) {
                    return "Minimum 2 characters required";
                  }
                  if (!_nameRegex.hasMatch(value)) {
                    return "Only alphabets allowed";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // DOB
              const Text(
                "Date of Birth",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Day",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedDay,
                      items: _days
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d.toString()),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedDay = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Month",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedMonth,
                      items: _months
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m.toString()),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedMonth = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Year",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedYear,
                      items: _years
                          .map((y) => DropdownMenuItem(
                                value: y,
                                child: Text(y.toString()),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedYear = v),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text("Next"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
