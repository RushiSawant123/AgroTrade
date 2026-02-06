import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import Razorpay from "npm:razorpay@2.9.2";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const { firebase_uid } = await req.json();

    if (!firebase_uid) {
      return new Response(
        JSON.stringify({ error: "firebase_uid is required" }),
        { status: 400 }
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // 1️⃣ Get buyer by firebase uid
    const { data: buyer, error: buyerError } = await supabase
      .from("buyers")
      .select("id")
      .eq("firebase_uid", firebase_uid)
      .single();

    if (buyerError || !buyer) {
      return new Response(
        JSON.stringify({ error: "Buyer not found" }),
        { status: 400 }
      );
    }

    // 2️⃣ Get active cart
    const { data: cart, error: cartError } = await supabase
      .from("buyer_cart")
      .select("id")
      .eq("buyer_id", buyer.id)
      .eq("status", "active")
      .single();

    if (cartError || !cart) {
      return new Response(
        JSON.stringify({ error: "Active cart not found" }),
        { status: 400 }
      );
    }

    // 3️⃣ Get cart items
    const { data: items, error: itemsError } = await supabase
      .from("buyer_cart_items")
      .select("total_price")
      .eq("cart_id", cart.id);

    if (itemsError || !items || items.length === 0) {
      return new Response(
        JSON.stringify({ error: "Cart is empty" }),
        { status: 400 }
      );
    }

    const totalAmount = items.reduce(
      (sum, item) => sum + Number(item.total_price),
      0
    );

    // 4️⃣ Razorpay
    const razorpay = new Razorpay({
      key_id: Deno.env.get("RAZORPAY_KEY_ID")!,
      key_secret: Deno.env.get("RAZORPAY_KEY_SECRET")!,
    });

    // 🔴 CRITICAL FIX: SHORT RECEIPT (<= 40 chars)
    const receipt = `cart_${cart.id.slice(0, 16)}`;

    const order = await razorpay.orders.create({
      amount: Math.round(totalAmount * 100), // paise
      currency: "INR",
      receipt,
      payment_capture: 1,
    });

    return new Response(
      JSON.stringify({
        order_id: order.id,
        amount: order.amount,
      }),
      { status: 200 }
    );
  } catch (err) {
    console.error(err);
    return new Response(
      JSON.stringify({ error: "Failed to create Razorpay order", details: err }),
      { status: 400 }
    );
  }
});
