import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'edit_listing_screen.dart';

class HelperFarmerListingsScreen extends StatefulWidget {
  final String farmerId;

  const HelperFarmerListingsScreen({
    super.key,
    required this.farmerId,
  });

  @override
  State<HelperFarmerListingsScreen> createState() =>
      _HelperFarmerListingsScreenState();
}

class _HelperFarmerListingsScreenState
    extends State<HelperFarmerListingsScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> listings = [];

  @override
  void initState() {
    super.initState();
    debugPrint('🟡 FETCH listings for farmerId=${widget.farmerId}');
    _fetchListings();
  }

  // ---------------- FETCH LISTINGS (NEW TABLE) ----------------
  Future<void> _fetchListings() async {
    try {
      final res = await supabase
          .from('listings')
          .select('''
            id,
            waste_item_name,
            waste_type_name,
            waste_source_name,
            weight,
            available_weight,
            unit,
            price_per_kg,
            image_urls,
            status,
            created_at
          ''')
          .eq('farmer_id', widget.farmerId)
          .eq('status', 'active') // only active
          .order('created_at', ascending: false);

      debugPrint('✅ Listings fetched: ${res.length}');

      if (!mounted) return;
      setState(() {
        listings = List<Map<String, dynamic>>.from(res);
      });
    } catch (e) {
      debugPrint('❌ FETCH ERROR: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- SOFT DELETE ----------------
  Future<void> _deleteListing(String listingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Listing'),
        content:
            const Text('Are you sure you want to delete this listing?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      debugPrint('🟠 Soft deleting listingId=$listingId');

      await supabase.from('listings').update({
        'status': 'disabled',
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', listingId);

      await _fetchListings();
    } catch (e) {
      debugPrint('❌ DELETE ERROR: $e');
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Farmer Listings')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : listings.isEmpty
              ? const Center(child: Text('No listings found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: listings.length,
                  itemBuilder: (_, i) {
                    final l = listings[i];
                    final List images =
                        (l['image_urls'] ?? []) as List;
                    final String? thumbnail =
                        images.isNotEmpty ? images.first : null;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // IMAGE
                            if (thumbnail != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  thumbnail,
                                  height: 160,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),

                            const SizedBox(height: 8),

                            Text(
                              l['waste_item_name'] ?? '—',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                                'Type: ${l['waste_type_name'] ?? '—'}'),
                            Text(
                                'Source: ${l['waste_source_name'] ?? '—'}'),
                            Text(
                                'Quantity: ${l['available_weight'] ?? l['weight']} ${l['unit']}'),
                            Text(
                                'Price: ₹${l['price_per_kg']} / kg'),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.edit),
                                    label: const Text("Edit"),
                                    onPressed: () async {
                                      final updated =
                                          await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              EditListingScreen(
                                                  listing: l),
                                        ),
                                      );

                                      if (updated == true) {
                                        _fetchListings();
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    label: const Text(
                                      "Delete",
                                      style:
                                          TextStyle(color: Colors.red),
                                    ),
                                    onPressed: () =>
                                        _deleteListing(l['id']),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
