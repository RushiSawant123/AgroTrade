import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/refund_invoice_service.dart';


class RefundReceiptScreen extends StatefulWidget {
  final String orderId;

  const RefundReceiptScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<RefundReceiptScreen> createState() => _RefundReceiptScreenState();
}

class _RefundReceiptScreenState extends State<RefundReceiptScreen> {
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? _payment;
  Map<String, dynamic>? _order;
  bool _loading = true;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _fetchRefundDetails();
  }

  Future<void> _fetchRefundDetails() async {
    try {
      final order = await _supabase
          .from('orders')
          .select('id, refund_status')
          .eq('id', widget.orderId)
          .single();

      final payment = await _supabase
          .from('payments')
          .select('''
            amount,
            refund_amount,
            refund_status,
            refund_id,
            refunded_at,
            payment_method,
            razorpay_payment_id
          ''')
          .eq('order_id', widget.orderId)
          .single();

      if (!mounted) return;

      setState(() {
        _order = order;
        _payment = payment;
        _loading = false;
      });
    } catch (e) {
      debugPrint("REFUND RECEIPT ERROR: $e");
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

    if (_order == null || _payment == null) {
      return const Scaffold(
        body: Center(child: Text("Refund details not available")),
      );
    }

    final refundStatus = _order!['refund_status'];
    final amount =
        (_payment!['refund_amount'] ?? _payment!['amount']) as num;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Refund Receipt"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _statusBanner(refundStatus),
            const SizedBox(height: 24),

            Text(
              "₹${amount.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Refund Amount",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 24),

            _detailsCard(
              title: "Refund Details",
              rows: [
                _row("Refund Status", refundStatus.toUpperCase()),
                _row("Refund ID", _payment!['refund_id'] ?? "—"),
                _row(
                  "Refunded On",
                  _payment!['refunded_at'] != null
                      ? DateFormat('d MMM yyyy, hh:mm a').format(
                          DateTime.parse(_payment!['refunded_at']),
                        )
                      : "Pending",
                ),
              ],
            ),

            const SizedBox(height: 16),

            _detailsCard(
              title: "Payment Reference",
              rows: [
                _row("Order ID", widget.orderId),
                _row(
                  "Payment ID",
                  _payment!['razorpay_payment_id'] ?? "—",
                ),
                _row(
                  "Payment Method",
                  _payment!['payment_method'] ?? "Online",
                ),
              ],
            ),

            const Spacer(),

            // -------- DOWNLOAD BUTTON (NEW) --------
            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text("Download Refund Receipt"),
              onPressed: refundStatus == 'completed' && !_downloading
                  ? _downloadRefundReceipt
                  : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("Back to Orders"),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ACTIONS =================

  Future<void> _downloadRefundReceipt() async {
    setState(() => _downloading = true);
    try {
      final file = await RefundInvoiceService.generateRefundInvoice(
        orderId: widget.orderId,
        refundId: _payment!['refund_id'],
        amount: (_payment!['refund_amount'] as num).toDouble(),
        refundedAt: DateTime.parse(_payment!['refunded_at']),
        paymentId: _payment!['razorpay_payment_id'],
      );
      await RefundInvoiceService.openFile(file);
    } catch (e) {
      debugPrint("DOWNLOAD REFUND RECEIPT ERROR: $e");
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  // ================= UI HELPERS =================

  Widget _statusBanner(String status) {
    Color color;
    String text;

    switch (status) {
      case 'completed':
        color = Colors.green;
        text = "Refund Successful";
        break;
      case 'failed':
        color = Colors.red;
        text = "Refund Failed";
        break;
      default:
        color = Colors.orange;
        text = "Refund In Progress";
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long, color: color),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard({
    required String title,
    required List<Widget> rows,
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
          ...rows,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
