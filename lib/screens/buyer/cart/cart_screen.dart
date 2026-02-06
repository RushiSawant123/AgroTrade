import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../address/buyer_address_service.dart';
import '../home/components/delivery_address_sheet.dart';
import 'buyer_cart_service.dart';
import 'cart_refresh_notifier.dart';
import '../../../services/razorpay_payment_service.dart';
import '../orders/order_success_screen.dart';
import '../orders/order_failure_screen.dart';

class BuyerCartScreen extends StatefulWidget {
  const BuyerCartScreen({super.key});

  @override
  State<BuyerCartScreen> createState() => _BuyerCartScreenState();
}

class _BuyerCartScreenState extends State<BuyerCartScreen> {
  final BuyerCartService _cartService = BuyerCartService();
  final BuyerAddressService _addressService = BuyerAddressService();

  late RazorpayPaymentService _paymentService;

  bool _loading = true;
  List<Map<String, dynamic>> _items = [];
  Map<String, dynamic>? _selectedAddress;
  String? _activeCartId;

  // threshold already updated earlier
  static const int lotSize = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
    CartRefreshNotifier.instance.addListener(_loadData);

    _paymentService = RazorpayPaymentService();
    _paymentService.initialize(
      onSuccess: _onPaymentSuccess,
      onError: _onPaymentError,
    );
  }

  @override
  void dispose() {
    CartRefreshNotifier.instance.removeListener(_loadData);
    _paymentService.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final items = await _cartService.getCartItems();
    final address = await _addressService.getSelectedAddress();
    final cartId = await _cartService.getOrCreateCart();

    if (!mounted) return;

    setState(() {
      _items = items;
      _selectedAddress = address;
      _activeCartId = cartId;
      _loading = false;
    });
  }

  double get _totalAmount => _items.fold(
        0,
        (sum, item) => sum + (item['total_price'] as num).toDouble(),
      );

  void _changeAddress() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DeliveryAddressSheet(
        onAddressSelected: _loadData,
      ),
    );
  }

  /* ---------------- PAYMENT CALLBACKS ---------------- */

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null || _activeCartId == null) {
        throw Exception("Missing user or cart");
      }

      final result = await Supabase.instance.client.functions.invoke(
        'verify-razorpay-payment',
        body: {
          'razorpay_order_id': response.orderId,
          'razorpay_payment_id': response.paymentId,
          'razorpay_signature': response.signature,
          'firebase_uid': user.uid,
          'cart_id': _activeCartId,
          'address_id': _selectedAddress?['id'],
        },
      );

      if (result.data['success'] == true) {
        final orderId = result.data['order_id'];

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderSuccessScreen(orderId: orderId),
          ),
        );
      } else {
        throw Exception("Verification failed");
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment verification failed")),
      );
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const OrderFailureScreen(),
      ),
    );
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF9),
      appBar: AppBar(title: const Text("My Cart")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData, // ✅ MANUAL REFRESH
              child: Column(
                children: [
                  Expanded(
                    child: _items.isEmpty
                        ? ListView(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 200),
                              Center(
                                  child: Text("Your cart is empty")),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            children: [
                              ..._items.map(_cartItemCard),
                              const SizedBox(height: 12),
                              _addressSection(),
                              const SizedBox(height: 12),
                              _priceSection(),
                            ],
                          ),
                  ),
                  _checkoutButton(),
                ],
              ),
            ),
    );
  }

  Widget _cartItemCard(Map<String, dynamic> item) {
    final product = item['listings'];

    final wasteName =
        product?['waste_items']?['waste_name'] ?? 'Waste';

    final qty = (item['quantity'] as num).toDouble();
    final pricePerKg =
        (item['price_per_unit'] as num).toDouble();

    final availableQty =
    (product?['available_weight'] as num?)?.toDouble() ?? 0;


    final List images = product?['image_urls'] ?? [];
    final String? imageUrl =
        images.isNotEmpty ? images.first.toString() : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_not_supported),
                    ),
                  )
                : const Icon(Icons.image_not_supported),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wasteName,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text("₹$pricePerKg / kg",
                    style: const TextStyle(color: Colors.green)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _qtyBtn(
                      icon: Icons.remove,
                      onTap: () async {
                        await _cartService.updateQuantity(
                          cartItemId: item['id'],
                          quantity: qty - lotSize,
                          pricePerUnit: pricePerKg,
                        );
                        CartRefreshNotifier.instance.refresh(); // ✅ AUTO
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        qty.toInt().toString(),
                        style:
                            const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    _qtyBtn(
                      icon: Icons.add,
                      onTap: qty + lotSize <= availableQty
                          ? () async {
                              await _cartService.updateQuantity(
                                cartItemId: item['id'],
                                quantity: qty + lotSize,
                                pricePerUnit: pricePerKg,
                              );
                              CartRefreshNotifier.instance.refresh(); // ✅ AUTO
                            }
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  "Min order: 1 kg",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            "₹${item['total_price'].toStringAsFixed(0)}",
            style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }

  Widget _addressSection() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _selectedAddress == null
                    ? "Select delivery address"
                    : "${_selectedAddress!['full_address']}, "
                        "${_selectedAddress!['city']} - "
                        "${_selectedAddress!['pincode']}",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: _changeAddress,
              child: const Text("Change"),
            ),
          ],
        ),
      );

  Widget _priceSection() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            _priceRow("Items", _items.length.toString()),
            const SizedBox(height: 6),
            _priceRow(
              "Total",
              "₹${_totalAmount.toStringAsFixed(2)}",
              isBold: true,
            ),
          ],
        ),
      );

  Widget _priceRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: TextStyle(fontWeight: isBold ? FontWeight.bold : null),
        ),
      ],
    );
  }

  Widget _checkoutButton() => Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _selectedAddress == null
              ? null
              : () async {
                  final user = FirebaseAuth.instance.currentUser;

                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Please login to continue")),
                    );
                    return;
                  }

                  await _paymentService.startCheckout(
                    context: context,
                    firebaseUid: user.uid,
                    address: _selectedAddress!,
                  );
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text(
            "Proceed to Checkout",
            style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
}
