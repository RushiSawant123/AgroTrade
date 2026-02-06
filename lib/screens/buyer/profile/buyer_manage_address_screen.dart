import 'package:flutter/material.dart';
import '../address/buyer_address_service.dart';
import '../address/add_buyer_address_screen.dart';

class BuyerManageAddressScreen extends StatefulWidget {
  const BuyerManageAddressScreen({super.key});

  @override
  State<BuyerManageAddressScreen> createState() =>
      _BuyerManageAddressScreenState();
}

class _BuyerManageAddressScreenState
    extends State<BuyerManageAddressScreen> {
  final BuyerAddressService service = BuyerAddressService();

  bool loading = true;
  bool selectionMode = false;

  List<Map<String, dynamic>> addresses = [];
  final Set<String> selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final data = await service.getAddresses();
    if (!mounted) return;
    setState(() {
      addresses = data;
      loading = false;
      selectionMode = false;
      selectedIds.clear();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (selectedIds.contains(id)) {
        selectedIds.remove(id);
      } else {
        selectedIds.add(id);
      }
      selectionMode = selectedIds.isNotEmpty;
    });
  }

  Future<void> _deleteSelected() async {
    if (selectedIds.isEmpty) return;

    await service.deleteAddresses(selectedIds.toList());
    _loadAddresses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          selectionMode
              ? "${selectedIds.length} selected"
              : "Manage Addresses",
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (selectionMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelected,
            ),
        ],
      ),
      backgroundColor: const Color(0xFFF7FFF8),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : addresses.isEmpty
              ? const Center(child: Text("No address found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: addresses.length,
                  itemBuilder: (_, i) {
                    final addr = addresses[i];
                    final id = addr['id'] as String;
                    final selected = selectedIds.contains(id);

                    return GestureDetector(
                      onLongPress: () => _toggleSelection(id),
                      onTap: selectionMode
                          ? () => _toggleSelection(id)
                          : null,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.green.withOpacity(0.15)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: Colors.green),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    addr['full_address'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${addr['city']} - ${addr['pincode']}",
                                    style: const TextStyle(
                                        color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            if (selectionMode)
                              Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: Colors.green,
                              )
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddBuyerAddressScreen(),
            ),
          );
          if (added == true) {
            _loadAddresses();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
