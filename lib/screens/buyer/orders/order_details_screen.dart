import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/date_time_formatter.dart';
import '../../../services/invoice_service.dart';
import 'order_item_details_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'order_cancelled_screen.dart';



enum InvoiceDownloadState { idle, downloading, completed }

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? _order;
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  bool _cancelling = false;
  final InvoiceDownloadState _invoiceState = InvoiceDownloadState.idle;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  Future<void> _fetchOrderDetails() async {
    try {
      final order = await _supabase
          .from('orders')
          .select()
          .eq('id', widget.orderId)
          .single();

      final items = await _supabase.from('order_items').select('''
        id,
        status,
        quantity,
        unit,
        price_per_unit,
        total_price,
        listings (
          id,
          available_weight,
          image_urls,
          waste_items ( waste_name )
        )
      ''').eq('order_id', widget.orderId);

      if (!mounted) return;

      setState(() {
        _order = order;
        _items = List<Map<String, dynamic>>.from(items);
        _loading = false;
      });
    } catch (e) {
      debugPrint("ORDER DETAILS ERROR: $e");
      setState(() => _loading = false);
    }
  }

  // -------- ORDER STATUS DERIVATION --------
  String get _overallStatus {
    if (_items.every((i) => i['status'] == 'cancelled')) return 'cancelled';
    if (_items.every((i) => i['status'] == 'delivered')) return 'delivered';
    if (_items.any((i) => i['status'] == 'ofd')) return 'ofd';
    if (_items.any((i) => i['status'] == 'confirmed')) return 'confirmed';
    return 'placed';
  }

  bool get _canCancel =>
      _overallStatus == 'placed' &&
      _items.every((i) => i['status'] == 'placed');

  // ================= CANCEL ORDER =================

Future<void> _confirmCancelOrder() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Cancel Order"),
      content: const Text(
        "Are you sure you want to cancel this order?\n"
        "This action cannot be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("No"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Yes, Cancel"),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    await _cancelOrder();
  }
}

Future<void> _cancelOrder() async {
  if (!_canCancel || _cancelling) return;

  setState(() => _cancelling = true);

  try {
    // ✅ Firebase auth ONLY
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      throw Exception("User not authenticated");
    }

    final response = await Supabase.instance.client.functions.invoke(
  'cancel-order',
  body: {
    'order_id': widget.orderId,
    'firebase_uid': firebaseUser.uid,
  },
);

final data = response.data;

if (data is Map && data['error'] != null) {
  throw Exception(data['error']);
}


    // ✅ Refresh UI
    await _fetchOrderDetails();

    if (mounted) {
      Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => OrderCancelledScreen(orderId: widget.orderId),
  ),
);

    }
  } catch (e) {
    debugPrint("❌ CANCEL ORDER ERROR: $e");

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to cancel order")),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _cancelling = false);
    }
  }
}



  

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_order == null) {
      return const Scaffold(
        body: Center(child: Text("Order not found")),
      );
    }

    final id = _order!['id'].toString();
    final shortId = id.length > 8 ? id.substring(0, 8) : id;

    return Scaffold(
      appBar: AppBar(
        title: Text("Order #$shortId"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, true),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
            children: [
              if (_overallStatus == 'delivered' ||
                  _overallStatus == 'cancelled')
                _finalStatusBanner(),

              _statusHeader(_overallStatus),
              const SizedBox(height: 20),

              const Text(
                "Items in order",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              ..._items.map(_orderItemTile),

              const Divider(height: 32),
              _billSummary(),
              const SizedBox(height: 12),
              _downloadInvoiceButton(),
              const Divider(height: 32),
              _orderDetailsSection(),
            ],
          ),

          if (_canCancel)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10)
                  ],
                ),
                child: OutlinedButton(
                  onPressed: _cancelling ? null : _confirmCancelOrder,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  child: _cancelling
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : const Text("Cancel Order"),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget _orderItemTile(Map<String, dynamic> item) {
    final listing = item['listings'];
    final wasteItem = listing?['waste_items'];
    final images = listing?['image_urls'] ?? [];
    final imageUrl = images.isNotEmpty ? images.first : null;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                OrderItemDetailsScreen(orderItemId: item['id']),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageUrl != null
                  ? Image.network(imageUrl,
                      width: 56, height: 56, fit: BoxFit.cover)
                  : _imageFallback(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wasteItem?['waste_name'] ?? 'Waste Item',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${item['quantity']} ${item['unit']} × ₹${item['price_per_unit']}",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text("₹${item['total_price']}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  item['status'].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _statusColor(item['status']),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _downloadInvoiceButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.download),
      label: const Text("Download Invoice"),
      onPressed: _downloadInvoice,
    );
  }

  Future<void> _downloadInvoice() async {
    if (_order == null) return;
    try {
      final file = await InvoiceService.generateInvoice(
        orderId: _order!['id'],
        buyerName: 'Buyer',
        buyerPhone: '',
        address: '',
        orderDate: DateTime.parse(_order!['created_at']),
        items: _items,
        totalAmount: (_order!['total_amount'] as num).toDouble(),
      );
      await InvoiceService.openFile(file);
    } catch (_) {}
  }

  Widget _billSummary() {
    final total = _order!['total_amount'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Bill Summary",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _billRow("Total Bill", "₹$total", isBold: true),
      ],
    );
  }

  Widget _billRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value,
            style: TextStyle(fontWeight: isBold ? FontWeight.bold : null)),
      ],
    );
  }

  Widget _orderDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Order Details",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _detailRow("Order ID", _order!['id']),
        _detailRow(
          "Order Placed at",
          DateTimeFormatter.format(
            DateTime.parse(_order!['created_at']),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        Text(value),
      ],
    );
  }

  Widget _imageFallback() => Container(
        width: 56,
        height: 56,
        color: Colors.grey.shade200,
        child: const Icon(Icons.image_not_supported),
      );

  Widget _statusHeader(String status) {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.green),
        const SizedBox(width: 8),
        Text(_statusText(status),
            style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _finalStatusBanner() {
    final isDelivered = _overallStatus == 'delivered';
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDelivered ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _overallStatus.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDelivered ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'ofd':
        return Colors.blue;
      case 'confirmed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'confirmed':
        return 'Order confirmed';
      case 'ofd':
        return 'Out for delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Order placed';
    }
  }
}
  