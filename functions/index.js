const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { createHash } = require("crypto");
const { defineSecret } = require("firebase-functions/params");
const { logger } = require("firebase-functions");

const META_ACCESS_TOKEN = defineSecret("META_ACCESS_TOKEN");
const META_PIXEL_ID = "1595105345684397";
const META_GRAPH_VERSION = "v27.0";

initializeApp();

// Sends completed COD orders to Meta Conversions API.
// The event_id matches the browser Pixel Purchase event ID (the FYCO order code).
function sha256(value) {
  return createHash("sha256").update(String(value).trim().toLowerCase()).digest("hex");
}

exports.sendMetaPurchase = onDocumentCreated(
  { document: "orders/{orderId}", secrets: [META_ACCESS_TOKEN] },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const order = snapshot.data();
    const customer = order.customer || {};
    const eventId = order.metaEventId || order.orderRef || event.params.orderId;
    const localPhone = String(customer.phone || "").replace(/[^0-9]/g, "");
    const phone = localPhone.startsWith("0") ? `212${localPhone.slice(1)}` : localPhone;
    const email = String(customer.email || "").trim().toLowerCase();
    const fullName = String(customer.fullName || "").trim().split(/\\s+/);
    const firstName = fullName.shift() || "";
    const lastName = fullName.join(" ");

    const userData = {
      client_user_agent: order.metaUserAgent || undefined,
      fbp: order.metaFbp || undefined,
      fbc: order.metaFbc || undefined,
      ph: phone ? [sha256(phone)] : undefined,
      em: email ? [sha256(email)] : undefined,
      fn: firstName ? [sha256(firstName)] : undefined,
      ln: lastName ? [sha256(lastName)] : undefined,
    };

    const contents = (Array.isArray(order.items) ? order.items : []).map((item) => ({
      id: String(item.productId || item.productName || "fyco-product"),
      quantity: Number(item.quantity || 1),
      item_price: Number(item.priceMad || 0),
    }));

    const payload = {
      data: [{
        event_name: "Purchase",
        event_time: Math.floor((order.createdAt && order.createdAt.toMillis
          ? order.createdAt.toMillis()
          : Date.now()) / 1000),
        event_id: String(eventId),
        event_source_url: order.metaEventSourceUrl || "https://fyco-wear.com/",
        action_source: "website",
        user_data: userData,
        custom_data: {
          currency: "MAD",
          value: Number(order.totalCodMad || order.totalAmount || 0),
          content_type: "product",
          content_ids: contents.map((item) => item.id),
          contents,
          num_items: contents.reduce((sum, item) => sum + item.quantity, 0),
          order_id: String(order.orderRef || event.params.orderId),
        },
      }],
    };

    // No customer address is sent to Meta; only hashed matching fields and browser IDs.
    try {
      const response = await fetch(
        `https://graph.facebook.com/${META_GRAPH_VERSION}/${META_PIXEL_ID}/events?access_token=${encodeURIComponent(META_ACCESS_TOKEN.value())}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(payload),
        },
      );
      const result = await response.json();
      if (!response.ok || result.error) {
        logger.error("Meta CAPI Purchase rejected", { orderId: event.params.orderId, result });
        return;
      }
      logger.info("Meta CAPI Purchase accepted", {
        orderId: event.params.orderId,
        eventsReceived: result.events_received,
        fbtraceId: result.fbtrace_id,
        messages: result.messages || [],
      });
    } catch (error) {
      logger.error("Meta CAPI Purchase request failed", {
        orderId: event.params.orderId,
        error: error.message,
      });
    }
  },
);
