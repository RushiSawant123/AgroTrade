import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../buyer/orders/refund_receipt_screen.dart';

class RefundHistoryScreen extends StatefulWidget {
  const RefundHistoryScreen({super.key});

  @override
  State<RefundHistoryScreen> createState() => _RefundHistoryScreenState();
}

class _RefundHistoryScreenState extends State<RefundHistoryScreen> {
  final _supabase = Supabase.instance.client;
  bool _loading = true;
  List<Map<String, dynamic>> _refunds = [];

  @override
  void initState() {
    super.initState();
    _fetchRefunds();
  }

  Future<void> _fetchRefunds() async {
    final res = await _supabase
        .from('orders')
        .select('id, refund_status, created_at')
        .neq('refund_status', 'not_applicable')
        .order('created_at', ascending: false);

    setState(() {
      _refunds = List<Map<String, dynamic>>.from(res);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Refund History")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _refunds.length,
              itemBuilder: (_, i) {
                final r = _refunds[i];
                return ListTile(
                  title: Text("Order #${r['id'].toString().substring(0, 8)}"),
                  subtitle: Text(
                    "Status: ${r['refund_status'].toUpperCase()}",
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RefundReceiptScreen(orderId: r['id']),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
