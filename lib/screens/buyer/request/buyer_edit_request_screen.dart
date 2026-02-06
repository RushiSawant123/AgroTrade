import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerEditRequestScreen extends StatefulWidget {
  final Map<String, dynamic> request;

  const BuyerEditRequestScreen({super.key, required this.request});

  @override
  State<BuyerEditRequestScreen> createState() =>
      _BuyerEditRequestScreenState();
}

class _BuyerEditRequestScreenState extends State<BuyerEditRequestScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController crop;
  late TextEditingController waste;
  late TextEditingController city;
  late TextEditingController qty;

  String? selectedState;
  List<String> states = [];

  late String unit;
  bool loading = false;
  bool stateLoading = true;

  @override
  void initState() {
    super.initState();

    crop = TextEditingController(text: widget.request['crop_name']);
    waste = TextEditingController(text: widget.request['waste_name']);
    city = TextEditingController(text: widget.request['city']);
    qty =
        TextEditingController(text: widget.request['quantity'].toString());

    selectedState = widget.request['state'];
    unit = "kg"; // force kg only

    _fetchStates();
  }

  Future<void> _fetchStates() async {
    try {
      final res = await supabase
          .from('states')
          .select('state_name')
          .order('state_name');

      states = res
          .map<String>((e) => e['state_name'] as String)
          .toList();
    } catch (_) {
      states = [];
    } finally {
      if (mounted) {
        setState(() => stateLoading = false);
      }
    }
  }

  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    await supabase.from('buyer_waste_requirements').update({
      'crop_name': crop.text.trim(),
      'waste_name': waste.text.trim(),
      'city': city.text.trim(),
      'state': selectedState,
      'quantity': double.parse(qty.text),
      'unit': unit,
    }).eq('id', widget.request['id']);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Request")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input(crop, "Crop Name"),
              _input(waste, "Waste Name"),

              /// STATE DROPDOWN (FROM DB)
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
                      onChanged: (v) =>
                          setState(() => selectedState = v),
                      validator: (v) => v == null ? "Required" : null,
                    ),

              const SizedBox(height: 16),

              /// CITY (TEXT — SAFE UNTIL CITY TABLE EXISTS)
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
                onPressed: loading ? null : _update,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Update"),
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
