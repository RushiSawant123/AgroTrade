import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class FarmerListingDetailsScreen extends StatefulWidget {
  final String listingId;

  const FarmerListingDetailsScreen({
    super.key,
    required this.listingId,
  });

  @override
  State<FarmerListingDetailsScreen> createState() =>
      _FarmerListingDetailsScreenState();
}

class _FarmerListingDetailsScreenState
    extends State<FarmerListingDetailsScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  Map<String, dynamic>? listing;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchListing();
  }

  Future<void> _fetchListing() async {
    final data = await supabase
        .from('listings')
        .select('''
          id,
          waste_item_name,
          price_per_kg,
          available_weight,
          unit,
          status,
          image_urls,
          created_at
        ''')
        .eq('id', widget.listingId)
        .single();

    if (!mounted) return;

    setState(() {
      listing = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (listing == null) {
      return const Scaffold(
        body: Center(child: Text("Listing not found")),
      );
    }

    final images = (listing!['image_urls'] ?? []) as List;
    final createdAt = DateTime.parse(listing!['created_at']);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Listing Details"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- IMAGE CAROUSEL ----------
          SizedBox(
            height: 220,
            child: PageView.builder(
              itemCount: images.length,
              itemBuilder: (_, i) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      images[i],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imageFallback(),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // ---------- TITLE ----------
          Text(
            listing!['waste_item_name'],
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          _statusChip(listing!['status']),

          const SizedBox(height: 16),

          // ---------- DETAILS CARD ----------
          _infoCard(
            children: [
              _infoRow(
                "Price",
                "₹${listing!['price_per_kg']} / kg",
              ),
              _infoRow(
                "Available Weight",
                "${listing!['available_weight']} kg",
              ),
              _infoRow(
                "Unit",
                listing!['unit'],
              ),
              _infoRow(
                "Created On",
                DateFormat('dd MMM yyyy').format(createdAt),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- UI HELPERS ----------------

  Widget _infoCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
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

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'expired':
        return Colors.orange;
      case 'sold_out':
        return Colors.red;
      case 'disabled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Widget _imageFallback() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 40),
      ),
    );
  }
}
