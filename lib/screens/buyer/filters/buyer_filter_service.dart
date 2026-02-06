import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerFilterService {
  final SupabaseClient supabase = Supabase.instance.client;

  /* ---------------------------------------------------------
   WASTE TYPES
  ---------------------------------------------------------- */
  Future<List<Map<String, dynamic>>> getWasteTypes() async {
    final res = await supabase
        .from('waste_types')
        .select('waste_type_id, waste_type_name')
        .order('waste_type_name');

    return List<Map<String, dynamic>>.from(res);
  }

  /* ---------------------------------------------------------
   WASTE SOURCES (BY TYPE)
  ---------------------------------------------------------- */
  Future<List<Map<String, dynamic>>> getWasteSources(
    List<int> wasteTypeIds,
  ) async {
    if (wasteTypeIds.isEmpty) return [];

    final res = await supabase
        .from('waste_sources')
        .select('source_id, source_name, waste_type_id')
        .inFilter('waste_type_id', wasteTypeIds)
        .order('source_name');

    return List<Map<String, dynamic>>.from(res);
  }

  /* ---------------------------------------------------------
   WASTE ITEMS (BY SOURCE)
  ---------------------------------------------------------- */
  Future<List<Map<String, dynamic>>> getWasteItems(
    List<int> sourceIds,
  ) async {
    if (sourceIds.isEmpty) return [];

    final res = await supabase
        .from('waste_items')
        .select('waste_id, waste_name, source_id')
        .inFilter('source_id', sourceIds)
        .order('waste_name');

    return List<Map<String, dynamic>>.from(res);
  }

  /* ---------------------------------------------------------
   STATES
  ---------------------------------------------------------- */
  Future<List<Map<String, dynamic>>> getStates() async {
    final res = await supabase
        .from('states')
        .select('state_id, state_name')
        .order('state_name');

    return List<Map<String, dynamic>>.from(res);
  }

  /* ---------------------------------------------------------
   DISTRICTS (BY STATE)
  ---------------------------------------------------------- */
  Future<List<Map<String, dynamic>>> getDistricts(int stateId) async {
    final res = await supabase
        .from('districts')
        .select('district_id, district_name')
        .eq('state_id', stateId)
        .order('district_name');

    return List<Map<String, dynamic>>.from(res);
  }

  /* ---------------------------------------------------------
   TALUKAS (BY DISTRICT)
  ---------------------------------------------------------- */
  Future<List<Map<String, dynamic>>> getTalukas(int districtId) async {
    final res = await supabase
        .from('talukas')
        .select('taluka_id, taluka_name')
        .eq('district_id', districtId)
        .order('taluka_name');

    return List<Map<String, dynamic>>.from(res);
  }
}
