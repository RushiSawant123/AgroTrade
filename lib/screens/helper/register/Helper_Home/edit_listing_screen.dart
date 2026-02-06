import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';

class EditListingScreen extends StatefulWidget {
  final Map<String, dynamic> listing;

  const EditListingScreen({
    super.key,
    required this.listing,
  });

  @override
  State<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends State<EditListingScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController originalWeightCtrl;
  late TextEditingController availableWeightCtrl;
  late TextEditingController priceCtrl;

  bool loading = false;
  double totalValue = 0;

  @override
  void initState() {
    super.initState();

    originalWeightCtrl = TextEditingController(
      text: widget.listing['weight'].toString(),
    );

    availableWeightCtrl = TextEditingController(
      text: widget.listing['available_weight']?.toString() ??
          widget.listing['weight'].toString(),
    );

    priceCtrl = TextEditingController(
      text: widget.listing['price_per_kg'].toString(),
    );

    _syncAvailableWithOriginal();
    _calculateTotal();

    originalWeightCtrl.addListener(_syncAvailableWithOriginal);
    priceCtrl.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    originalWeightCtrl.dispose();
    availableWeightCtrl.dispose();
    priceCtrl.dispose();
    super.dispose();
  }

  void _syncAvailableWithOriginal() {
    final original = double.tryParse(originalWeightCtrl.text);

    if (original != null && original > 0) {
      availableWeightCtrl.text = original.toString();
    }

    _calculateTotal();
  }

  void _calculateTotal() {
    final weight = double.tryParse(availableWeightCtrl.text);
    final price = double.tryParse(priceCtrl.text);

    setState(() {
      totalValue =
          (weight != null && price != null) ? weight * price : 0;
    });
  }

  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;

    final double newOriginalWeight =
        double.parse(originalWeightCtrl.text);
    final double newAvailableWeight =
        double.parse(availableWeightCtrl.text);
    final double newPrice = double.parse(priceCtrl.text);

    setState(() => loading = true);

    try {
      await supabase.from('listings').update({
        'weight': newOriginalWeight,
        'available_weight': newAvailableWeight,
        'price_per_kg': newPrice,
        'status': 'active',
      }).eq('id', widget.listing['id']);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List images = widget.listing['image_urls'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Listing"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ================= IMAGES =================
            if (images.isNotEmpty)
              SizedBox(
                height: 180,
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (_, i) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        images[i],
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 16),

            // ================= NAMES =================
            Text(
              widget.listing['waste_item_name'] ?? '—',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "${widget.listing['waste_type_name']} • ${widget.listing['waste_source_name']}",
              style: const TextStyle(color: Colors.grey),
            ),

            const Divider(height: 32),

            // ================= ORIGINAL WEIGHT (EDITABLE) =================
            TextFormField(
              controller: originalWeightCtrl,
              decoration: const InputDecoration(
                labelText: "Original Quantity (kg)",
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^\d+\.?\d{0,2}'),
                ),
              ],
              validator: (v) {
                final value = double.tryParse(v ?? '');
                if (value == null) return "Invalid quantity";
                if (value <= 0) return "Quantity must be greater than 0";
                return null;
              },
            ),

            const SizedBox(height: 20),

            // ================= AVAILABLE WEIGHT (READ-ONLY) =================
            TextFormField(
              controller: availableWeightCtrl,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Available Quantity (kg)",
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),

            const SizedBox(height: 20),

            // ================= PRICE =================
            TextFormField(
              controller: priceCtrl,
              decoration: const InputDecoration(
                labelText: "Price per kg (₹)",
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^\d+\.?\d{0,2}'),
                ),
              ],
              validator: (v) {
                final value = double.tryParse(v ?? '');
                if (value == null) return "Invalid price";
                if (value <= 0) return "Price must be greater than 0";
                return null;
              },
            ),

            const SizedBox(height: 24),

            // ================= TOTAL VALUE =================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Value",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "₹${totalValue.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: loading ? null : _update,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save Changes"),
            ),

            const SizedBox(height: 12),

            // ================= WARNING =================
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: const Text(
                "Images and crop type cannot be edited once listed.",
                style: TextStyle(color: Colors.orange),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
