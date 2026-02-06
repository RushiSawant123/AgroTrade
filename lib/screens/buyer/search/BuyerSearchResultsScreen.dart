import 'package:flutter/material.dart';

import '../product/product_detail_screen.dart';
import '../filters/buyer_filter_screen.dart';
import '../filters/buyer_filter_state.dart';
import 'search_service.dart';

class BuyerSearchResultsScreen extends StatefulWidget {
  final String query;

  const BuyerSearchResultsScreen({
    super.key,
    required this.query,
  });

  @override
  State<BuyerSearchResultsScreen> createState() =>
      _BuyerSearchResultsScreenState();
}

class _BuyerSearchResultsScreenState
    extends State<BuyerSearchResultsScreen> {
  final SearchService _searchService = SearchService();

  BuyerFilterState _filters = BuyerFilterState();

  List<Map<String, dynamic>> results = [];
  bool loading = true;

  String _sort = 'latest'; // latest | price_low | price_high

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  // --------------------------------------------------
  // LOAD RESULTS (FAIL SAFE)
  // --------------------------------------------------

  Future<void> _loadResults() async {
    setState(() => loading = true);

    try {
      final data = await _searchService.searchListingsWithFilters(
        query: widget.query,
        filters: _filters,
      );

      if (!mounted) return;

      setState(() {
        results = _applySorting(data);
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ BuyerSearchResultsScreen error: $e');

      if (!mounted) return;
      setState(() {
        results = [];
        loading = false;
      });
    }
  }

  // --------------------------------------------------
  // SORT
  // --------------------------------------------------

  List<Map<String, dynamic>> _applySorting(
    List<Map<String, dynamic>> data,
  ) {
    final sorted = [...data];

    if (_sort == 'price_low') {
      sorted.sort(
        (a, b) =>
            (a['price_per_kg'] ?? 0).compareTo(b['price_per_kg'] ?? 0),
      );
    } else if (_sort == 'price_high') {
      sorted.sort(
        (a, b) =>
            (b['price_per_kg'] ?? 0).compareTo(a['price_per_kg'] ?? 0),
      );
    }

    return sorted;
  }

  // --------------------------------------------------
  // FILTER
  // --------------------------------------------------

  Future<void> _openFilters() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => BuyerFilterScreen(
          initialState: _filters,
        ),
      ),
    );

    if (result != null && result is BuyerFilterState) {
      setState(() => _filters = result);
      _loadResults();
    }
  }

  void _clearFilters() {
    setState(() => _filters.clear());
    _loadResults();
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FFF8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7FFF8),
        title: Text(widget.query),
      ),
      body: Column(
        children: [
          _topBar(),
          Expanded(child: _content()),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // TOP BAR
  // --------------------------------------------------

  Widget _topBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          // FILTER
          TextButton.icon(
            onPressed: _openFilters,
            icon: const Icon(Icons.tune, color: Colors.green),
            label: const Text('Filter'),
          ),

          // SORT
          PopupMenuButton<String>(
            onSelected: (v) {
              setState(() {
                _sort = v;
                results = _applySorting(results);
              });
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'latest',
                child: Text('Latest'),
              ),
              PopupMenuItem(
                value: 'price_low',
                child: Text('Price: Low to High'),
              ),
              PopupMenuItem(
                value: 'price_high',
                child: Text('Price: High to Low'),
              ),
            ],
            child: Row(
              children: const [
                Icon(Icons.sort),
                SizedBox(width: 4),
                Text('Sort'),
              ],
            ),
          ),

          const Spacer(),

          // CLEAR FILTERS
          if (_filters.wasteTypeIds.isNotEmpty ||
              _filters.wasteSourceIds.isNotEmpty ||
              _filters.wasteItemIds.isNotEmpty ||
              _filters.minPrice != null ||
              _filters.stateId != null)
            TextButton(
              onPressed: _clearFilters,
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // CONTENT
  // --------------------------------------------------

  Widget _content() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (results.isEmpty) {
      return const Center(child: Text('No results found'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (_, i) {
        final item = results[i];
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
                builder: (_) => ProductDetailScreen(
                  listing: {
                    ...item,
                    'farmer_addresses':
                        item['farmer_addresses'] ?? [],
                  },
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wasteItem?['waste_name'] ?? 'Waste',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${item['available_weight']} ${item['unit']} · ₹${item['price_per_kg']}/kg",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "By ${farmer?['first_name'] ?? ''}",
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
    );
  }
}
