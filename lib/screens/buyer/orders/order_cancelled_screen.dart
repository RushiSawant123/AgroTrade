import 'dart:async';
import 'package:flutter/material.dart';

class OrderCancelledScreen extends StatefulWidget {
  final String orderId;

  const OrderCancelledScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderCancelledScreen> createState() => _OrderCancelledScreenState();
}

class _OrderCancelledScreenState extends State<OrderCancelledScreen> {
  double _progress = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    const totalDuration = 5; // seconds
    int elapsed = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      elapsed++;
      setState(() {
        _progress = elapsed / totalDuration;
      });

      if (elapsed >= totalDuration) {
        timer.cancel();
        _goBack();
      }
    });
  }

  void _goBack() {
    Navigator.pop(context); // back to OrderDetailsScreen
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔴 Top Progress Bar
            LinearProgressIndicator(
              value: _progress,
              minHeight: 6,
              backgroundColor: Colors.red.shade100,
              valueColor:
                  AlwaysStoppedAnimation<Color>(Colors.red.shade600),
            ),

            const SizedBox(height: 60),

            Icon(
              Icons.cancel,
              size: 96,
              color: Colors.red.shade600,
            ),

            const SizedBox(height: 24),

            const Text(
              "Order Cancelled",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 12),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "Your order has been cancelled successfully.\n\n"
                "Your refund will be initiated within\n1–2 business days.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
            ),

            const Spacer(),

            Text(
              "Redirecting...",
              style: TextStyle(
                color: Colors.red.shade400,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
