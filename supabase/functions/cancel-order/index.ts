import { serve } from "https://deno.land/std@0.192.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    console.log("🚀 cancel-order invoked");

    if (req.method !== "POST") {
      return new Response("Method not allowed", { status: 405 });
    }

    const { order_id, firebase_uid } = await req.json();

    if (!order_id || !firebase_uid) {
      return new Response(
        JSON.stringify({ error: "Missing fields" }),
        { status: 400 }
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // ================= BUYER =================
    const { data: buyer } = await supabase
      .from("buyers")
      .select("id")
      .eq("firebase_uid", firebase_uid)
      .single();

    if (!buyer) {
      return new Response(
        JSON.stringify({ error: "Buyer not found" }),
        { status: 403 }
      );
    }

    // ================= ORDER =================
    const { data: order } = await supabase
      .from("orders")
      .select("id, status")
      .eq("id", order_id)
      .eq("buyer_id", buyer.id)
      .single();

    if (!order) {
      return new Response(
        JSON.stringify({ error: "Order not found" }),
        { status: 404 }
      );
    }

    // 🔐 Idempotency guard
    if (order.status !== "placed") {
      console.log("⚠️ Order already processed, skipping");
      return new Response(JSON.stringify({ success: true }), { status: 200 });
    }

    // ================= CANCEL ORDER ITEMS =================
    await supabase
      .from("order_items")
      .update({
        status: "cancelled",
        cancelled_at: new Date().toISOString(),
      })
      .eq("order_id", order_id)
      .eq("status", "placed");

    // ================= CANCEL ORDER =================
    await supabase
      .from("orders")
      .update({
        status: "cancelled",
        refund_status: "pending",
      })
      .eq("id", order_id);

    console.log("✅ Order cancelled (stock handled by DB)");

    return new Response(
      JSON.stringify({ success: true }),
      { status: 200 }
    );
  } catch (err) {
    console.error("🔥 CANCEL ORDER ERROR:", err);
    return new Response(
      JSON.stringify({ error: "Unable to cancel order" }),
      { status: 500 }
    );
  }
});
