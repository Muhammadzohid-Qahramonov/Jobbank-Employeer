# Jobbank Usta — backend uchun vazifalar (8-bosqich)

**Sana:** 2026-11-30
**Asos:** 7-bosqich (`BACKEND_USTA_API_7.md`) swagger orqali tekshirildi. Bajarilganlari: `busy`/`timeout` kodlari, 410 (`offer_expired`), `subscription_required`, dashboard'dagi `subscription`, avatar (5 MB, HEIC/WEBP, `null`), `media[]`, `phone_masked`, `format=items`, swagger yangilanishi. Hammasi ilovaga ulandi, rahmat!
Quyida **yangi vazifa** va 7-bosqichdan **qolgan yoki tasdiqlanmagan** bandlar keltirilgan.
MyID bu ro'yxatga kirmaydi.

Barcha so'rovlar: `/api/mobile/v1`, Sanctum Bearer, javob `{success, message, data}`.

---

## Qisqacha

| # | Vazifa | Muhimlik | Holat |
|---|--------|----------|-------|
| 1 | Buyurtma holati o'zgarganda tegishli foydalanuvchilarga bildirishnoma + push | 🔴 | **Yangi** |
| 2 | Obuna tugashi haqida bildirishnoma + push | 🟡 | **Yangi** |
| 3 | `app-config` da usta ilovasi uchun `provider_app` bloki | 🔴 | 7-bosqichdan qolgan |
| 4 | Firebase konfiguratsiya fayllari va push `data` formati | 🔴 | 7-bosqichdan qolgan |
| 5 | Pusher kanal va hodisa nomlarini bitta ro'yxatga keltirish | 🟡 | 7-bosqichdan qolgan |
| 6 | Maxfiylik siyosati / "Biz haqimizda" matnlari va ochiq URL | 🟡 | Tasdiqlanmagan |
| 7 | Haftalik hisobot va jadval eslatmasini yoqish | 🟢 | Tasdiqlanmagan |
| 8 | Swagger'dagi kichik kamchiliklar | 🟢 | Qisman |

---

## 1. Buyurtma holati o'zgarganda bildirishnoma va push 🔴 (yangi)

**Talab:** buyurtma holati har safar o'zgarganda tegishli foydalanuvchilarga (mijozga va/yoki ustaga):
1. **bildirishnoma yozuvi** yaratilsin — ilova ichidagi ro'yxatda ko'rinadi (`GET /provider/notifications`, `GET /user/notifications`);
2. **FCM push** telefonga yuborilsin;
3. ilova ochiq bo'lsa, **Pusher hodisasi** yuborilsin.

