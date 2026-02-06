import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../services/date_time_service.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _loading = true;
  bool _loadingMore = false;

  final List<Map<String, dynamic>> _orders = [];
  final int _limit = 8;
  int _offset = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders(reset: true);
  }

  Future<void> _fetchOrders({bool reset = false}) async {
    try {
      if (reset) {
        _offset = 0;
        _orders.clear();
        _hasMore = true;
        setState(() => _loading = true);
      } else {
        setState(() => _loadingMore = true);
      }

      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        setState(() => _loading = false);
        return;
      }

      final buyerRes = await Supabase.instance.client
          .from('buyers')
          .select('id')
          .eq('firebase_uid', firebaseUser.uid)
          .limit(1);

      if (buyerRes.isEmpty) {
        setState(() => _loading = false);
        return;
      }

      final buyerId = buyerRes.first['id'];

      final data = await Supabase.instance.client
          .from('orders')
          .select('''
            id,
            total_amount,
            status,
            created_at,
            order_items (
              status,
              listings ( image_urls )
            ),
            payments (
              refund_status
            )
          ''')
          .eq('buyer_id', buyerId)
          .order('created_at', ascending: false)
          .range(_offset, _offset + _limit - 1);

      if (data.length < _limit) _hasMore = false;

      setState(() {
        _orders.addAll(List<Map<String, dynamic>>.from(data));
        _offset += _limit;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      debugPrint("❌ ORDER FETCH ERROR: $e");
      setState(() {
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  // ---------------- STATUS HELPERS ----------------

  String _deriveOverallStatus(String orderStatus, List items) {
    if (items.isEmpty) return orderStatus;

    final statuses = items.map((e) => e['status']).toSet();

    if (statuses.every((s) => s == 'cancelled')) return 'cancelled';
    if (statuses.every((s) => s == 'delivered')) return 'delivered';
    if (statuses.contains('ofd')) return 'ofd';
    if (statuses.contains('confirmed')) return 'confirmed';

    return 'placed';
  }

  bool _canCancel(List items) {
    return items.isNotEmpty &&
        items.every((e) => e['status'] == 'placed');
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF9),
      appBar: AppBar(title: const Text("Your Orders")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => _fetchOrders(reset: true),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: _orders.length,
                      itemBuilder: (_, i) => _orderCard(_orders[i]),
                    ),
                  ),
                  if (_hasMore)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _loadingMore
                          ? const CircularProgressIndicator()
                          : TextButton.icon(
                              onPressed: () => _fetchOrders(),
                              icon: const Icon(Icons.expand_more),
                              label: const Text("Load more"),
                            ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _orderCard(Map<String, dynamic> order) {
    final items = (order['order_items'] ?? []) as List;
    final status = _deriveOverallStatus(order['status'], items);

    final payments = (order['payments'] ?? []) as List;
    final String? refundStatus =
        payments.isNotEmpty ? payments.first['refund_status'] : null;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: order['id']),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// STATUS + PRICE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: _statusColor(status), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _statusText(status),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                Text(
                  "₹${order['total_amount'] ?? 0}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),

            /// 🧾 REFUND BADGE
            if (refundStatus != null) ...[
              const SizedBox(height: 6),
              _refundBadge(refundStatus),
            ],

            const SizedBox(height: 6),
            if (order['created_at'] != null)
              Text(
                "Placed at ${DateTimeService.formatOrderDate(order['created_at'])}",
                style: const TextStyle(color: Colors.grey),
              ),

            const SizedBox(height: 12),

            /// PRODUCT IMAGES
            Row(
              children: items.take(4).map<Widget>((item) {
                final List images =
                    item['listings']?['image_urls'] ?? [];
                final String? img =
                    images.isNotEmpty ? images.first : null;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: img != null
                        ? Image.network(
                            img,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 48,
                            height: 48,
                            color: Colors.grey.shade200,
                          ),
                  ),
                );
              }).toList(),
            ),

            if (_canCancel(items)) ...[
              const SizedBox(height: 12),
              Center(
                child: Text(
                  "Cancel Order",
                  style: TextStyle(
                    color: Colors.red.shade400,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- BADGES ----------------

  Widget _refundBadge(String status) {
    final color = _refundColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "REFUND ${status.toUpperCase()}",
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _refundColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'processing':
      case 'initiated':
        return Colors.orange;
      default:
        return Colors.grey;
    }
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
      case 'placed':
        return 'Order placed';
      case 'confirmed':
        return 'Order confirmed';
      case 'ofd':
        return 'Out for delivery';
      case 'delivered':
        return 'Order delivered';
      case 'cancelled':
        return 'Order cancelled';
      default:
        return 'Order placed';
    }
  }
}
