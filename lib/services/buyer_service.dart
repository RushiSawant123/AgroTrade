import 'package:flutter/material.dart';


import '../screens/buyer/new user/buyer_main_details_screen.dart';


class BuyerBasicDetailsScreen extends StatefulWidget {
  const BuyerBasicDetailsScreen({super.key});

  @override
  State<BuyerBasicDetailsScreen> createState() =>
      _BuyerBasicDetailsScreenState();
}

class _BuyerBasicDetailsScreenState
    extends State<BuyerBasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  int? selectedDay;
  int? selectedMonth;
  int? selectedYear;

  int? age;

  final nameRegex = RegExp(r'^[A-Za-z ]+$');

  final days = List.generate(31, (i) => i + 1);
  final months = List.generate(12, (i) => i + 1);
  final years =
      List.generate(80, (i) => DateTime.now().year - i);

  void calculateAge() {
    if (selectedDay != null &&
        selectedMonth != null &&
        selectedYear != null) {
      final dob = DateTime(
        selectedYear!,
        selectedMonth!,
        selectedDay!,
      );

      final today = DateTime.now();
      int calculatedAge = today.year - dob.year;

      if (today.month < dob.month ||
          (today.month == dob.month &&
              today.day < dob.day)) {
        calculatedAge--;
      }

      setState(() {
        age = calculatedAge;
      });
    }
  }

  void submit() {
    if (!_formKey.currentState!.validate()) return;

    if (age == null || age! < 18) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You must be at least 18 years old"),
        ),
      );
      return;
    }

    final buyerBasicData = {
      "first_name": _firstNameController.text.trim(),
      "last_name": _lastNameController.text.trim(),
      "dob":
          "${selectedYear!}-${selectedMonth!}-${selectedDay!}",
      "age": age,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buyer Basic Details"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: "First Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "First name required";
                  }
                  if (!nameRegex.hasMatch(v)) {
                    return "Only alphabets allowed";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: "Last Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Last name required";
                  }
                  if (!nameRegex.hasMatch(v)) {
                    return "Only alphabets allowed";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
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
                      items: days
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d.toString()),
                              ))
                          .toList(),
                      onChanged: (v) {
                        selectedDay = v;
                        calculateAge();
                      },
                      validator: (v) =>
                          v == null ? "Required" : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Month",
                        border: OutlineInputBorder(),
                      ),
                      items: months
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m.toString()),
                              ))
                          .toList(),
                      onChanged: (v) {
                        selectedMonth = v;
                        calculateAge();
                      },
                      validator: (v) =>
                          v == null ? "Required" : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Year",
                        border: OutlineInputBorder(),
                      ),
                      items: years
                          .map((y) => DropdownMenuItem(
                                value: y,
                                child: Text(y.toString()),
                              ))
                          .toList(),
                      onChanged: (v) {
                        selectedYear = v;
                        calculateAge();
                      },
                      validator: (v) =>
                          v == null ? "Required" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (age != null)
                Text(
                  age! >= 18
                      ? "Age: $age"
                      : "Age: $age (Under 18 ❌)",
                  style: TextStyle(
                    color:
                        age! >= 18 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: submit,
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
