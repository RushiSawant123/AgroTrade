import 'package:flutter/material.dart';
import '../../address/buyer_address_service.dart';
import '../../address/add_buyer_address_screen.dart';

class DeliveryAddressSheet extends StatefulWidget {
  final VoidCallback onAddressSelected;

  const DeliveryAddressSheet({
    super.key,
    required this.onAddressSelected,
  });

  @override
  State<DeliveryAddressSheet> createState() => _DeliveryAddressSheetState();
}

class _DeliveryAddressSheetState extends State<DeliveryAddressSheet> {
  final BuyerAddressService _service = BuyerAddressService();

  bool _loading = true;
  List<Map<String, dynamic>> _addresses = [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final data = await _service.getAddresses();
    if (!mounted) return;

    setState(() {
      _addresses = data;
      _loading = false;
    });
  }

  Future<void> _selectAddress(String addressId) async {
    await _service.setSelectedAddress(addressId);
    widget.onAddressSelected();
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Select delivery address",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (_loading)
              const CircularProgressIndicator()
            else if (_addresses.isEmpty)
              const Text("No address found")
            else
              ..._addresses.map(
                (addr) => ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(addr['full_address']),
                  subtitle:
                      Text("${addr['city']} - ${addr['pincode']}"),
                  onTap: () => _selectAddress(addr['id']),
                ),
              ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.add),
              title: const Text("Add new address"),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddBuyerAddressScreen(),
                  ),
                );
                _loadAddresses();
              },
            ),
          ],
        ),
      ),
    );
  }
}
