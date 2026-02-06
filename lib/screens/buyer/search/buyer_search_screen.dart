import 'dart:async';
import 'package:agrotrade_new/screens/buyer/search/BuyerSearchResultsScreen.dart';
import 'package:flutter/material.dart';

import 'search_service.dart';

import '../product/product_detail_screen.dart';

class BuyerSearchScreen extends StatefulWidget {
  const BuyerSearchScreen({super.key});

  @override
  State<BuyerSearchScreen> createState() => _BuyerSearchScreenState();
}

class _BuyerSearchScreenState extends State<BuyerSearchScreen> {
  final SearchService _searchService = SearchService();
  final TextEditingController _controller = TextEditingController();

  Timer? _debounce;

  List<String> suggestions = [];
  List<Map<String, dynamic>> results = [];

  bool loading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // LIVE SEARCH (typing)
  // --------------------------------------------------
  void _onSearchChanged(String query) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final q = query.trim();

      if (q.isEmpty) {
        if (!mounted) return;
        setState(() {
          suggestions = [];
          results = [];
          loading = false;
        });
        return;
      }

      // ---- suggestions ----
      final s = await _searchService.getSearchSuggestions(q);
      if (!mounted) return;
      setState(() => suggestions = s);

      // ---- preview results ----
      setState(() => loading = true);
      final data = await _searchService.searchListings(q);

      if (!mounted) return;
      setState(() {
        results = data;
        loading = false;
      });
    });
  }

  // --------------------------------------------------
  // SUBMIT SEARCH (ENTER KEY)
  // --------------------------------------------------
  Future<void> _submitSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    await _searchService.saveSearch(q);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuyerSearchResultsScreen(query: q),
      ),
    );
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
        leading: const BackButton(color: Colors.black),
      ),
      body: Column(
        children: [
          _searchBar(),

          // ---------- Suggestions ----------
          if (suggestions.isNotEmpty && results.isEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: suggestions.length,
                itemBuilder: (_, i) {
                  final text = suggestions[i];
                  return ListTile(
                    leading: const Icon(Icons.search, size: 18),
                    title: Text(text),
                    onTap: () {
                      _controller.text = text;
                      _submitSearch(text);
                    },
                  );
                },
              ),
            ),

          // ---------- Loader ----------
          if (loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),

          // ---------- Preview Results ----------
          if (!loading && results.isNotEmpty)
            Expanded(
              child: ListView.builder(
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
                            listing: item,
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
                                  "₹${item['price_per_kg']}/kg · ${item['available_weight']} ${item['unit']}",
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
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SEARCH BAR
  // --------------------------------------------------
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _onSearchChanged,
                onSubmitted: _submitSearch,
                decoration: const InputDecoration(
                  hintText: "What would you like to buy?",
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
