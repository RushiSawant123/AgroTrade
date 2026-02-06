import 'dart:async';
import 'package:flutter/material.dart';

import '../buyer_bottom_nav.dart';


class OrderSuccessScreen extends StatefulWidget {
  final String orderId;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    // 5 second progress animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    // Redirect after 5 seconds
    Timer(const Duration(seconds: 5), () {
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(
    builder: (_) => const BuyerBottomNav(),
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
            // 🔄 Top loading bar
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return LinearProgressIndicator(
                  value: _controller.value,
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.green,
                  minHeight: 5,
                );
              },
            ),

            const Spacer(),

            // ✅ Success icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE8F5E9),
              ),
              child: const Icon(
                Icons.check_circle,
                size: 120,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Payment Successful",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Your order has been confirmed.\nWill be delivered soon",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),

            const SizedBox(height: 16),

            Text(
              "Order ID: ${widget.orderId}",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}