Holatni o'zgartirgan tomonning o'ziga yuborilmaydi (masalan, usta qabul qilsa ustaning o'ziga push ketmaydi).

### Kimga nima yuboriladi

| Hodisa (kim qiladi) | Holat | Mijozga | Ustaga | `type` |
|---|---|---|---|---|
| Mijoz buyurtma berdi | `pending` | — | ✅ "Yangi buyurtma: {xizmat}" | `new_order` |
| Tezkor ariza taklif qilindi | `pending` | — | ✅ "Tezkor buyurtma! 60 soniya ichida javob bering" | `quick_order` |
| Usta qabul qildi | `accepted` | ✅ "Usta {ism} buyurtmangizni qabul qildi" | — | `order_accepted` |
| Tezkor arizani boshqa usta oldi | — | — | ✅ (taklif olgan boshqa ustalarga, jim push / Pusher) — ro'yxatdan olib tashlash uchun | `order_taken` |
| Usta yo'lga chiqdi / ishni boshladi | `on_the_way` | ✅ "Usta ishni boshladi" | — | `order_started` |
| Usta ishni yakunladi | `done` | ✅ "Buyurtma bajarildi — {summa} so'm. Ustani baholang" | — | `order_completed` |
| Usta rad etdi (qabuldan oldin) | `rejected` | ✅ "Usta band, boshqa usta qidirilmoqda" (yoki "boshqa usta tanlang") | — | `order_rejected` |
| Usta bekor qildi (qabuldan keyin) | `canceled` | ✅ "Usta buyurtmani bekor qildi: {sabab}" | — | `order_cancelled` |
| Mijoz bekor qildi | `canceled` | — | ✅ "Mijoz buyurtmani bekor qildi" | `order_cancelled` (bor) |
| Admin holatni o'zgartirdi | istalgan | ✅ | ✅ | `order_status` |
| Mijoz baho qoldirdi | — | — | ✅ "Yangi sharh: ★{baho}" | `new_review` (bor) |
| Chat xabari | — | ✅ / ✅ (qabul qiluvchiga) | | `chat_message` |

> Mijoz ilovasi (Jobbank-Mobile) uchun ham shu hodisalar kerak. Mijoz tomonidagi turlar nomi (`kind`: `master_assigned`, `order_completed`, …) mavjud bo'lsa, ularni saqlab qolish mumkin. Asosiysi — har bir hodisa uchun yozuv, push va real-vaqt hodisasi bir vaqtda yaratilsin.

### Push formati (FCM)

```json
{
  "notification": { "title": "Usta buyurtmani qabul qildi", "body": "Akmal K. · Kran almashtirish" },
  "data": {
    "type": "order_accepted",
    "notification_id": "9a1c…",
    "order_id": "2481",
    "order_number": "JB-2481",
    "status": "accepted"
  }
}
```
- `title/body` foydalanuvchi tilida (`users.language`, `device-token` dagi `lang`).
- `data` dagi barcha qiymatlar string bo'lsin (FCM talabi).
- Android: `priority: high`, kanal `orders`. Tezkor buyurtma uchun alohida kanal `quick_orders` (baland ovoz).
- iOS: `apns.payload.aps.sound = "default"`. Tezkor uchun `interruption-level: time-sensitive`.
- `order_taken` — **jim push** (faqat `data`, `content_available: true`). Ilova arizani ro'yxatdan o'chiradi, ekranda xabar chiqmaydi.

### Bildirishnoma yozuvi

`GET /provider/notifications` va `GET /user/notifications` dagi har bir element:
```json
{ "id": "9a1c…", "type": "order_accepted", "title": "…", "body": "…",
  "data": { "order_id": 2481, "order_number": "JB-2481", "status": "accepted" },
  "is_read": false, "created_at": "…" }
```

### Pusher

Ustaga `private-provider.{id}`, mijozga `private-user.{id}` kanalida, payload'i bildirishnoma yozuvi bilan bir xil hodisa. Hodisa nomlari uchun 5-bandga qarang.

---

## 2. Obuna tugashi haqida bildirishnoma 🟡 (yangi)

Usta ilovasining bosh sahifasida endi `dashboard.subscription` bo'yicha ogohlantirish chiqadi. Lekin usta ilovani ochmasa, buni bilmaydi.

**Kerak (cron, kuniga 1 marta):**
- obuna tugashiga **3 kun** va **1 kun** qolganda: `type: subscription_expiring`, `data: {days_left, expires_at, plan_title}`;
- obuna tugaganda: `type: subscription_expired`.

Bildirishnoma yozuvi va push birga yuborilsin, kuniga bir martadan ko'p emas.

---

## 3. `app-config` da `provider_app` bloki 🔴 (7-bosqichdan qolgan)

Swagger'dagi `GET /public/app-config` misolida faqat yuqori darajadagi `android` / `ios` bor, do'kon havolasi esa **mijoz ilovasiniki** (`uz.jobbank.app`). Usta ilovasi `provider_app` blokini o'qiydi. U bo'lmasa usta ilovasida majburiy yangilash ishlamaydi. Mijoz ilovasining versiyalarini ishlatib bo'lmaydi.

**Kerak:**
```json
"provider_app": {
  "android": { "min_version": "1.0.0", "latest_version": "1.0.0", "store_url": "https://play.google.com/store/apps/details?id=<usta ilovasi paketi>" },
  "ios":     { "min_version": "1.0.0", "latest_version": "1.0.0", "store_url": "https://apps.apple.com/app/<usta ilovasi id>" }
},
"support": { "phone": "+998…", "telegram": "@…", "email": "…" },
"terms_url": "https://jobbank.uz/provider-terms",
"privacy_url": "https://jobbank.uz/privacy"
```
- Usta ilovasining joriy versiyasi `1.0.0` (build 12). `min_version` ni undan baland qo'ymang.
- Swagger'dagi misol shu formatga yangilansin.
- Ilova hozircha yuqori darajadagi `support_phone`, `telegram`, `support_email` ni ham o'qiydi.

---

## 4. Firebase fayllari va push `data` formati 🔴 (7-bosqichdan qolgan)

1-band ishlashi uchun ilovaga Firebase ulanishi kerak. Backend push yuborayotgan **o'sha Firebase loyihasidan**:
- `google-services.json` — Android, usta ilovasining paket nomi bilan;
- `GoogleService-Info.plist` — iOS, usta ilovasining bundle ID'si bilan;
- iOS uchun APNs kaliti (`.p8`) Firebase konsoliga yuklangan bo'lishi kerak.

Shuningdek, push `data` dagi tur kaliti **har joyda `type`** bo'lsin. Swagger'ning ba'zi joylarida `kind` uchraydi (`kind=service_available`). Ikkalasi bo'lsa ham mayli, lekin `type` majburiy.

---

## 5. Pusher kanal va hodisa nomlari 🟡 (7-bosqichdan qolgan)

Hozir ma'lumot uch joyda uch xil:
- **`BACKEND_DONE_6.md`:** `private-provider.{id}`, hodisalar `order.offered`, `order.taken`, `notification.created`;
- **`GET /websocket/config` sxemasi:** `channels.provider = "provider.123"`, `events = [new_order, new_tezkor_order, tezkor_order_accepted, order_status_updated, order_removed]`;
- **o'sha endpoint tavsifi:** `order_taken` va `order_status_reminder` ham tilga olingan, lekin sxemada yo'q.

**Kerak:** bitta rasmiy ro'yxat (swagger'da yoki shu faylga javobda):

