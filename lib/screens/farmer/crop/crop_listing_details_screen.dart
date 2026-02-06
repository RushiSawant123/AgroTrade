import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CropListingDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> listing;

  const CropListingDetailsScreen({
    super.key,
    required this.listing,
  });

  @override
  Widget build(BuildContext context) {
    final List images = (listing['image_urls'] ?? []) as List;

    final String cropName = listing['waste_item_name'] ?? '—';
    final String typeName = listing['waste_type_name'] ?? '—';
    final String sourceName = listing['waste_source_name'] ?? '—';

    final double weight =
        double.tryParse(listing['weight'].toString()) ?? 0;
    final double pricePerKg =
        double.tryParse(listing['price_per_kg'].toString()) ?? 0;

    final double totalPrice = weight * pricePerKg;

    final DateTime createdAt =
        DateTime.parse(listing['created_at']);
    final DateTime? expiresAt = listing['expires_at'] != null
        ? DateTime.parse(listing['expires_at'])
        : null;

    final String status = listing['status'] ?? 'active';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Listing Details"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= IMAGES =================
            if (images.isNotEmpty)
              SizedBox(
                height: 240,
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (_, i) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        images[i],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) =>
                            _imagePlaceholder(),
                      ),
                    );
                  },
                ),
              )
            else
              _imagePlaceholder(),

            const SizedBox(height: 20),

            // ================= TITLE =================
            Text(
              cropName,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              "$typeName • $sourceName",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 24),

            // ================= DETAILS CARD =================
            _detailCard([
              _infoRow("Quantity", "$weight kg"),
              _infoRow("Price / kg", "₹${pricePerKg.toStringAsFixed(2)}"),
              _infoRow(
                "Total Value",
                "₹${totalPrice.toStringAsFixed(0)}",
              ),
              _infoRow(
                "Created",
                DateFormat('dd MMM yyyy').format(createdAt),
              ),
              if (expiresAt != null)
                _infoRow(
                  "Expires",
                  DateFormat('dd MMM yyyy, hh:mm a').format(expiresAt),
                ),
              _infoRow(
                "Status",
                status.toUpperCase(),
                valueColor: status == 'active'
                    ? Colors.green
                    : Colors.red,
              ),
            ]),

            const SizedBox(height: 20),

            // ================= INFO NOTE =================
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange),
              ),
              child: const Text(
                "Editing price and images is disabled after listing creation.",
                style: TextStyle(color: Colors.orange),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HELPERS =================

  Widget _detailCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 60),
      ),
    );
  }
}
