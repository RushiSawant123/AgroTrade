import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';

class RefundInvoiceService {
  static Future<File> generateRefundInvoice({
    required String orderId,
    required String refundId,
    required double amount,
    required DateTime refundedAt,
    required String paymentId,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Refund Receipt",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 20),

            _row("Order ID", orderId),
            _row("Refund ID", refundId),
            _row("Payment ID", paymentId),
            _row("Refund Amount", "₹$amount"),
            _row(
              "Refunded On",
              refundedAt.toLocal().toString(),
            ),

            pw.SizedBox(height: 30),
            pw.Text(
              "This is a system generated refund receipt.",
              style: const pw.TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/refund_$orderId.pdf");
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  static Future<void> openFile(File file) async {
    await OpenFilex.open(file.path);
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(value),
        ],
      ),
    );
  }
}
