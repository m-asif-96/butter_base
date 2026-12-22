/**
 * Butter Base — automatic order notifications.
 *
 * Requires the Firebase Blaze plan. Nothing here runs until deployed with:
 *   firebase deploy --only functions
 *
 * Secrets (set once, never commit them):
 *   firebase functions:secrets:set SMTP_USER      # e.g. orders@yourdomain or a Gmail address
 *   firebase functions:secrets:set SMTP_PASS      # Gmail "App password" (not your login password)
 *   firebase functions:secrets:set WA_TOKEN       # Meta WhatsApp Cloud API permanent token
 *   firebase functions:secrets:set WA_PHONE_ID    # WhatsApp Cloud API phone-number ID
 *
 * Plain config (functions/.env, not committed):
 *   ADMIN_EMAIL=owner@example.com
 *   ADMIN_WHATSAPP=923253962741
 *
 * Any channel whose settings are missing is skipped, so email can be enabled
 * before WhatsApp (or vice versa).
 *
 * WhatsApp note: messages to customers who have not messaged you in the last
 * 24h must use a Meta-approved template. Create templates named
 * `order_received` (params: name, order no, date, total) and
 * `order_status` (params: name, order no, status) in WhatsApp Manager.
 */
const { onDocumentCreated, onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { defineSecret } = require("firebase-functions/params");
const logger = require("firebase-functions/logger");
const nodemailer = require("nodemailer");

const SMTP_USER = defineSecret("SMTP_USER");
const SMTP_PASS = defineSecret("SMTP_PASS");
const WA_TOKEN = defineSecret("WA_TOKEN");
const WA_PHONE_ID = defineSecret("WA_PHONE_ID");
const SECRETS = [SMTP_USER, SMTP_PASS, WA_TOKEN, WA_PHONE_ID];

const REGION = "asia-south1";

const STATUS_TEXT = {
  confirmed: "confirmed ✅",
  baking: "being baked 🧁",
  delivered: "delivered 🎉",
  cancelled: "cancelled",
};

const rs = (n) => `Rs. ${Math.round(Number(n) || 0).toLocaleString("en-PK")}`;

/** 03XX-XXXXXXX -> 923XXXXXXXXX */
function intlPhone(raw) {
  const d = String(raw || "").replace(/[^0-9]/g, "");
  if (d.startsWith("0")) return `92${d.slice(1)}`;
  return d;
}

function escapeHtml(s) {
  return String(s ?? "").replace(/[&<>"']/g, (c) =>
    ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
}

function itemsText(order) {
  return (order.items || [])
    .map((i) => {
      const opts = [i.variantLabel, i.flavour].filter(Boolean).join(" • ");
      let line = `- ${i.nameSnapshot} x${i.quantity}${opts ? ` (${opts})` : ""} — ${rs(i.subtotal)}`;
      if (i.cakeMessage) line += `\n    On cake: "${i.cakeMessage}"`;
      if (i.customNote) line += `\n    Note: ${i.customNote}`;
      return line;
    })
    .join("\n");
}

function orderSummary(o) {
  return [
    `Order: ${o.orderNumber}`,
    `Customer: ${o.customerName} (${o.phone})`,
    `Address: ${[o.address, o.area, o.city].filter(Boolean).join(", ")}`,
    `Delivery: ${o.deliveryDate || "-"} ${o.deliverySlot || ""}`,
    `Payment: ${o.paymentMethod}`,
    o.giftNote ? `Gift note: ${o.giftNote}` : null,
    o.deliveryNote ? `Instructions: ${o.deliveryNote}` : null,
    "",
    itemsText(o),
    "",
    `Subtotal: ${rs(o.subtotal)}  Delivery: ${rs(o.deliveryFee)}  Total: ${rs(o.total)}`,
  ].filter((l) => l !== null).join("\n");
}

async function sendEmail({ to, subject, text }) {
  const user = SMTP_USER.value();
  const pass = SMTP_PASS.value();
  if (!user || !pass || !to) return;
  const transport = nodemailer.createTransport({
    service: "gmail",
    auth: { user, pass },
  });
  await transport.sendMail({
    from: `"Butter Base" <${user}>`,
    to,
    subject,
    text,
    html: `<pre style="font-family:inherit">${escapeHtml(text)}</pre>`,
  });
}

/** Sends a WhatsApp template message via Meta Cloud API. */
async function sendWhatsAppTemplate(toRaw, template, params) {
  const token = WA_TOKEN.value();
  const phoneId = WA_PHONE_ID.value();
  const to = intlPhone(toRaw);
  if (!token || !phoneId || !to) return;
  const res = await fetch(`https://graph.facebook.com/v20.0/${phoneId}/messages`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      messaging_product: "whatsapp",
      to,
      type: "template",
      template: {
        name: template,
        language: { code: "en" },
        components: [{
          type: "body",
          parameters: params.map((p) => ({ type: "text", text: String(p) })),
        }],
      },
    }),
  });
  if (!res.ok) logger.warn("WhatsApp send failed", res.status, await res.text());
}

