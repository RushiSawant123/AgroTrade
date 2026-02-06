import 'package:supabase_flutter/supabase_flutter.dart';

class ProductService {
  final SupabaseClient supabase = Supabase.instance.client;

  /// Fetch products by category (waste_type_name)
  Future<List<Map<String, dynamic>>> fetchProductsByCategory(
      String categoryTitle) async {
    final response = await supabase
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
          status
        ''')
        .eq('status', 'active')
        // ✅ Case-insensitive category match
        .ilike('waste_type_name', categoryTitle)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}
