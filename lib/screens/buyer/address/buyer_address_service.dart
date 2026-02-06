import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerAddressService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<String?> _getBuyerId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final buyer = await supabase
        .from('buyers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .maybeSingle();

    return buyer?['id'];
  }

  /// 🔹 Get all buyer addresses
  Future<List<Map<String, dynamic>>> getAddresses() async {
    final buyerId = await _getBuyerId();
    if (buyerId == null) return [];

    final res = await supabase
        .from('buyer_addresses')
        .select()
        .eq('buyer_id', buyerId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  /// 🔹 Add new address
  Future<void> addAddress({
    required String fullAddress,
    required String city,
    required String pincode,
    required int stateId,
    required String stateName,
  }) async {
    final buyerId = await _getBuyerId();
    if (buyerId == null) return;

    await supabase.from('buyer_addresses').insert({
      'buyer_id': buyerId,
      'full_address': fullAddress,
      'city': city,
      'pincode': pincode,
      'state_id': stateId,
      'state_name': stateName,
    });
  }
  Future<void> deleteAddresses(List<String> ids) async {
  if (ids.isEmpty) return;

  await supabase
      .from('buyer_addresses')
      .delete()
      .inFilter('id', ids);
}


  /// ✅ Set selected address (UPSERT)
  Future<void> setSelectedAddress(String addressId) async {
    final buyerId = await _getBuyerId();
    if (buyerId == null) return;

    await supabase.from('buyer_selected_address').upsert({
      'buyer_id': buyerId,
      'address_id': addressId,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  /// ✅ Get selected address (JOIN)
  Future<Map<String, dynamic>?> getSelectedAddress() async {
    final buyerId = await _getBuyerId();
    if (buyerId == null) return null;

    final res = await supabase
        .from('buyer_selected_address')
        .select('buyer_addresses(*)')
        .eq('buyer_id', buyerId)
        .maybeSingle();

    return res?['buyer_addresses'];
  }
}
