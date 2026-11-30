# Jobbank Usta — backend uchun vazifalar (10-bosqich)

**Sana:** 2026-11-30
**Bog'liq:** 9-bosqich (`BACKEND_USTA_API_9.md` — profildagi reyting xatosi, 8-bosqichni tasdiqlash) hali ochiq.
Firebase / Play Market / App Store ishlari bu ro'yxatga kirmaydi — ularni mobil jamoa bajaradi.

Barcha so'rovlar: `/api/mobile/v1`, Sanctum Bearer, javob `{success, message, data}`.

---

## Qisqacha

| # | Vazifa | Muhimlik |
|---|--------|----------|
| 1 | Usta bir vaqtda faqat **1 ta** faol buyurtma oladi; band ustaga buyurtma berib bo'lmaydi | 🔴 |
| 2 | Buyurtmadagi mijoz ismi (`full_name`) usta ilovasiga kelmaydi | 🔴 |
| 3 | Chatda yangi xabar kelganda push va bildirishnoma | 🔴 |
| 4 | Ustalar qidiruvida reyting kelmaydi | 🔴 |
| 5 | Usta sharhlarida mijoz rasmlari va avatari | 🟡 |
| 6 | Chat: mijoz avatari, suhbatni o'chirish | 🟢 |
| 7 | Xabar yuborishda `client_id` (takror xabar bo'lmasligi) | 🟢 |
| 8 | `GET /user/chats` — usta uchun javob formati | 🟢 |

---

## 1. Usta bir vaqtda faqat 1 ta faol buyurtma oladi 🔴

**Qoida:** ustaning faol buyurtmasi bor ekan (holati `accepted`, `in_conversation` yoki `on_the_way`), unga yangi buyurtma tushmasligi va mijozlar unga buyurtma bera olmasligi kerak. Faol buyurtma `done`, `canceled` yoki `rejected` bo'lgach — usta yana bo'sh.

**Hozirgi muammo:** band ustaning profiliga kirib (ustalar ro'yxati / qidiruv → usta profili → xizmat) unga yana buyurtma berish mumkin. Tizim buni to'xtatmayapti.

**Kerak:**

1. **Qabul qilishni bloklash** — usta ilovasidan:
   - `POST /provider/orders/{id}/status` (`status=accepted`) va `POST /tezkor/orders/{id}/accept`: ustada faol buyurtma bo'lsa → `409`:
     ```json
     { "success": false, "code": "provider_busy",
       "message": "Sizda tugallanmagan buyurtma bor. Avval uni yakunlang.",
       "data": { "active_order": { "id": 2481, "number": "JB-2481", "status": "on_the_way" } } }
     ```
2. **Taqsimlashda o'tkazib yuborish:**
   - Yangi oddiy buyurtma ham, tezkor ariza ham **band ustaga taklif qilinmasin** (taklif yozuvi, push, Pusher hodisasi ketmasin).
   - `GET /tezkor/orders/available` band ustaga bo'sh ro'yxat qaytarsin, `meta.provider_busy = true` bilan.
   - `GET /provider/orders` dagi `pending` (yangi so'rovlar) — usta band paytda yangilari qo'shilmasin.
3. **Mijoz tomonidan buyurtma berishni bloklash:**
   - `POST /user/services/{service_id}/order`, `POST /public/services/{id}/order` (mehmon), va boshqa "aniq ustaga buyurtma" endpointlari: usta band bo'lsa → `409`, `code: "provider_busy"`, `message`: "Usta hozir boshqa buyurtmada. Keyinroq urinib ko'ring yoki boshqa ustani tanlang."
   - Ustalar ro'yxati / qidiruv (`GET /public/providers`), usta profili (`GET /public/providers/{id}`), xizmatlar (`GET /public/services`, `GET /public/services/{id}`) javoblariga **`is_busy: true|false`** qo'shilsin — mijoz ilovasi "Band" belgisini ko'rsatib, buyurtma tugmasini o'chiradi. Mavjud `is_available` maydoni bo'lsa, u ham band holatni hisobga olsin.
   - Mavjud "usta bo'shaganda xabar berish" (`POST /user/services/{id}/notify`) — usta faol buyurtmani yakunlaganda shu obunachilarga push ketsin.
4. **Poyga holati:** ikki so'rov bir vaqtda kelsa ham usta ikkita faol buyurtmaga ega bo'lib qolmasin (tranzaksiya / qulf bilan tekshirish).
5. **Dashboard:** `GET /provider/dashboard` ga `active_order` (yo'q bo'lsa `null`): `{ id, number, status }` — usta ilovasi "Avval joriy buyurtmani yakunlang" ogohlantirishini ko'rsatadi.

> Admin paneldan buyurtma biriktirilsa ham shu qoida amal qilsin (yoki admin uchun ogohlantirish chiqsin).

---

## 2. Buyurtmadagi mijoz ismi usta ilovasiga kelmaydi 🔴

**Muammo:** mijoz buyurtma berayotganda formada ismini (F.I.Sh) kiritadi, lekin usta ilovasida bu ism ko'rinmaydi — buyurtma kartasi, buyurtma tafsiloti, chat va "Xabarlar" ro'yxatida "Mijoz" deb chiqyapti. Ilova hozir `user.full_name` ni o'qiydi; u bo'sh keladi (yoki mehmon buyurtmasida `user` umuman yo'q).

**Kerak — quyidagi javoblarning har bir buyurtmasida mijoz ismi:**
- `GET /provider/orders`, `GET /provider/orders/{id}`, `POST .../status` javobi;
- `GET /tezkor/orders/available`, tezkor `accept` javobi;
- `GET /user/chats` → `peer.full_name`;
- push va Pusher hodisalaridagi buyurtma ma'lumoti.

**Format (tavsiya):**
```json
"client_name": "Dilnoza Rahimova",
"user": { "id": 77, "full_name": "Dilnoza Rahimova", "avatar": null, "phone": "…", "phone_masked": "…" }
```
- `client_name` — buyurtmaga kiritilgan ism (bo'lmasa — akkaunt ismi `user.full_name`).
- Mehmon buyurtmasida (`user` yo'q) ham `client_name` to'ldirilsin.
- `user.full_name` bo'sh bo'lmasin: akkauntda ism yo'q bo'lsa — buyurtmadagi ism.

---

## 3. Chatda yangi xabar kelganda push va bildirishnoma 🔴

**Muammo:** mijoz yoki usta chatda (`POST /user/orders/{id}/messages`) xabar yozganda ikkinchi tomonga hech qanday bildirishnoma kelmayapti.

**Kerak — har bir yangi xabarda qabul qiluvchiga (yuboruvchining o'ziga emas):**

1. **FCM push:**
   ```json
   {
     "notification": { "title": "Dilnoza Rahimova", "body": "Domofon kodi 34#, 5-qavat" },
     "data": {
       "type": "chat_message",
       "order_id": "2481",
       "order_number": "JB-2481",
       "message_id": "9812",
       "sender_id": "355"
     }
   }
   ```
   - `title` — yuboruvchining ismi, `body` — xabar matni (100 belgigacha). Rasm bo'lsa — "📷 Rasm" (foydalanuvchi tilida).
   - `data` qiymatlari string bo'lsin. Push bosilganda ilova `order_number` bo'yicha chatni ochadi.
   - Bitta suhbat xabarlari guruhlansin: Android `tag` va iOS `thread-id` = `chat_{order_id}`.
   - Qabul qiluvchi suhbatni hozir ochib turgan bo'lsa (`POST .../messages/read` so'nggi ~30 soniyada chaqirilgan) push yuborilmasa ham bo'ladi (ixtiyoriy).
2. **Ilova ichidagi bildirishnoma yozuvi** — ixtiyoriy (umumiy ro'yxatni to'ldirib yubormasligi uchun faqat push + o'qilmaganlar soni yetarli). Qaysi yo'l tanlanganini yozing.
3. **Real-vaqt (Pusher)** — qabul qiluvchi kanaliga va `private-order.{id}` ga `message.sent`, payload — xabar obyekti (`id, text, files, sender_id, sender_type, created_at, client_id, is_read`).
4. **O'qilganlik:** usta ilovasi o'z xabarlarida ✓ / ✓✓ ko'rsatadi — `is_read` (yoki `read_at`) qabul qiluvchi `POST .../messages/read` chaqirgach `true` bo'lishi kerak.
5. **O'qilmaganlar soni:** `GET /user/chats` → `unread_count` (to'g'riligini tasdiqlang); `GET /provider/dashboard` → `unread_messages` (jami).

> Swagger'da "`chat_message` push boshqa tomonga yuboriladi" deyilgan, lekin amalda kelmayapti. Ikkala yo'nalishni (usta → mijoz, mijoz → usta) tekshiring.

---

## 4. Ustalar qidiruvida reyting kelmaydi 🔴

**So'rov:**
```
GET https://jobbank.uz/api/mobile/v1/public/providers?keywords=Muhammadzohid+Qahramonov&per_page=50
```
**Muammo:** natijadagi usta ma'lumotlarida reyting yo'q (yoki `0`), holbuki ustaga baho berilgan — `GET /provider/reviews/summary` da reyting va sharhlar bor.

**Kerak:**
- Har bir elementda `average_rating`, `reviews_count`, `orders_count` — `GET /provider/reviews/summary` bilan **bir xil**, bitta manbadan (9-bosqich 1-band bilan birga tuzatilsin).
- `GET /public/providers/{id}` → `provider.statistics.average_rating`, `reviews_count`, `rating_breakdown` ham shu qiymatlar.
- Qidiruv keshlangan bo'lsa — yangi sharh kelganda tozalansin; `sort=rating` shu maydon bo'yicha ishlasin.

---

## 5. Usta sharhlarida mijoz rasmlari va avatari 🟡

Usta ilovasi sharhga biriktirilgan rasmlarni ko'rsatadi (bosilsa — to'liq ekranda). Swagger'da `GET /public/providers/{id}/reviews` da `images: ["https://…/reviews/a.jpg"]` bor.

**Kerak — xuddi shu format usta endpointlarida:**
- `GET /provider/reviews` va `GET /provider/services/{id}/reviews` — har bir sharhda `images: [url, …]` (bo'lmasa `[]`).
- Sharhdagi `user.avatar` (yo'q bo'lsa `null`, `ui-avatars.com` havolasi emas).
- Iloji bo'lsa kichik nusxa: `images: [{ "url": "…", "thumb_url": "…" }]` (ilova ikkala formatni o'qiydi).

---

## 6. Chat: mijoz avatari va suhbatni o'chirish 🟢

- `GET /user/chats` → `peer.avatar`, buyurtma javoblarida `user.avatar` — yo'q bo'lsa `null`.
- **Suhbatni o'chirish:** usta ilovasida suhbatni bosib turib "O'chirish" mumkin; hozircha faqat shu qurilmada yashiriladi. Server tomonida (ixtiyoriy):
  ```
  DELETE /user/chats/{order_id}   → faqat shu foydalanuvchi uchun ("delete for me")
  ```
  `GET /user/chats` yashirilgan suhbatni yangi xabar kelguncha qaytarmasin.

---

## 7. Xabar yuborishda `client_id` 🟢

Usta ilovasi xabarni darhol "yuborilmoqda" holatida ko'rsatadi va `{ "text": "…", "client_id": "local-…" }` yuboradi. Xato bo'lib qayta yuborilganda **bir xil `client_id`** bilan kelgan so'rov yangi xabar yaratmasin (avvalgisini qaytarsin). Javobda va Pusher hodisasida `client_id` qaytarilsin.

---

## 8. `GET /user/chats` — usta uchun javob formati 🟢

Usta tokeni bilan har bir element:
```json
{
  "order_id": 2481,
  "order": { "id": 2481, "number": "JB-2481", "status": "accepted" },
  "peer": { "id": 77, "full_name": "Dilnoza Rahimova", "avatar": null },
  "service": { "title": "Rozetka o'rnatish" },
  "last_message": { "text": "Yo'ldaman", "files": [], "is_mine": true, "is_read": false, "created_at": "…" },
  "unread_count": 1
}
```
`peer` — usta uchun **mijoz**, mijoz uchun **usta** ekanini tasdiqlang. Swagger'ga misol qo'shilsin.
