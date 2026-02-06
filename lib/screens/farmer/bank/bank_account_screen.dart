import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BankAccountScreen extends StatefulWidget {
  const BankAccountScreen({super.key});

  @override
  State<BankAccountScreen> createState() => _BankAccountScreenState();
}

class _BankAccountScreenState extends State<BankAccountScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final _holderController = TextEditingController();
  final _bankController = TextEditingController();
  final _accountController = TextEditingController();
  final _ifscController = TextEditingController();

  bool loading = true;
  bool isEditing = false;

  String? farmerId;
  Map<String, dynamic>? savedBank;

  @override
  void initState() {
    super.initState();
    _loadBankDetails();
  }

  // ---------------- LOAD DATA ----------------
  Future<void> _loadBankDetails() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final farmer = await supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', uid)
        .single();

    farmerId = farmer['id'];

    final bank = await supabase
        .from('farmer_bank_accounts')
        .select()
        .eq('farmer_id', farmerId!)
        .maybeSingle();

    if (bank != null) {
      savedBank = bank;
    }

    setState(() => loading = false);
  }

  // ---------------- SAVE / UPDATE ----------------
  Future<void> _saveBankDetails() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'farmer_id': farmerId,
      'account_holder_name': _holderController.text.trim(),
      'bank_name': _bankController.text.trim(),
      'account_number': _accountController.text.trim(),
      'ifsc_code': _ifscController.text.trim(),
    };

    if (savedBank == null) {
      await supabase.from('farmer_bank_accounts').insert(data);
    } else {
      await supabase
          .from('farmer_bank_accounts')
          .update(data)
          .eq('farmer_id', farmerId!);
    }

    _clearForm();
    await _loadBankDetails();
    setState(() => isEditing = false);
  }

  void _clearForm() {
    _holderController.clear();
    _bankController.clear();
    _accountController.clear();
    _ifscController.clear();
  }

  void _startEdit() {
    _holderController.text = savedBank!['account_holder_name'];
    _bankController.text = savedBank!['bank_name'];
    _accountController.text = savedBank!['account_number'];
    _ifscController.text = savedBank!['ifsc_code'];

    setState(() => isEditing = true);
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Bank Account")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: savedBank != null && !isEditing
            ? _savedView()
            : _formView(),
      ),
    );
  }

  // ---------------- SAVED VIEW ----------------
  Widget _savedView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row("Account Holder", savedBank!['account_holder_name']),
        _row("Bank Name", savedBank!['bank_name']),
        _row(
          "Account Number",
          "XXXX${savedBank!['account_number'].toString().substring(
                savedBank!['account_number'].length - 4,
              )}",
        ),
        _row("IFSC", savedBank!['ifsc_code']),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _startEdit,
            child: const Text("Edit Details"),
          ),
        ),
      ],
    );
  }

  // ---------------- FORM VIEW ----------------
  Widget _formView() {
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          _field(
            _holderController,
            "Account Holder Name",
            (v) => v == null || v.isEmpty ? "Required" : null,
          ),
          _field(
            _bankController,
            "Bank Name",
            (v) => v == null || v.isEmpty ? "Required" : null,
          ),
          _field(
            _accountController,
            "Account Number",
            (v) {
              if (v == null || v.isEmpty) return "Required";
              if (v.length < 9) return "Invalid account number";
              return null;
            },
            keyboard: TextInputType.number,
          ),
          _field(
            _ifscController,
            "IFSC Code",
            (v) {
              if (v == null || v.isEmpty) return "Required";
              if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(v)) {
                return "Invalid IFSC";
              }
              return null;
            },
            caps: true,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saveBankDetails,
            child: const Text("Save Bank Details"),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    TextInputType keyboard = TextInputType.text,
    bool caps = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        textCapitalization:
            caps ? TextCapitalization.characters : TextCapitalization.none,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
