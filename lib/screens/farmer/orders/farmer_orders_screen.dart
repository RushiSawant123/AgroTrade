import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'farmer_listing_details_screen.dart';

class FarmerOrdersScreen extends StatefulWidget {
  const FarmerOrdersScreen({super.key});

  @override
  State<FarmerOrdersScreen> createState() => _FarmerOrdersScreenState();
}

class _FarmerOrdersScreenState extends State<FarmerOrdersScreen>
    with SingleTickerProviderStateMixin {
  final SupabaseClient supabase = Supabase.instance.client;

  late TabController _tabController;
  String? farmerId;
  bool loading = true;

  List<Map<String, dynamic>> activeItems = [];
  List<Map<String, dynamic>> deliveredItems = [];
  List<Map<String, dynamic>> cancelledItems = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadOrderItems();
  }

  // ---------------- LOAD ORDER ITEMS ----------------
  Future<void> _loadOrderItems() async {
    setState(() => loading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final farmer = await supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .single();

    farmerId = farmer['id'];

    final List data = await supabase
        .from('order_items')
        .select('''
          id,
          listing_id,
          status,
          quantity,
          unit,
          total_price,
          created_at,
          listings (
            waste_items ( waste_name )
          ),
          orders (
            buyers ( first_name, last_name ),
            buyer_addresses ( full_address, city, pincode )
          )
        ''')
        .eq('farmer_id', farmerId!)
        .order('created_at', ascending: false);

    activeItems.clear();
    deliveredItems.clear();
    cancelledItems.clear();

    for (final item in data) {
      final status = item['status'];

      if (status == 'delivered') {
        deliveredItems.add(item);
      } else if (status == 'cancelled') {
        cancelledItems.add(item);
      } else {
        activeItems.add(item);
      }
    }

    setState(() => loading = false);
  }

  // ---------------- UPDATE ITEM STATUS ----------------
  Future<void> _updateItemStatus(String orderItemId, String newStatus) async {
    await supabase
        .from('order_items')
        .update({'status': newStatus})
        .eq('id', orderItemId);

    await _loadOrderItems();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Active"),
            Tab(text: "Delivered"),
            Tab(text: "Cancelled"),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _itemList(activeItems),
                _itemList(deliveredItems),
                _itemList(cancelledItems),
              ],
            ),
    );
  }

  // ---------------- ITEM LIST ----------------
  Widget _itemList(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return const Center(child: Text("No items found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (_, i) => _itemCard(items[i]),
    );
  }

  // ---------------- ITEM CARD ----------------
  Widget _itemCard(Map<String, dynamic> item) {
    final order = item['orders'];
    final buyer = order['buyers'];
    final address = order['buyer_addresses'];
    final listing = item['listings'];
    final status = item['status'];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FarmerListingDetailsScreen(
              listingId: item['listing_id'],
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row("Item", listing['waste_items']['waste_name']),
              _row(
                "Buyer",
                "${buyer['first_name']} ${buyer['last_name']}",
              ),
              _row(
                "Address",
                "${address['full_address']}, "
                "${address['city']} - ${address['pincode']}",
              ),
              _row(
                "Quantity",
                "${item['quantity']} ${item['unit']}",
              ),
              _row("Total", "₹${item['total_price']}"),
              _row("Status", _statusLabel(status)),
              const SizedBox(height: 12),

              if (status == 'placed')
                _actionButton(
                  "Confirm Item",
                  () => _updateItemStatus(item['id'], 'confirmed'),
                ),

              if (status == 'confirmed')
                _actionButton(
                  "Out for Delivery",
                  () => _updateItemStatus(item['id'], 'ofd'),
                ),

              if (status == 'ofd')
                _actionButton(
                  "Mark as Delivered",
                  () => _updateItemStatus(item['id'], 'delivered'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- HELPERS ----------------
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              "$label:",
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'placed':
        return 'Placed';
      case 'confirmed':
        return 'Confirmed';
      case 'ofd':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
