import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../l10n/app_localizations.dart';
import 'add_crop_screen.dart';
import '../../helper/register/Helper_Home/edit_listing_screen.dart';
import 'trash_listings_screen.dart';

class MyCropListingsScreen extends StatefulWidget {
  const MyCropListingsScreen({super.key});

  @override
  State<MyCropListingsScreen> createState() => _MyCropListingsScreenState();
}

class _MyCropListingsScreenState extends State<MyCropListingsScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  String? farmerId;
  List<Map<String, dynamic>> listings = [];

  @override
  void initState() {
    super.initState();
    _initAndFetch();
  }

  // ---------------- INIT ----------------
  Future<void> _initAndFetch() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => loading = false);
        return;
      }

      final farmer = await supabase
          .from('farmers')
          .select('id')
          .eq('firebase_uid', user.uid)
          .single();

      farmerId = farmer['id'];
      await _fetchListings();
    } catch (e) {
      debugPrint('❌ INIT ERROR: $e');
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- FETCH ACTIVE LISTINGS ----------------
  Future<void> _fetchListings() async {
    debugPrint('🟡 Fetching active listings');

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
          .eq('farmer_id', farmerId!)
          .eq('status', 'active')
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        listings = List<Map<String, dynamic>>.from(res);
      });

      debugPrint('✅ Listings fetched: ${listings.length}');
    } catch (e) {
      debugPrint('❌ FETCH ERROR: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- PULL DOWN REFRESH ----------------
  Future<void> _onRefresh() async {
    debugPrint('⬇️ Pull-to-refresh triggered');
    await _fetchListings();
  }

  // ---------------- DELETE + UNDO ----------------
  Future<void> _deleteListing(String listingId) async {
    debugPrint('🟡 Delete requested for listingId=$listingId');

    final t = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteListing),
        content: Text(t.deleteListingConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              t.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      debugPrint('🟠 Updating status → disabled');

      await supabase.from('listings').update({
        'status': 'disabled',
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', listingId);

      await _fetchListings();

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 20),
          content: const Text('Listing deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () async {
              debugPrint('🔵 Undo delete');

              await supabase.from('listings').update({
                'status': 'active',
                'deleted_at': null,
              }).eq('id', listingId);

              await _fetchListings();
            },
          ),
        ),
      );
    } catch (e) {
      debugPrint('❌ DELETE ERROR: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delete failed')),
      );
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.myListings),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Trash',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TrashListingsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(t.addCrop),
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddCropScreen()),
          );

          if (added == true && mounted) {
            await _fetchListings();
          }
        },
      ),

      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : listings.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: Center(child: Text(t.noListingsFound)),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    itemCount: listings.length,
                    itemBuilder: (_, i) {
                      final l = listings[i];
                      final images = (l['image_urls'] ?? []) as List;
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

                              const SizedBox(height: 4),
                              Text('${t.type}: ${l['waste_type_name'] ?? '—'}'),
                              Text('${t.source}: ${l['waste_source_name'] ?? '—'}'),

                              const SizedBox(height: 4),
                              Text(
                                '${t.quantity}: '
                                '${l['available_weight'] ?? l['weight']} '
                                '${l['unit']}',
                              ),
                              Text('${t.price}: ₹${l['price_per_kg']} / kg'),

                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.edit),
                                      label: Text(t.edit),
                                      onPressed: () async {
                                        final updated =
                                            await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                EditListingScreen(listing: l),
                                          ),
                                        );
                                        if (updated == true && mounted) {
                                          await _fetchListings();
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      label: Text(
                                        t.delete,
                                        style: const TextStyle(
                                            color: Colors.red),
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
      ),
    );
  }
}
