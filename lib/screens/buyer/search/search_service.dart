import 'package:agrotrade_new/screens/buyer/filters/buyer_filter_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SearchService {
  final SupabaseClient supabase = Supabase.instance.client;

  /* =========================================================
   STAGE 1 — LIGHT SEARCH (BuyerSearchScreen)
   Used while typing (NO filters, FAST)
   ========================================================= */
  Future<List<Map<String, dynamic>>> searchListings(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];

    try {
      final List wasteItems = await supabase
          .from('waste_items')
          .select('waste_id')
          .ilike('waste_name', '%$q%');

      final List wasteTypes = await supabase
          .from('waste_types')
          .select('waste_type_id')
          .ilike('waste_type_name', '%$q%');

      final itemIds =
          wasteItems.map((e) => e['waste_id'].toString()).toList();
      final typeIds =
          wasteTypes.map((e) => e['waste_type_id'].toString()).toList();

      if (itemIds.isEmpty && typeIds.isEmpty) return [];

      final List res = await supabase
          .from('listings')
          .select('''
            id,
            available_weight,
            unit,
            price_per_kg,
            image_urls,
            created_at,

            waste_items (waste_name),
            farmers (first_name, last_name)
          ''')
          .eq('status', 'active')
          .or(
            [
              if (itemIds.isNotEmpty)
                'waste_item_id.in.(${itemIds.join(",")})',
              if (typeIds.isNotEmpty)
                'waste_type_id.in.(${typeIds.join(",")})',
            ].join(','),
          )
          .order('created_at', ascending: false)
          .limit(10);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint('❌ searchListings error: $e');
      return [];
    }
  }

  /* =========================================================
   STAGE 2 — FILTERED SEARCH (BuyerSearchResultsScreen)
   ========================================================= */
  Future<List<Map<String, dynamic>>> searchListingsWithFilters({
    required String query,
    required BuyerFilterState filters,
  }) async {
    final q = query.trim();

    try {
      var request = supabase
          .from('listings')
          .select('''
            id,
            available_weight,
            unit,
            price_per_kg,
            image_urls,
            created_at,
            status,

            waste_items (waste_name),
            waste_types (waste_type_name),
            farmers (first_name, last_name),
            farmer_addresses (
              farm_address,
              pincode,
              districts (district_name),
              states (state_name)
            )
          ''')
          .eq('status', 'active');

      // ---------- TEXT SEARCH ----------
      if (q.isNotEmpty) {
        final List wasteItems = await supabase
            .from('waste_items')
            .select('waste_id')
            .ilike('waste_name', '%$q%');

        final List wasteTypes = await supabase
            .from('waste_types')
            .select('waste_type_id')
            .ilike('waste_type_name', '%$q%');

        final itemIds =
            wasteItems.map((e) => e['waste_id']).toList();
        final typeIds =
            wasteTypes.map((e) => e['waste_type_id']).toList();

        if (itemIds.isEmpty && typeIds.isEmpty) return [];

        request = request.or(
          [
            if (itemIds.isNotEmpty)
              'waste_item_id.in.(${itemIds.join(",")})',
            if (typeIds.isNotEmpty)
              'waste_type_id.in.(${typeIds.join(",")})',
          ].join(','),
        );
      }

      // ---------- FILTERS (Set → List FIX) ----------
      if (filters.wasteTypeIds.isNotEmpty) {
        request = request.inFilter(
          'waste_type_id',
          filters.wasteTypeIds.toList(),
        );
      }

      if (filters.wasteSourceIds.isNotEmpty) {
        request = request.inFilter(
          'waste_source_id',
          filters.wasteSourceIds.toList(),
        );
      }

      if (filters.wasteItemIds.isNotEmpty) {
        request = request.inFilter(
          'waste_item_id',
          filters.wasteItemIds.toList(),
        );
      }

      if (filters.minPrice != null) {
        request =
            request.gte('price_per_kg', filters.minPrice!);
      }

      if (filters.maxPrice != null) {
        request =
            request.lte('price_per_kg', filters.maxPrice!);
      }

      if (filters.minQuantity != null) {
        request =
            request.gte('available_weight', filters.minQuantity!);
      }

      final res =
          await request.order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint('❌ searchListingsWithFilters error: $e');
      return [];
    }
  }

  /* =========================================================
   SEARCH HISTORY
   ========================================================= */
  Future<void> saveSearch(String query) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final buyer = await supabase
        .from('buyers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .maybeSingle();

    if (buyer == null) return;

    final buyerId = buyer['id'];

    await supabase
        .from('buyer_search_history')
        .delete()
        .eq('buyer_id', buyerId)
        .eq('query', query);

    await supabase.from('buyer_search_history').insert({
      'buyer_id': buyerId,
      'query': query,
    });
  }

  Future<List<String>> getRecentSearches() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final buyer = await supabase
        .from('buyers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .maybeSingle();

    if (buyer == null) return [];

    final res = await supabase
        .from('buyer_search_history')
        .select('query')
        .eq('buyer_id', buyer['id'])
        .order('created_at', ascending: false)
        .limit(5);

    return res.map<String>((e) => e['query']).toList();
  }

  Future<void> clearHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final buyer = await supabase
        .from('buyers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .maybeSingle();

    if (buyer == null) return;

    await supabase
        .from('buyer_search_history')
        .delete()
        .eq('buyer_id', buyer['id']);
  }

  /* =========================================================
   LIVE SEARCH SUGGESTIONS
   ========================================================= */
  Future<List<String>> getSearchSuggestions(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];

    final res = await supabase
        .from('search_suggestions')
        .select('label')
        .ilike('label', '%$q%')
        .limit(5);

    return res.map<String>((e) => e['label']).toList();
  }
}