| Hodisa nomi | Kanal | Qachon | Payload misoli |
|---|---|---|---|
| … | `private-provider.{id}` | … | `{ … }` |

- Kanal nomi aniq yozilsin: `private-provider.{id}` yoki `provider.{id}` (private prefiks bilanmi?).
- `websocket/auth` uchun `channel_name` qanday bo'lishi ko'rsatilsin.
- Har bir hodisa uchun haqiqiy payload misoli berilsin.
- 1-banddagi yangi hodisalar ham shu ro'yxatga kiritilsin.

---

## 6. Maxfiylik siyosati va "Biz haqimizda" 🟡 (tasdiqlanmagan)

Swagger'da `GET /public/pages/{slug}` (`provider-terms | privacy | about`) bor, matn yo'q bo'lsa 404 qaytadi. `privacy` va `about` matnlari bazaga kiritilganini tasdiqlang (3 tilda).
Google Play / App Store uchun maxfiylik siyosatining **ochiq veb sahifasi** ham kerak (`privacy_url`, 3-band).

---

## 7. Haftalik hisobot va jadval eslatmasi 🟢 (tasdiqlanmagan)

`PROVIDER_WEEKLY_REPORT_ENABLED` va `PROVIDER_SCHEDULE_REMINDER_ENABLED` yoqilganmi? FCM ulangach (4-band), avval test ustada sinab, keyin productionda yoqish so'raladi.

---

## 8. Swagger'dagi kichik kamchiliklar 🟢

- `GET /provider/dashboard` — 200 javobning sxemasi va misoli yo'q, faqat matnli tavsif bor. Misol qo'shilsin (`subscription` obyekti bilan).
- `GET /provider/orders` — sxemada faqat `data[]` ko'rsatilgan. `?format=items` varianti (`data.items[]`, `data.pagination`, `meta`) ham sxemaga qo'shilsin.
- `GET /provider/notifications` — sxemada faqat eskirgan `notifications` kaliti bor. `items` qo'shilsin.
