import 'package:flutter/material.dart';
import '../cart/buyer_cart_service.dart';
import '../cart/cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> listing;

  const ProductDetailScreen({
    super.key,
    required this.listing,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 0;
  bool isInCart = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.listing;

    final String wasteName =
        item['waste_items']?['waste_name'] ?? 'Product';

    final farmer = item['farmers'];
    final List farms = farmer?['farmer_addresses'] ?? [];

    Map<String, dynamic>? defaultFarm;
    for (final f in farms) {
      if (f['is_default'] == true) {
        defaultFarm = f;
        break;
      }
    }

    final String addressText = defaultFarm != null
        ? "${defaultFarm['districts']?['district_name'] ?? ''}, "
          "${defaultFarm['states']?['state_name'] ?? ''} - "
          "${defaultFarm['pincode'] ?? ''}"
        : "Address not available";

    final double pricePerKg =
        (item['price_per_kg'] as num?)?.toDouble() ?? 0;

    final double availableQty =
        (item['available_weight'] as num?)?.toDouble() ?? 0;

    final List images = item['image_urls'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7FFF8),
      appBar: AppBar(
        title: Text(wasteName),
        backgroundColor: const Color(0xFFF7FFF8),
        elevation: 0,
      ),
      body: Column(
        children: [
          /// IMAGES
          AspectRatio(
            aspectRatio: 1.2,
            child: images.isNotEmpty
                ? PageView.builder(
                    itemCount: images.length,
                    itemBuilder: (_, i) {
                      return Image.network(
                        images[i],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _imageFallback(),
                      );
                    },
                  )
                : _imageFallback(),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    wasteName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    pricePerKg > 0
                        ? "₹$pricePerKg / kg"
                        : "Price not available",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Available: $availableQty kg",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const Divider(height: 32),

                  const Text(
                    "Farmer Details",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (farmer != null)
                    _infoRow(
                      "Name",
                      "${farmer['first_name'] ?? ''} ${farmer['last_name'] ?? ''}",
                    ),

                  _infoRow("Location", addressText),
                ],
              ),
            ),
          ),
        ],
      ),

      /// 🔥 SMART BOTTOM BAR
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: !isInCart
            ? ElevatedButton(
                onPressed: pricePerKg > 0 && availableQty > 0
                    ? () async {
                        setState(() {
                          quantity = 1;
                          isInCart = true;
                        });

                        await BuyerCartService().addToCart(
                          listing: widget.listing,
                          quantity: quantity,
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize:
                      const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Add to Cart",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              )
            : Row(
                children: [
                  /// QUANTITY CONTROL
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _qtyBtn(
                          icon: Icons.remove,
                          onTap: () async {
                            if (quantity <= 1) {
                              await BuyerCartService()
                                  .removeFromCart(
                                      widget.listing['id']);

                              setState(() {
                                quantity = 0;
                                isInCart = false;
                              });
                            } else {
                              setState(() => quantity--);
                              await BuyerCartService()
                                  .updateQuantityByListing(
                                listingId:
                                    widget.listing['id'],
                                quantity: quantity,
                                pricePerUnit: pricePerKg,
                              );
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12),
                          child: Text(
                            quantity.toString(),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        _qtyBtn(
                          icon: Icons.add,
                          onTap: quantity + 1 <= availableQty
                              ? () async {
                                  setState(() => quantity++);
                                  await BuyerCartService()
                                      .updateQuantityByListing(
                                    listingId:
                                        widget.listing['id'],
                                    quantity: quantity,
                                    pricePerUnit: pricePerKg,
                                  );
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// GO TO CART
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const BuyerCartScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize:
                            const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Go to Cart",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _qtyBtn({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 2),
          Text(value),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image, size: 40),
      ),
    );
  }
}



