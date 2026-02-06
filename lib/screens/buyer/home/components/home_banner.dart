import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  final supabase = Supabase.instance.client;

  String? bannerUrl;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  Future<void> _loadBanner() async {
    final res = await supabase
        .from('simple_home_banners')
        .select('image_url')
        .eq('name', 'Home')
        .maybeSingle();

    if (!mounted) return;

    setState(() {
      bannerUrl = res?['image_url'];
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          // ✅ Perfect for your uploaded banner
          aspectRatio: 16 / 7,
          child: loading
              ? _shimmer()
              : bannerUrl == null
                  ? _fallback()
                  : Image.network(
                      bannerUrl!,
                      fit: BoxFit.contain, // ✅ IMPORTANT
                      alignment: Alignment.center,
                      loadingBuilder: (c, w, p) =>
                          p == null ? w : _shimmer(),
                      errorBuilder: (_, __, ___) => _fallback(),
                    ),
        ),
      ),
    );
  }

  Widget _shimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.green.shade200,
      highlightColor: Colors.green.shade50,
      child: Container(
        color: Colors.white,
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: Colors.green.shade100,
      alignment: Alignment.center,
      child: const Text(
        "Banner unavailable",
        style: TextStyle(color: Colors.green),
      ),
    );
  }
}
