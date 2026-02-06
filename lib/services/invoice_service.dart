import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class InvoiceService {
  /// Generate invoice PDF
  static Future<File> generateInvoice({
    required String orderId,
    required String buyerName,
    required String buyerPhone,
    required String address,
    required DateTime orderDate,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (_) => [
          _header(orderId, orderDate),
          pw.SizedBox(height: 16),
          _buyerDetails(buyerName, buyerPhone, address),
          pw.SizedBox(height: 16),
          _itemsTable(items),
          pw.Divider(),
          _totalAmount(totalAmount),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/invoice_$orderId.pdf');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  /// Open generated PDF
  static Future<void> openFile(File file) async {
    await OpenFilex.open(file.path);
  }

  // ---------------- UI HELPERS ----------------

  static pw.Widget _header(String orderId, DateTime date) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'INVOICE',
          style: pw.TextStyle(
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('Order ID: $orderId'),
            pw.Text(
              'Date: ${date.day}/${date.month}/${date.year}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buyerDetails(
    String name,
    String phone,
    String address,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Billed To',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(name),
        pw.Text(phone),
        pw.Text(address),
      ],
    );
  }

  static pw.Widget _itemsTable(List<Map<String, dynamic>> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: const {
        0: pw.FlexColumnWidth(3),
        1: pw.FlexColumnWidth(1),
        2: pw.FlexColumnWidth(1),
        3: pw.FlexColumnWidth(1),
      },
      children: [
        _tableRow(
          ['Item', 'Qty', 'Price (Rs.)', 'Total (Rs.)'],
          header: true,
        ),
        ...items.map(
          (e) => _tableRow([
            e['name'].toString(),
            '${e['quantity']} ${e['unit']}',
            'Rs. ${e['price']}',
            'Rs. ${e['total']}',
          ]),
        ),
      ],
    );
  }

  static pw.TableRow _tableRow(
    List<String> cells, {
    bool header = false,
  }) {
    return pw.TableRow(
      decoration:
          header ? const pw.BoxDecoration(color: PdfColors.grey200) : null,
      children: cells
          .map(
            (c) => pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                c,
                style: pw.TextStyle(
                  fontWeight:
                      header ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  static pw.Widget _totalAmount(double amount) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Total: Rs. ${amount.toStringAsFixed(2)}',
        style: pw.TextStyle(
          fontSize: 16,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }
}
