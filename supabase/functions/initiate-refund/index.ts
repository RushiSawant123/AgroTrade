import { serve } from "https://deno.land/std@0.192.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    if (req.method !== "POST") {
      return new Response(
        JSON.stringify({ error: "Method not allowed" }),
        { status: 405 }
      );
    }

    const { order_id } = await req.json();

    if (!order_id) {
      return new Response(
        JSON.stringify({ success: false, error: "order_id is required" }),
        { status: 400 }
      );
    }

    // ---------- SUPABASE CLIENT (SERVICE ROLE) ----------
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // ---------- STEP 1: CHECK REFUND ELIGIBILITY ----------
    const { data: eligibility, error: eligibilityError } =
      await supabase.rpc("is_order_refund_eligible", {
        p_order_id: order_id,
      });

    if (eligibilityError || eligibility !== true) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "Order not eligible for refund",
        }),
        { status: 400 }
      );
    }

    // ---------- STEP 2: FETCH PAYMENT ----------
    const { data: payment, error: paymentError } = await supabase
      .from("payments")
      .select("*")
      .eq("order_id", order_id)
      .single();

    if (paymentError || !payment) {
      throw new Error("Payment not found");
    }

    // Idempotency check
    if (payment.refund_status) {
      return new Response(
        JSON.stringify({
          success: true,
          refund_id: payment.refund_id,
          refund_status: payment.refund_status,
        }),
        { status: 200 }
      );
    }

    const razorpayPaymentId = payment.razorpay_payment_id;
    if (!razorpayPaymentId) {
      throw new Error("Razorpay payment ID missing");
    }

    // ---------- STEP 3: CALL RAZORPAY REFUND API ----------
    const keyId = Deno.env.get("RAZORPAY_KEY_ID")!;
    const keySecret = Deno.env.get("RAZORPAY_KEY_SECRET")!;
    const authHeader = "Basic " + btoa(`${keyId}:${keySecret}`);

    const refundAmountPaise = Math.round(Number(payment.amount) * 100);

    const razorpayResponse = await fetch(
      `https://api.razorpay.com/v1/payments/${razorpayPaymentId}/refund`,
      {
        method: "POST",
        headers: {
          Authorization: authHeader,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          amount: refundAmountPaise,
          notes: {
            reason: "Buyer cancelled order",
            order_id,
          },
        }),
      }
    );

    const refundData = await razorpayResponse.json();

    if (!razorpayResponse.ok) {
      throw new Error(
        refundData?.error?.description || "Razorpay refund failed"
      );
    }

    // ---------- STEP 4: STORE REFUND DATA ----------
    await supabase.from("payments").update({
      refund_id: refundData.id,
      refund_status: refundData.status || "initiated",
      refund_amount: Number(payment.amount),
      refunded_at: new Date().toISOString(),
      refund_reason: "Buyer cancelled order",
      status: "refunded",
    }).eq("id", payment.id);

    await supabase.from("orders").update({
      refund_status: "pending",
    }).eq("id", order_id);

    // ---------- SUCCESS RESPONSE ----------
    return new Response(
      JSON.stringify({
        success: true,
        refund_id: refundData.id,
        refund_status: refundData.status,
      }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    console.error("REFUND ERROR:", error);

    return new Response(
      JSON.stringify({
        success: false,
        error: String(error),
      }),
      { status: 500 }
    );
  }
});
