import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FarmerInformationScreen extends StatefulWidget {
  const FarmerInformationScreen({super.key});

  @override
  State<FarmerInformationScreen> createState() =>
      _FarmerInformationScreenState();
}

class _FarmerInformationScreenState extends State<FarmerInformationScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  bool loading = true;
  bool saving = false;

  String? farmerId;

  // DOB values
  int selectedDay = 1;
  int selectedMonth = 1;
  int selectedYear = DateTime.now().year;

  // ---------------- LOAD FARMER DATA ----------------
  Future<void> _loadFarmerInfo() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final farmer = await supabase
          .from('farmers')
          .select()
          .eq('firebase_uid', uid)
          .single();

      farmerId = farmer['id'];

      firstNameController.text = farmer['first_name'] ?? '';
      lastNameController.text = farmer['last_name'] ?? '';

      if (farmer['dob'] != null) {
        final parts = farmer['dob'].toString().split('-');
        selectedYear = int.parse(parts[0]);
        selectedMonth = int.parse(parts[1]);
        selectedDay = int.parse(parts[2]);

        _calculateAndSetAge();
      }
    } catch (_) {
      _showSnack("Failed to load profile ❌");
    } finally {
      setState(() => loading = false);
    }
  }

  // ---------------- AGE CALCULATION ----------------
  void _calculateAndSetAge() {
    final dob = DateTime(selectedYear, selectedMonth, selectedDay);
    final today = DateTime.now();

    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }

    ageController.text = age.toString();
  }

  // ---------------- SAVE ----------------
  Future<void> _updateFarmerInfo() async {
    if (!_formKey.currentState!.validate()) return;
    if (farmerId == null) return;

    setState(() => saving = true);

    final dob =
        "$selectedYear-${selectedMonth.toString().padLeft(2, '0')}-${selectedDay.toString().padLeft(2, '0')}";

    try {
      await supabase.from('farmers').update({
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'dob': dob,
        'age': int.parse(ageController.text),
      }).eq('id', farmerId!);

      _showSnack("Profile updated successfully ✅");
      if (mounted) Navigator.pop(context);
    } catch (_) {
      _showSnack("Update failed ❌");
    } finally {
      setState(() => saving = false);
    }
  }

  // ---------------- DOB PICKER ----------------
  void _openDobPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SizedBox(
          height: 280,
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    const Text(
                      "Select Date of Birth",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        _calculateAndSetAge();
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: const Text("Done"),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              Expanded(
                child: Row(
                  children: [
                    _picker(
                      List.generate(31, (i) => i + 1),
                      selectedDay,
                      (v) => selectedDay = v,
                    ),
                    _picker(
                      List.generate(12, (i) => i + 1),
                      selectedMonth,
                      (v) => selectedMonth = v,
                    ),
                    _picker(
                      List.generate(80, (i) => DateTime.now().year - i),
                      selectedYear,
                      (v) => selectedYear = v,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _picker(
    List<int> values,
    int selectedValue,
    Function(int) onChanged,
  ) {
    return Expanded(
      child: CupertinoPicker(
        itemExtent: 36,
        scrollController: FixedExtentScrollController(
          initialItem: values.indexOf(selectedValue),
        ),
        onSelectedItemChanged: (index) => onChanged(values[index]),
        children: values.map((v) => Center(child: Text(v.toString()))).toList(),
      ),
    );
  }

  String get dobText => "$selectedDay/$selectedMonth/$selectedYear";

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void initState() {
    super.initState();
    _loadFarmerInfo();
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    ageController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile Information")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _field(firstNameController, "First Name"),
                    const SizedBox(height: 16),

                    _field(lastNameController, "Last Name"),
                    const SizedBox(height: 16),

                    // AGE (READ ONLY)
                    TextFormField(
                      controller: ageController,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: "Age (auto-calculated)",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // DOB
                    InkWell(
                      onTap: _openDobPicker,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: "Date of Birth",
                          border: OutlineInputBorder(),
                        ),
                        child: Text(dobText),
                      ),
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: saving ? null : _updateFarmerInfo,
                        child: saving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text("Save Changes"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
  ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (v) => v == null || v.isEmpty ? "Required" : null,
    );
  }
}
