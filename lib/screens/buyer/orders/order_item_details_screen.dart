import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'track_order_screen.dart';

class OrderItemDetailsScreen extends StatefulWidget {
  final String orderItemId;

  const OrderItemDetailsScreen({
    super.key,
    required this.orderItemId,
  });

  @override
  State<OrderItemDetailsScreen> createState() =>
      _OrderItemDetailsScreenState();
}

class _OrderItemDetailsScreenState extends State<OrderItemDetailsScreen> {
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? _item;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchItem();
  }

  Future<void> _fetchItem() async {
    try {
      final res = await _supabase.from('order_items').select('''
        status,
        quantity,
        unit,
        total_price,
        listings (
          image_urls,
          waste_items ( waste_name ),
          farmers ( first_name, last_name )
        )
      ''').eq('id', widget.orderItemId).single();

      if (!mounted) return;

      setState(() {
        _item = res;
        _loading = false;
      });
    } catch (e) {
      debugPrint("ORDER ITEM DETAILS ERROR: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_item == null) {
      return const Scaffold(
        body: Center(child: Text("Item not found")),
      );
    }

    final listing = _item!['listings'];
    final farmer = listing['farmers'];
    final images = listing['image_urls'] ?? [];
    final imageUrl = images.isNotEmpty ? images.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Item Details"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      /// MAIN CONTENT
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- ITEM HEADER ----------
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _itemImage(imageUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing['waste_items']['waste_name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _statusBadge(_item!['status']),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ---------- ITEM INFO ----------
            _infoCard(
              title: "Item Information",
              children: [
                _infoRow(
                  "Quantity",
                  "${_item!['quantity']} ${_item!['unit']}",
                ),
                _infoRow(
                  "Item Total",
                  "₹${_item!['total_price']}",
                  isBold: true,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ---------- FARMER INFO ----------
            _infoCard(
              title: "Farmer Details",
              children: [
                _infoRow(
                  "Name",
                  "${farmer['first_name']} ${farmer['last_name']}",
                ),
              ],
            ),
          ],
        ),
      ),

      /// BOTTOM ACTION
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TrackOrderScreen(
                  orderItemId: widget.orderItemId,
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Track Item",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget _itemImage(String? imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: imageUrl != null
          ? Image.network(
              imageUrl,
              width: 88,
              height: 88,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imageFallback(),
            )
          : _imageFallback(),
    );
  }

  Widget _imageFallback() {
    return Container(
      width: 88,
      height: 88,
      color: Colors.grey.shade200,
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'shipped':
        return Colors.blue;
      case 'confirmed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
