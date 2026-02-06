import 'package:flutter/material.dart';
import 'buyer_address_service.dart';

class AddBuyerAddressScreen extends StatefulWidget {
  const AddBuyerAddressScreen({super.key});

  @override
  State<AddBuyerAddressScreen> createState() => _AddBuyerAddressScreenState();
}

class _AddBuyerAddressScreenState extends State<AddBuyerAddressScreen> {
  final service = BuyerAddressService();

  final fullAddressController = TextEditingController();
  final cityController = TextEditingController();
  final pincodeController = TextEditingController();

  bool loading = false;

  Future<void> _saveAddress() async {
    if (fullAddressController.text.isEmpty ||
        cityController.text.isEmpty ||
        pincodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }
    

    setState(() => loading = true);

    await service.addAddress(
      fullAddress: fullAddressController.text,
      city: cityController.text,
      pincode: pincodeController.text,
      stateId: 27,
      stateName: "Maharashtra",
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add delivery address")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: fullAddressController,
              decoration: const InputDecoration(
                labelText: "Full address",
                hintText: "House no, street, area",
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cityController,
              decoration: const InputDecoration(labelText: "City"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pincodeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Pincode"),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: loading ? null : _saveAddress,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save address"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
