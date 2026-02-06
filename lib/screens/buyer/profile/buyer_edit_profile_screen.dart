import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerEditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> profile;

  const BuyerEditProfileScreen({super.key, required this.profile});

  @override
  State<BuyerEditProfileScreen> createState() =>
      _BuyerEditProfileScreenState();
}

class _BuyerEditProfileScreenState extends State<BuyerEditProfileScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  String buyerType = "Individual";

  bool saving = false;

  @override
  void initState() {
    super.initState();
    firstNameController =
        TextEditingController(text: widget.profile['first_name']);
    lastNameController =
        TextEditingController(text: widget.profile['last_name']);
    buyerType = widget.profile['buyer_type'];
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);

    try {
      await supabase.from('buyers').update({
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'buyer_type': buyerType,
      }).eq('id', widget.profile['id']);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed")),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input(firstNameController, "First Name"),
              const SizedBox(height: 16),
              _input(lastNameController, "Last Name"),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: buyerType,
                decoration: const InputDecoration(
                  labelText: "Buyer Type",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: "Individual", child: Text("Individual")),
                  DropdownMenuItem(
                      value: "Company", child: Text("Company")),
                  DropdownMenuItem(
                      value: "Startup", child: Text("Startup")),
                ],
                onChanged: (v) => setState(() => buyerType = v!),
              ),

              const SizedBox(height: 32),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: saving ? null : _save,
                  child: saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Changes"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String label) {
    return TextFormField(
      controller: c,
      decoration:
          InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (v) => v == null || v.isEmpty ? "Required" : null,
    );
  }
}
