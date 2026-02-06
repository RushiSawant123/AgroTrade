import 'package:flutter/material.dart';

import '../address/buyer_address_service.dart';
import 'components/home_top_section.dart';
import 'components/home_search_bar.dart';
import 'components/home_banner.dart';
import 'components/home_categories.dart';
import 'components/home_farmer_listings.dart';
import 'components/delivery_address_sheet.dart';
import '../research/buyer_research_screen.dart';

class BuyerHomeScreen extends StatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  final BuyerAddressService _addressService = BuyerAddressService();

  bool _loadingAddress = true;
  String _addressText = "Select delivery address";

  @override
  void initState() {
    super.initState();
    _fetchAddress();
  }

  Future<void> _fetchAddress() async {
    final addr = await _addressService.getSelectedAddress();
    if (!mounted) return;

    setState(() {
      _addressText = addr == null
          ? "Select delivery address"
          : "${addr['full_address']}, ${addr['city']} - ${addr['pincode']}";
      _loadingAddress = false;
    });
  }

  void _openAddressSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DeliveryAddressSheet(
        onAddressSelected: _fetchAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF1FFF6),
              Color(0xFFF9FFFB),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            children: [
              HomeTopSection(
                addressText:
                    _loadingAddress ? "Loading address..." : _addressText,
                onAddressTap: _openAddressSheet,
              ),

              const SizedBox(height: 12),

              const HomeSearchBar(),

              const SizedBox(height: 16),

              const HomeBanner(),

              const SizedBox(height: 12),

              /// 🔍 Research Mini Banner
              _researchMiniBanner(context),

              const SizedBox(height: 20),

              const HomeCategories(),

              const SizedBox(height: 12),

              const HomeFarmerListings(),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------------- MINI RESEARCH BANNER ----------------

  Widget _researchMiniBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const BuyerResearchScreen(),
            ),
          );
        },
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 400),
          builder: (_, value, child) {
            return Transform.translate(
              offset: Offset(0, 8 * (1 - value)),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: Colors.green.withOpacity(0.15)),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: const [
                Icon(Icons.insights, color: Colors.green),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Explore waste insights & research data",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.green),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
