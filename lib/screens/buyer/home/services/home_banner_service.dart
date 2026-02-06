import 'package:supabase_flutter/supabase_flutter.dart';

class HomeBannerService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> fetchBannerUrl() async {
    final res = await _supabase
        .from('simple_home_banners')
        .select('image_url')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (res == null) return null;
    return res['image_url'] as String?;
  }
}
