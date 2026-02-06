import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RazorpayPaymentService {
  final SupabaseClient supabase = Supabase.instance.client;
  final Razorpay _razorpay = Razorpay();

  void initialize({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
  }) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, onError);
  }

  void dispose() {
    _razorpay.clear();
  }

  Future<void> startCheckout({
    required BuildContext context,
    required String firebaseUid,
    required Map<String, dynamic> address,
  }) async {
    try {
      final response = await supabase.functions.invoke(
        'create-razorpay-order',
        body: {
          'firebase_uid': firebaseUid,
        },
      );

      if (response.data == null) {
        throw Exception("Empty response from server");
      }

      // ✅ FINAL FIX: SAFELY DECODE RESPONSE
      final Map<String, dynamic> data = response.data is String
          ? jsonDecode(response.data)
          : Map<String, dynamic>.from(response.data);

      final String orderId = data['order_id'];
      final int amount = data['amount'];

      _openRazorpayCheckout(
        razorpayOrderId: orderId,
        amount: amount,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Checkout failed: $e")),
      );
    }
  }

  void _openRazorpayCheckout({
    required String razorpayOrderId,
    required int amount,
  }) {
    final options = {
      'key': 'rzp_test_S28F3N8VJ9688z',
      'amount': amount, // already in paise
      'currency': 'INR',
      'name': 'AgroTrade',
      'description': 'Order Payment',
      'order_id': razorpayOrderId,
      'theme': {'color': '#2E7D32'},
    };

    _razorpay.open(options);
  }
}
