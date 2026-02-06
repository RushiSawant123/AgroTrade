import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerAddRequestScreen extends StatefulWidget {
  const BuyerAddRequestScreen({super.key});

  @override
  State<BuyerAddRequestScreen> createState() =>
      _BuyerAddRequestScreenState();
}

class _BuyerAddRequestScreenState extends State<BuyerAddRequestScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final crop = TextEditingController();
  final waste = TextEditingController();
  final city = TextEditingController();
  final qty = TextEditingController();

  String? selectedState;
  List<String> states = [];

  String unit = "kg";
  bool loading = false;
  bool stateLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStates();
  }

  Future<void> _fetchStates() async {
    try {
      final res = await supabase
          .from('states')
          .select('state_name')
          .order('state_name');

      states = res.map<String>((e) => e['state_name'] as String).toList();
    } catch (_) {
      states = [];
    } finally {
      if (mounted) {
        setState(() => stateLoading = false);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final buyer = await supabase
        .from('buyers')
        .select('id')
        .eq('firebase_uid', uid)
        .single();

    await supabase.from('buyer_waste_requirements').insert({
      'buyer_id': buyer['id'],
      'crop_name': crop.text.trim(),
      'waste_name': waste.text.trim(),
      'city': city.text.trim(),
      'state': selectedState,
      'quantity': double.parse(qty.text),
      'unit': unit,
    });

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Request")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input(crop, "Crop Name"),
              _input(waste, "Waste Name"),

              /// STATE FROM DB
              stateLoading
                  ? const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: LinearProgressIndicator(),
                    )
                  : DropdownButtonFormField<String>(
                      initialValue: selectedState,
                      decoration: const InputDecoration(
                        labelText: "State",
                        border: OutlineInputBorder(),
                      ),
                      items: states
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => selectedState = v),
                      validator: (v) => v == null ? "Required" : null,
                    ),

              const SizedBox(height: 16),

              /// CITY (kept as text until city table exists)
              _input(city, "City"),

              _input(qty, "Quantity", number: true),

              /// UNIT (KG ONLY)
              DropdownButtonFormField(
                initialValue: unit,
                items: const [
                  DropdownMenuItem(value: "kg", child: Text("kg")),
                ],
                onChanged: (v) => setState(() => unit = v!),
                decoration: const InputDecoration(
                  labelText: "Unit",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String l, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: number ? TextInputType.number : null,
        decoration: InputDecoration(
          labelText: l,
          border: const OutlineInputBorder(),
        ),
        validator: (v) => v == null || v.isEmpty ? "Required" : null,
      ),
    );
  }
}
