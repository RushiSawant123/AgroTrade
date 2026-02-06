import 'dart:async';
import 'package:flutter/material.dart';

import '../buyer_bottom_nav.dart';

class OrderFailureScreen extends StatefulWidget {
  final String? orderId;

  const OrderFailureScreen({
    super.key,
    this.orderId,
  });

  @override
  State<OrderFailureScreen> createState() => _OrderFailureScreenState();
}

class _OrderFailureScreenState extends State<OrderFailureScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    // ⏳ 5-second progress animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    // 🔁 Redirect to Cart after 5 seconds
    Timer(const Duration(seconds: 5), () {
  if (!mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => const BuyerBottomNav(initialIndex: 1), // 👈 CART TAB
    ),
    (route) => false,
  );
});

  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔴 Top loading bar
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return LinearProgressIndicator(
                  value: _controller.value,
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.red,
                  minHeight: 5,
                );
              },
            ),

            const Spacer(),

            // ❌ Failure icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFDECEA),
              ),
              child: const Icon(
                Icons.cancel,
                size: 120,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Payment Failed",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Something went wrong with your payment.\nPlease try again",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),

            if (widget.orderId != null) ...[
              const SizedBox(height: 16),
              Text(
                "Order ID: ${widget.orderId}",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const Spacer(),
          ],
        ),
      ),
    );
  }
}
