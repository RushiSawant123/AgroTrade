import 'package:flutter/material.dart';
import '../services/farmer_listing_service.dart';
import '../../product/product_detail_screen.dart';

class HomeFarmerListings extends StatefulWidget {
  const HomeFarmerListings({super.key});

  @override
  State<HomeFarmerListings> createState() => _HomeFarmerListingsState();
}

class _HomeFarmerListingsState extends State<HomeFarmerListings> {
  final FarmerListingService _service = FarmerListingService();

  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  final List<Map<String, dynamic>> listings = [];

  static const int _limit = 10;
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _loadListings(reset: true);
  }

  Future<void> _loadListings({bool reset = false}) async {
    try {
      if (reset) {
        listings.clear();
        _offset = 0;
        _hasMore = true;
        setState(() => _loading = true);
      } else {
        setState(() => _loadingMore = true);
      }

      final data = await _service.fetchListings(
        limit: _limit,
        offset: _offset,
      );

      if (data.length < _limit) _hasMore = false;

      setState(() {
        listings.addAll(data);
        _offset += _limit;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      debugPrint("Error loading listings: $e");
      setState(() {
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (listings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text("No products available")),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: listings.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, i) {
              final item = listings[i];
              final wasteItem = item['waste_items'];
              final farmer = item['farmers'];

              final List images = item['image_urls'] ?? [];
              final String? imageUrl =
                  images.isNotEmpty ? images.first : null;

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(listing: item),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(14),
                          ),
                          child: imageUrl != null
                              ? Image.network(
                                  imageUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : _imageFallback(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wasteItem?['waste_name'] ?? 'Waste',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "₹${item['price_per_kg']} / kg",
                              style:
                                  const TextStyle(color: Colors.green),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Farmer: ${farmer?['first_name'] ?? ''} ${farmer?['last_name'] ?? ''}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        if (_hasMore)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _loadingMore
                ? const CircularProgressIndicator()
                : TextButton.icon(
                    onPressed: () => _loadListings(),
                    icon: const Icon(Icons.expand_more),
                    label: const Text("Load more"),
                  ),
          ),
      ],
    );
  }

  Widget _imageFallback() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image, size: 40, color: Colors.grey),
      ),
    );
  }
}
