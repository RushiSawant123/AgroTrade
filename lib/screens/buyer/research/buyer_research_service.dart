import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerResearchService {
  final SupabaseClient supabase = Supabase.instance.client;

  /// 🔹 Get districts for a state
  Future<List<String>> fetchDistricts(String state) async {
    final response = await supabase
        .from('waste_research_data')
        .select('district_name')
        .eq('state_name', state);

    final districts = response
        .map<String>((e) => e['district_name'] as String)
        .toSet()
        .toList();

    return districts;
  }

  /// 🔹 Get crops for a district
  Future<List<String>> fetchCrops(String district) async {
    final response = await supabase
        .from('waste_research_data')
        .select('crop_name')
        .eq('district_name', district);

    final crops = response
        .map<String>((e) => e['crop_name'] as String)
        .toSet()
        .toList();

    return crops;
  }

  /// 🔹 Fetch analytics data
  Future<Map<String, dynamic>?> fetchResearchData({
    required String state,
    required String district,
    required String crop,
  }) async {
    final response = await supabase
        .from('waste_research_data')
        .select()
        .eq('state_name', state)
        .eq('district_name', district)
        .eq('crop_name', crop)
        .maybeSingle();

    return response;
  }
}
