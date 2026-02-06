import { serve } from "https://deno.land/std@0.192.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { crypto } from "https://deno.land/std@0.192.0/crypto/mod.ts";

serve(async (req) => {
  try {
    if (req.method !== "POST") {
      return new Response(
        JSON.stringify({ error: "Method not allowed" }),
        { status: 405 }
      );
    }

    const {
      razorpay_order_id,
      razorpay_payment_id,
      razorpay_signature,
      firebase_uid,
      cart_id,
      address_id,
    } = await req.json();

    if (
      !razorpay_order_id ||
      !razorpay_payment_id ||
      !razorpay_signature ||
      !firebase_uid ||
      !cart_id
    ) {
      return new Response(
        JSON.stringify({ success: false, error: "Missing fields" }),
        { status: 400 }
      );
    }

    /* ---------- VERIFY RAZORPAY SIGNATURE ---------- */
    const secret = Deno.env.get("RAZORPAY_KEY_SECRET");
    if (!secret) {
      throw new Error("Razorpay secret missing");
    }

    const data = `${razorpay_order_id}|${razorpay_payment_id}`;
    const key = await crypto.subtle.importKey(
      "raw",
      new TextEncoder().encode(secret),
      { name: "HMAC", hash: "SHA-256" },
      false,
      ["sign"]
    );

    const signature = await crypto.subtle.sign(
      "HMAC",
      key,
      new TextEncoder().encode(data)
    );

    const generatedSignature = Array.from(new Uint8Array(signature))
      .map((b) => b.toString(16).padStart(2, "0"))
      .join("");

    if (generatedSignature !== razorpay_signature) {
      return new Response(
        JSON.stringify({ success: false, error: "Invalid signature" }),
        { status: 400 }
      );
    }

    /* ---------- SUPABASE CLIENT ---------- */
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    /* ---------- GET BUYER ---------- */
    const { data: buyer, error: buyerError } = await supabase
      .from("buyers")
      .select("id")
      .eq("firebase_uid", firebase_uid)
      .single();

    if (buyerError || !buyer) {
      throw new Error("Buyer not found");
    }

    /* ---------- GET CART ---------- */
    const { data: cart, error: cartError } = await supabase
      .from("buyer_cart")
      .select("*")
      .eq("id", cart_id)
      .eq("status", "active")
      .single();

    if (cartError || !cart) {
      throw new Error("Active cart not found");
    }

    /* ---------- GET CART ITEMS WITH FARMER ---------- */
    const { data: cartItems, error: itemsError } = await supabase
      .from("buyer_cart_items")
      .select(`
        id,
        quantity,
        unit,
        price_per_unit,
        total_price,
        listing_id,
        listings (
          farmer_id
        )
      `)
      .eq("cart_id", cart.id);

    if (itemsError || !cartItems || cartItems.length === 0) {
      throw new Error("Cart is empty");
    }

    /* ---------- CALCULATE TOTAL ---------- */
    const totalAmount = cartItems.reduce(
      (sum, item) => sum + Number(item.total_price),
      0
    );

    /* ---------- CREATE ORDER ---------- */
    const { data: order, error: orderError } = await supabase
      .from("orders")
      .insert({
        buyer_id: buyer.id,
        cart_id: cart.id,
        address_id: address_id ?? null,
        total_amount: totalAmount,
        status: "placed",
        payment_status: "paid",
      })
      .select()
      .single();

    if (orderError || !order) {
      throw new Error("Failed to create order");
    }

    /* ---------- INSERT ORDER ITEMS (WITH farmer_id) ---------- */
    const orderItemsPayload = cartItems.map((item) => ({
      order_id: order.id,
      listing_id: item.listing_id,
      farmer_id: item.listings.farmer_id, // ✅ CORE FIX
      quantity: item.quantity,
      unit: item.unit,
      price_per_unit: item.price_per_unit,
      total_price: item.total_price,
      status: "placed",
    }));

    const { error: orderItemsError } = await supabase
      .from("order_items")
      .insert(orderItemsPayload);

    if (orderItemsError) {
      throw new Error("Failed to insert order items");
    }

    /* ---------- REDUCE LISTING AVAILABLE WEIGHT ---------- */
for (const item of cartItems) {
  const { data: listing, error: listingError } = await supabase
    .from("listings")
    .select("available_weight")
    .eq("id", item.listing_id)
    .single();

  if (listingError || !listing) {
    throw new Error("Listing not found for quantity update");
  }

  const newAvailable =
    Number(listing.available_weight) - Number(item.quantity);

  if (newAvailable < 0) {
    throw new Error("Insufficient available quantity");
  }

  const { error: updateError } = await supabase
    .from("listings")
    .update({ available_weight: newAvailable })
    .eq("id", item.listing_id);

  if (updateError) {
    throw new Error("Failed to update listing quantity");
  }
}


    /* ---------- CLEAR CART ---------- */
    await supabase
      .from("buyer_cart_items")
      .delete()
      .eq("cart_id", cart.id);

    await supabase
      .from("buyer_cart")
      .update({ status: "completed" })
      .eq("id", cart.id);

    /* ---------- RESPONSE ---------- */
    return new Response(
      JSON.stringify({
        success: true,
        order_id: order.id,
      }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    console.error("VERIFY ERROR:", error);
    return new Response(
      JSON.stringify({
        success: false,
        error: String(error),
      }),
      { status: 500 }
    );
  }
});
