import 'package:supabase_flutter/supabase_flutter.dart';
class FarmerListingService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> fetchListings({
    required int limit,
    required int offset,
  }) async {
    final res = await supabase
        .from('listings')
        .select('''
          id,
          available_weight,
          unit,
          price_per_kg,
          image_urls,
          created_at,
          status,

          waste_items ( waste_name ),

          farmers (
            first_name,
            last_name,
            farmer_addresses (
              farm_address,
              pincode,
              is_default,
              districts ( district_name ),
              states ( state_name )
            )
          )
        ''')
        .eq('status', 'active')
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return List<Map<String, dynamic>>.from(res);
  }
}