/** Never let one failing channel block the others. */
async function settle(label, tasks) {
  const results = await Promise.allSettled(tasks);
  results.forEach((r, i) => {
    if (r.status === "rejected") logger.error(`${label} #${i} failed`, r.reason);
  });
}

exports.onOrderCreated = onDocumentCreated(
  { document: "orders/{orderNumber}", region: REGION, secrets: SECRETS },
  async (event) => {
    const o = event.data?.data();
    if (!o) return;
    const first = String(o.customerName || "").split(" ")[0];
    const summary = orderSummary(o);
    await settle("order-created", [
      // Owner alerts
      sendEmail({
        to: process.env.ADMIN_EMAIL,
        subject: `🛎️ New order ${o.orderNumber} — ${rs(o.total)} (${o.deliveryDate} ${o.deliverySlot})`,
        text: summary,
      }),
      sendWhatsAppTemplate(process.env.ADMIN_WHATSAPP, "order_received",
        [first, o.orderNumber, `${o.deliveryDate} ${o.deliverySlot}`, rs(o.total)]),
      // Customer confirmation
      sendEmail({
        to: o.email,
        subject: `Butter Base — we received your order ${o.orderNumber}`,
        text: `Assalam-o-Alaikum ${first},\n\nThank you for your order! We will confirm it shortly.\n\n${summary}\n\nQuestions? WhatsApp us at 0325-3962741.`,
      }),
      sendWhatsAppTemplate(o.phone, "order_received",
        [first, o.orderNumber, `${o.deliveryDate} ${o.deliverySlot}`, rs(o.total)]),
    ]);
  },
);

exports.onOrderStatusChanged = onDocumentUpdated(
  { document: "orders/{orderNumber}", region: REGION, secrets: SECRETS },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after || before.status === after.status) return;
    const statusText = STATUS_TEXT[after.status];
    if (!statusText) return;
    const first = String(after.customerName || "").split(" ")[0];
    await settle("order-status", [
      sendEmail({
        to: after.email,
        subject: `Butter Base — order ${after.orderNumber} is ${after.status}`,
        text: `Hi ${first},\n\nYour order ${after.orderNumber} is now ${statusText}.\n\nThank you for choosing Butter Base!`,
      }),
      sendWhatsAppTemplate(after.phone, "order_status",
        [first, after.orderNumber, statusText]),
    ]);
  },
);

exports.onCorporateInquiry = onDocumentCreated(
  { document: "corporate_inquiries/{id}", region: REGION, secrets: SECRETS },
  async (event) => {
    const q = event.data?.data();
    if (!q) return;
    await settle("corporate", [
      sendEmail({
        to: process.env.ADMIN_EMAIL,
        subject: `💼 Corporate inquiry — ${q.company} (${q.eventDate})`,
        text: Object.entries(q).map(([k, v]) => `${k}: ${v}`).join("\n"),
      }),
    ]);
  },
);
