const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { Resend } = require("resend");
const { createHash } = require("crypto");
const { defineSecret } = require("firebase-functions/params");
const { logger } = require("firebase-functions");

const META_ACCESS_TOKEN = defineSecret("META_ACCESS_TOKEN");
const META_PIXEL_ID = "1595105345684397";
const META_GRAPH_VERSION = "v27.0";

initializeApp();

// Mettez ici votre clé API gratuite obtenue sur resend.com
const resend = new Resend("");

exports.sendOrderEmail = onDocumentCreated("orders/{orderId}", async (event) => {
  const snapshot = event.data;
  if (!snapshot) return;

  const order = snapshot.data();
  const customer = order.customer || {};
  const email = customer.email;

  if (!email) return;

  const orderRef = order.orderRef || event.params.orderId;
  const total = order.totalCodMad || 0;
  const items = order.items || [];

  const itemsHtml = items.map((item) => `
    <tr>
      <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.productName} (${item.color}, Taille ${item.size})</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: center;">${item.quantity}</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: right;">${item.subtotalMad} MAD</td>
    </tr>
  `).join("");

  try {
    await resend.emails.send({
      from: "FYCO <onboarding@resend.dev>",
      to: email,
      subject: `Confirmation de votre commande FYCO [${orderRef}]`,
      html: `
        <div style="font-family: sans-serif; max-width: 600px; margin: auto; padding: 20px; background: #F9F6F0; color: #141211;">
          <h2 style="text-align: center; letter-spacing: 2px;">FYCO ATELIER</h2>
          <p>Bonjour <strong>${customer.fullName}</strong>,</p>
          <p>Merci pour votre commande ! Notre équipe va vous appeler très prochainement au <strong>${customer.phone}</strong> pour valider votre taille avant l'expédition.</p>
          
          <div style="background: white; padding: 15px; border-radius: 6px; border: 1px solid #E4DCD3; margin: 20px 0;">
            <p style="margin: 0; font-size: 12px; font-weight: bold; color: #6B6560;">CODE DE COMMANDE :</p>
            <h3 style="margin: 5px 0 0 0; letter-spacing: 1.5px;">${orderRef}</h3>
          </div>

          <table style="width: 100%; border-collapse: collapse; background: white; border-radius: 6px; overflow: hidden;">
            <thead>
              <tr style="background: #F1EBE1; text-align: left;">
                <th style="padding: 10px;">Article</th>
                <th style="padding: 10px; text-align: center;">Qté</th>
                <th style="padding: 10px; text-align: right;">Total</th>
              </tr>
            </thead>
            <tbody>
              ${itemsHtml}
            </tbody>
          </table>

          <h3 style="text-align: right; margin-top: 15px;">Total à régler au livreur : ${total} MAD</h3>
          <p style="font-size: 12px; color: #6B6560; text-align: center; margin-top: 30px;">Paiement en espèces à la livraison · FYCO Apparel Casablanca</p>
        </div>
      `,
    });
    console.log(`E-mail de confirmation envoyé avec succès à ${email}`);
  } catch (error) {
    console.error("Erreur lors de l'envoi de l'e-mail via Resend :", error);
  }
});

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
