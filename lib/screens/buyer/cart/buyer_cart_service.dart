import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../cart/cart_refresh_notifier.dart';

class BuyerCartService {
  final SupabaseClient supabase = Supabase.instance.client;

  /* ---------------- BUYER ---------------- */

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

  /* ---------------- CART ---------------- */

  Future<String?> getOrCreateCart() async {
    final buyerId = await _getBuyerId();
    if (buyerId == null) return null;

    final existing = await supabase
        .from('buyer_cart')
        .select('id')
        .eq('buyer_id', buyerId)
        .eq('status', 'active')
        .maybeSingle();

    if (existing != null) {
      return existing['id'];
    }

    final cart = await supabase
        .from('buyer_cart')
        .insert({'buyer_id': buyerId})
        .select('id')
        .single();

    return cart['id'];
  }

  /* ---------------- FETCH CART ITEMS ---------------- */

  Future<List<Map<String, dynamic>>> getCartItems() async {
    final cartId = await getOrCreateCart();
    if (cartId == null) return [];

    final res = await supabase
        .from('buyer_cart_items')
        .select('''
          id,
          quantity,
          unit,
          price_per_unit,
          total_price,

          listings (
            id,
            available_weight,
            unit,
            image_urls,
            price_per_kg,

            waste_items (
              waste_name
            )
          )
        ''')
        .eq('cart_id', cartId);

    return List<Map<String, dynamic>>.from(res);
  }

  /* ---------------- ADD TO CART ---------------- */

  Future<void> addToCart({
    required Map<String, dynamic> listing,
    required num quantity,
  }) async {
    final cartId = await getOrCreateCart();
    if (cartId == null) return;

    final listingId = listing['id'];
    final pricePerKg = (listing['price_per_kg'] as num).toDouble();

    final existing = await supabase
        .from('buyer_cart_items')
        .select('id, quantity')
        .eq('cart_id', cartId)
        .eq('listing_id', listingId)
        .maybeSingle();

    if (existing != null) {
      final newQty = (existing['quantity'] as num) + quantity;

      await supabase.from('buyer_cart_items').update({
        'quantity': newQty,
        'total_price': newQty * pricePerKg,
      }).eq('id', existing['id']);
    } else {
      await supabase.from('buyer_cart_items').insert({
        'cart_id': cartId,
        'listing_id': listingId,
        'quantity': quantity,
        'unit': 'kg',
        'price_per_unit': pricePerKg,
        'total_price': quantity * pricePerKg,
      });
    }

    CartRefreshNotifier.instance.refresh();
  }

  /* ---------------- UPDATE BY CART ITEM (LEGACY) ---------------- */
  /// Used by Cart Screen (DO NOT BREAK)
  Future<void> updateQuantity({
    required String cartItemId,
    required num quantity,
    required num pricePerUnit,
  }) async {
    if (quantity <= 0) {
      await supabase
          .from('buyer_cart_items')
          .delete()
          .eq('id', cartItemId);
      CartRefreshNotifier.instance.refresh();
      return;
    }

    await supabase.from('buyer_cart_items').update({
      'quantity': quantity,
      'total_price': quantity * pricePerUnit,
    }).eq('id', cartItemId);

    CartRefreshNotifier.instance.refresh();
  }

  /* ---------------- UPDATE BY LISTING (NEW) ---------------- */
  /// Used by Product Detail Screen
  Future<void> updateQuantityByListing({
    required String listingId,
    required num quantity,
    required num pricePerUnit,
  }) async {
    final cartId = await getOrCreateCart();
    if (cartId == null) return;

    if (quantity <= 0) {
      await removeFromCart(listingId);
      return;
    }

    await supabase
        .from('buyer_cart_items')
        .update({
          'quantity': quantity,
          'total_price': quantity * pricePerUnit,
        })
        .eq('cart_id', cartId)
        .eq('listing_id', listingId);

    CartRefreshNotifier.instance.refresh();
  }

  /* ---------------- REMOVE ITEM (NEW) ---------------- */

  Future<void> removeFromCart(String listingId) async {
    final cartId = await getOrCreateCart();
    if (cartId == null) return;

    await supabase
        .from('buyer_cart_items')
        .delete()
        .eq('cart_id', cartId)
        .eq('listing_id', listingId);

    CartRefreshNotifier.instance.refresh();
  }
}
