import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/app_localizations.dart';
import 'crop/add_crop_screen.dart';
import 'crop/crop_listing_details_screen.dart';

class FarmerHome extends StatefulWidget {
  final String name;

  const FarmerHome({
    super.key,
    required this.name,
  });

  @override
  State<FarmerHome> createState() => _FarmerHomeState();
}

class _FarmerHomeState extends State<FarmerHome> {
  final SupabaseClient supabase = Supabase.instance.client;

  List<String> bannerUrls = [];
  bool loadingBanners = true;

  List<Map<String, dynamic>> recentListings = [];
  bool loadingListings = true;

  String? farmerId;
  RealtimeChannel? _realtimeChannel;

  @override
  void initState() {
    super.initState();
    _fetchBanners();
    _initFarmer();
  }

  // ---------------- INIT FARMER ----------------
  Future<void> _initFarmer() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => loadingListings = false);
      return;
    }

    try {
      final farmer = await supabase
          .from('farmers')
          .select('id')
          .eq('firebase_uid', user.uid)
          .single();

      farmerId = farmer['id'];

      await _fetchRecentListings();
      _startRealtime();
    } catch (e) {
      debugPrint('INIT FARMER ERROR: $e');
      setState(() => loadingListings = false);
    }
  }

  // ---------------- REALTIME ----------------
  void _startRealtime() {
    if (farmerId == null) return;

    _realtimeChannel = supabase.channel('home-listings-$farmerId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'listings',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'farmer_id',
          value: farmerId!,
        ),
        callback: (_) {
          debugPrint('🔄 Realtime refresh (Home)');
          _fetchRecentListings();
        },
      )
      ..subscribe();
  }

  @override
  void dispose() {
    _realtimeChannel?.unsubscribe();
    super.dispose();
  }

  // ---------------- PULL DOWN REFRESH ----------------
  Future<void> _onRefresh() async {
    debugPrint('⬇️ Pull-to-refresh triggered');
    await Future.wait([
      _fetchBanners(),
      _fetchRecentListings(),
    ]);
  }

  // ---------------- FETCH BANNERS ----------------
  Future<void> _fetchBanners() async {
    try {
      final response = await supabase
          .from('home_banners')
          .select('image_path')
          .eq('is_active', true)
          .order('order_index');

      bannerUrls = response.map<String>((row) {
        return supabase.storage
            .from('banners')
            .getPublicUrl(row['image_path']);
      }).toList();
    } catch (e) {
      debugPrint('BANNER ERROR: $e');
    }

    if (mounted) setState(() => loadingBanners = false);
  }

  // ---------------- FETCH RECENT LISTINGS ----------------
  Future<void> _fetchRecentListings() async {
    if (farmerId == null) {
      setState(() => loadingListings = false);
      return;
    }

    try {
      final response = await supabase
          .from('listings')
          .select('''
            id,
            waste_item_name,
            weight,
            unit,
            price_per_kg,
            image_urls,
            created_at,
            status
          ''')
          .eq('farmer_id', farmerId!)
          .eq('status', 'active')
          .order('created_at', ascending: false)
          .limit(5);

      recentListings = List<Map<String, dynamic>>.from(response);

      debugPrint('✅ Home listings fetched: ${recentListings.length}');
    } catch (e) {
      debugPrint('RECENT LISTINGS ERROR: $e');
    }

    if (mounted) setState(() => loadingListings = false);
  }

  // ---------------- FALLBACK BANNER ----------------
  Widget _fallbackBanner() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey.shade300,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          t.home,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: const [
          Icon(Icons.account_circle, color: Colors.black, size: 30),
          SizedBox(width: 12),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _onRefresh, // ✅ PULL DOWN
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -------- GREETING CARD --------
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.hello,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // -------- BANNERS --------
              SizedBox(
                height: 190,
                child: loadingBanners
                    ? _fallbackBanner()
                    : CarouselView(
                        itemExtent:
                            MediaQuery.of(context).size.width * 0.92,
                        children: bannerUrls.map((url) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(url, fit: BoxFit.cover),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withOpacity(0.55),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),

              const SizedBox(height: 32),

              // -------- RECENT LISTINGS --------
              Text(
                t.recentOrders,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (loadingListings)
                const Center(child: CircularProgressIndicator())
              else if (recentListings.isEmpty)
                Text(
                  t.noRecentOrders,
                  style: const TextStyle(color: Colors.grey),
                )
              else
                Column(
                  children: recentListings.map((listing) {
                    final List images =
                        (listing['image_urls'] ?? []) as List;
                    final String? thumbnail =
                        images.isNotEmpty ? images.first : null;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CropListingDetailsScreen(
                                    listing: listing),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: thumbnail != null
                                  ? Image.network(
                                      thumbnail,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: 72,
                                      height: 72,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.image),
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    listing['waste_item_name'] ?? '—',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "${listing['weight']} ${listing['unit']} • ₹${listing['price_per_kg']} / kg",
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),

      // -------- ADD CROP CTA --------
      floatingActionButton: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 5),
            )
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const AddCropScreen()),
            );
          },
          label: Text(
            t.addCrop,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
    );
  }
}
