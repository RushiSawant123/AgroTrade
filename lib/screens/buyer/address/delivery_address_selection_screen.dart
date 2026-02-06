import 'package:flutter/material.dart';
import 'buyer_address_service.dart';
import 'add_buyer_address_screen.dart';

class DeliveryAddressSelectionScreen extends StatefulWidget {
  const DeliveryAddressSelectionScreen({super.key});

  @override
  State<DeliveryAddressSelectionScreen> createState() =>
      _DeliveryAddressSelectionScreenState();
}

class _DeliveryAddressSelectionScreenState
    extends State<DeliveryAddressSelectionScreen> {
  final service = BuyerAddressService();
  bool loading = true;
  List<Map<String, dynamic>> addresses = [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() => loading = true);
    addresses = await service.getAddresses();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select delivery location")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: addresses.length,
                    itemBuilder: (_, i) {
                      final a = addresses[i];
                      return ListTile(
                        title: Text(a['full_address']),
                        subtitle:
                            Text("${a['city']} - ${a['pincode']}"),
                        onTap: () {
                          Navigator.pop(context, true);
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final added = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const AddBuyerAddressScreen(),
                          ),
                        );

                        if (added == true) {
                          _loadAddresses();
                        }
                      },
                      child: const Text("Add new address"),
                    ),
                  ),
                )
              ],
            ),
    );
  }
}
