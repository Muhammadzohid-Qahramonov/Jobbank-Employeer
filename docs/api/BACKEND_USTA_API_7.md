# Jobbank Usta — backend uchun qo'shimcha vazifalar (7-bosqich)

**Sana:** 2026-11-27
**Asos:** `BACKEND_DONE_6.md` ulangandan keyin usta ilovasi (Jobbank Usta) to'liq API rejimida ko'rib chiqildi. Quyida ilovada bor, lekin backendda yo'q yoki chala qolgan narsalar keltirilgan.
**MyID bu ro'yxatga kirmaydi** (alohida masala).

Barcha so'rovlar: `/api/mobile/v1`, Sanctum Bearer, javob `{success, message, data}`.

---

## Qisqacha

| # | Vazifa | Muhimlik | Turi |
|---|--------|----------|------|
| 1 | Rad etish sabablariga `busy` kodi | 🔴 | Yangi kod |
| 2 | Tezkor muddati tugaganda (`timeout`) xatti-harakat | 🔴 | Kelishuv + kod |
| 3 | Obuna yo'qligini mashina o'qiydigan ko'rinishda qaytarish | 🔴 | Javob formati |
| 4 | Dashboard/profilga joriy obuna holati | 🟡 | Yangi maydon |
| 5 | Maxfiylik siyosati va "Biz haqimizda" matnlari | 🟡 | Kontent |
| 6 | `app-config` qiymatlarini to'ldirish | 🟡 | Sozlama |
| 7 | Avatar cheklovi (800 KB → 5 MB, HEIC/WEBP) | 🟡 | Validatsiya |
| 8 | Buyurtma rasmlari (`media[]`) to'liq ma'lumoti | 🟡 | Javob formati |
| 9 | Mijoz telefon raqami (qachon to'liq ko'rinadi) | 🟡 | Kelishuv |
| 10 | FCM: Firebase konfiguratsiya fayllari | 🟡 | DevOps |
| 11 | Haftalik hisobot va jadval eslatmasini yoqish | 🟢 | Sozlama |
| 12 | Ro'yxat javoblari formatini bir xillashtirish | 🟢 | Tozalash |
| 13 | Swagger'ni yangilash (6-bosqich endpointlari yo'q) | 🟡 | Hujjat |

---

## 1. Rad etish sabablariga `busy` kodi 🔴

**Ilovada:** yangi so'rovni rad etish oynasida (dizayn E2.4) 5 ta sabab bor:
"Manzil juda uzoq", **"Hozir boshqa buyurtmadaman"**, "Bu ishni bajarmayman", "Kerakli asbob yo'q", "Boshqa sabab".

**Backendda:** `GET /public/cancel-reasons?role=provider&action=reject` faqat `too_far`, `wont_do`, `no_tools`, `other*` ni qaytaradi. "Hozir boshqa buyurtmadaman" uchun kod yo'q. Hozir ilova uni `other` + izoh sifatida yuboryapti, natijada statistika buziladi.

**Kerak:**
- `reject` ro'yxatiga `busy` kodi (izoh majburiy emas):
  ```json
  { "code": "busy", "title_uz": "Hozir boshqa buyurtmadaman", "title_ru": "Сейчас на другом заказе", "title_en": "I'm on another order", "comment_required": false }
  ```
- `POST /provider/orders/{id}/status` (`status=rejected`) va `POST /tezkor/orders/{id}/reject` `cancel_reason=busy` ni qabul qilsin.

---

## 2. Tezkor buyurtma muddati tugaganda (`timeout`) 🔴

**Ilovada:** tezkor so'rovda 60 soniyalik taymer bor. Vaqt tugaganda "Vaqt tugadi" oynasi (E9.3) chiqadi va so'rov ro'yxatdan olib tashlanadi.

**Muammo:** `BACKEND_DONE_6` ga ko'ra, muddati o'tgan ariza ro'yxatdan chiqmaydi (`seconds_left=0`) va `accept` bloklanmaydi. Ilova hozir vaqt tugaganda `POST /tezkor/orders/{id}/reject` yuboryapti. Lekin `timeout` kodi yo'q, shuning uchun `other` + izoh ketyapti.

**Kerakli qaror (bittasini tanlang):**
- **A (tavsiya):** `reject` ga `timeout` kodi qo'shilsin (izoh majburiy emas). Ilova vaqt tugaganda shu kod bilan yuboradi, backend arizani darhol keyingi ustaga o'tkazadi.
- **B:** ilova hech narsa yubormaydi. Backend `expires_at` o'tgach arizani bu usta uchun avtomatik yopadi va `available` ro'yxatidan chiqaradi. Bu holda `accept` muddat o'tgach `410 Gone` (yoki `409`) qaytarsin.

Qaysi variant tanlanganini yozib qo'ying, ilovani shunga moslaymiz.

---

## 3. Obuna yo'qligini mashina o'qiydigan ko'rinishda qaytarish 🔴

**Hozir:** obunasi yo'q ustaga `GET /tezkor/orders/available` shunday javob qaytaradi:
```json
{ "success": true, "message": "Sizda faol obuna yo'q. Tezkor buyurtmalar uchun obuna kerak.", "data": [] }
```
Ilova buni "hozircha tezkor buyurtma yo'q" holatidan ajrata olmaydi: matn tilga qarab o'zgaradi, kodni tekshirib bo'lmaydi. Usta nima uchun buyurtma kelmayotganini bilmaydi.

**Kerak:** bayroq qo'shilsin (format buzilmasligi uchun `data` ro'yxat bo'lib qolishi mumkin):
```json
{
  "success": true,
  "message": "…",
  "data": [],
  "meta": { "subscription_required": true, "has_active_subscription": false }
}
```
yoki `?format=items` bilan:
```json
{ "data": { "items": [], "subscription_required": true } }
```
`provider/orders` ham obuna sababli bo'sh qaytsa, xuddi shu bayroq qo'shilsin.

---

## 4. Dashboard/profilga joriy obuna holati 🟡

Bosh sahifada ustaga "Obunangiz tugagan / 3 kun qoldi" ogohlantirishini ko'rsatish uchun har safar `subscriptions/current` (404) ni alohida so'ramaslik kerak.

**Kerak:** `GET /provider/dashboard` (va `GET /provider/profile` → `profile`) ga:
```json
"subscription": {
  "active": true,
  "plan_title": "Santexnika — 1 oy",
  "expires_at": "2026-12-27T00:00:00Z",
  "days_left": 30,
  "category_ids": [1]
}
```
Obuna yo'q bo'lsa `"subscription": null`.

---

## 5. Maxfiylik siyosati va "Biz haqimizda" matnlari 🟡

`GET /public/pages/{slug}` mexanizmi tayyor, lekin:
- `privacy` → **404** (matn yo'q)
- `about` → **404** (matn yo'q)

Ilova hozircha o'zidagi statik matnni ko'rsatyapti. Do'konlarga (Google Play / App Store) chiqish uchun maxfiylik siyosati **majburiy**: u ilovada ham, ochiq URL'da ham bo'lishi kerak.

**Kerak:**
- `app_pages` jadvaliga `privacy` va `about` uchun 3 tilda (`uz/ru/en`) matn kiritilsin. Format: `{ title, updated_at, sections: [{ title, body }] }`.
- Maxfiylik siyosati uchun ochiq veb sahifa (masalan, `https://jobbank.uz/privacy`) — do'kon formasi uchun.

---

## 6. `app-config` qiymatlarini to'ldirish 🟡

`BACKEND_DONE_6` da "qiymatlar egasidan kutilmoqda" deb yozilgan. Ilova `GET /public/app-config` dan quyidagilarni o'qiydi:
- `provider_app.android|ios.min_version`, `latest_version`, `store_url` — majburiy yangilash oynasi (E0.4) shunga qarab chiqadi;
- `support.phone`, `support.telegram`, `support.email` — "Qo'llab-quvvatlash" oynasi (E10.12).

**Kerak:** haqiqiy qiymatlar kiritilsin. Ilovaning hozirgi versiyasi `1.0.0` (build 12). `min_version` ni `1.0.0` dan baland qo'ymang, aks holda barcha ustalarda yangilash oynasi chiqadi.

---

## 7. Avatar cheklovi 🟡

`POST /provider/profile/avatar` hozir faqat `jpeg/png/gif` va **≤ 800 KB** qabul qiladi.

**Muammo:** zamonaviy telefon kamerasi rasmi 2–6 MB bo'ladi, iPhone'da esa HEIC. Ilova rasmni kichraytirib yuboryapti, lekin baribir 800 KB dan oshib, `422` bo'lishi mumkin.

**Kerak:**
- Maksimal hajm **5 MB**; `heic`, `heif`, `webp` ham qabul qilinsin. Server o'zi kichraytirib jpg/webp ga o'giradi (xizmat rasmlarida HEIC konvertatsiyasi allaqachon bor).
- Avatar yo'q bo'lsa `profile.avatar` da `ui-avatars.com` havolasi o'rniga `null` qaytsin. Ilova bunday holatda bosh harflarni o'zi chizadi. Hozir `ui-avatars.com` havolasi ilovada qo'lda filtrlanyapti.

---

## 8. Buyurtma rasmlari (`media[]`) to'liq ma'lumoti 🟡

**Ilovada:**
- Buyurtma tafsilotida (E3.3) "Mijoz izohi" ostida mijoz biriktirgan rasmlar ko'rsatiladi.
- Ishni yakunlashda (E3.5) usta "Ishdan keyingi rasmlar"ni yuklaydi (`POST /provider/orders/{id}/media`).

**Muammo:** buyurtma javobidagi `media` dan ilova hozir faqat sonini oladi. Rasm qaysi tomonniki ekani (mijoz yoki usta natijasi) va to'liq URL aniq emas.

**Kerak:** `GET /provider/orders`, `GET /provider/orders/{id}` va tezkor buyurtma javoblarida:
```json
"media": [
  { "id": 15, "url": "https://jobbank.uz/storage/orders/abc.jpg", "thumb_url": "https://…/abc_thumb.jpg", "source": "client", "created_at": "…" },
  { "id": 16, "url": "https://…/def.jpg", "thumb_url": "https://…/def_thumb.jpg", "source": "provider_result", "created_at": "…" }
]
```
`source`: `client` — mijoz yuklagan, `provider_result` — usta ishdan keyin yuklagan.

---

## 9. Mijoz telefon raqami 🟡

**Ilovada:** buyurtma kartasi va tafsilotida "Qo'ng'iroq qilish" tugmasi bor (E10.5). Dizaynda raqam qabul qilinmaguncha yashirin: `+998 90 *** ** 21`.

**Kerak (kelishuv):**
- `pending` (yangi so'rov) holatida `client.phone` **yashirin** qaytsin, masalan `"phone_masked": "+998 90 *** ** 21"`, `"phone": null`.
- `accepted`, `in_conversation`, `on_the_way` holatlarida — **to'liq** raqam (`client.phone`).
- `done` / `canceled` dan keyin yana yashirilsin (ixtiyoriy).

Hozir ilova `user.phone` / `additional_phone` ni o'qiyapti. Raqam yashirin (`*` bilan) kelsa, qo'ng'iroq tugmasi "Hozircha mavjud emas" deydi.

---

## 10. FCM push: Firebase konfiguratsiya fayllari 🟡

Backend `POST /auth/device-token` ni qabul qiladi va push yuboradi (`new_order`, `quick_order`, `order_cancelled`, `new_review`, …). Ilovaga Firebase ulash uchun **backend push yuborayotgan Firebase loyihasining** fayllari kerak:
- `google-services.json` — Android, paket nomi bilan;
- `GoogleService-Info.plist` — iOS, bundle ID bilan;
- iOS uchun APNs kaliti (`.p8`) Firebase konsoliga yuklangan bo'lishi kerak.

Shuningdek, push `data` qismida doim `type` va kerakli ID'lar (`order_id`, `order_number`, `review_id`) bo'lishini tasdiqlang. Ilova push bosilganda shu orqali kerakli sahifani ochadi.

---

## 11. Haftalik hisobot va jadval eslatmasini yoqish 🟢

Buyruqlar tayyor, lekin standart holatda o'chiq:
- `PROVIDER_WEEKLY_REPORT_ENABLED=true`
- `PROVIDER_SCHEDULE_REMINDER_ENABLED=true`

Ilova `weekly_report` va `schedule_reminder` bildirishnomalarini ko'rsatishga tayyor (E8.3). FCM ulangach, avval test ustada sinab, keyin productionda yoqilsin.

---

## 12. Ro'yxat javoblari formatini bir xillashtirish 🟢

Hozir formatlar har xil:
- `GET /provider/orders` → `data: []` + yuqori darajadagi `pagination`;
- `GET /provider/services`, `/provider/services/{id}/reviews` → `data.items[]`;
- `GET /provider/notifications` → `data.notifications[]` **va** `data.items[]` (bir xil ro'yxat ikki marta, trafik ikki baravar).

**Taklif:** barcha provider ro'yxatlari `data.items[]` + `data.pagination` formatida bo'lsin. Notifications'dagi takroriy `notifications` kalitini (eski mijozlar ishlatmasa) olib tashlash. Ilova ikkala formatni ham o'qiy oladi, shoshilinch emas.

---

## 13. Swagger'ni yangilash 🟡

`https://jobbank.uz/swagger/api-docs.json` da 6-bosqichda qo'shilgan endpointlar **yo'q**:
- `POST /auth/verify-code`
- `GET /provider/dashboard`
- `GET /provider/earnings`
- `GET|PUT /provider/schedule`
- `GET|PUT /provider/work-area`
- `POST /provider/location`
- `POST /provider/account/send-code`, `DELETE /provider/account`
- `GET /public/cancel-reasons`
- `GET /public/pages/{slug}`
- `POST|DELETE /provider/services/{id}/images`, `GET /provider/services/{id}/reviews`

Mavjudlarida ham eskirgan joylar bor:
- `PUT /provider/profile` da `category_ids` yo'q;
- `GET /provider/profile` misolida `in_line` hali `0` (int);
- `register` da `register_token` va `schedule` yo'q;
- Pusher hodisalari (`private-provider.{id}`: `order.offered`, `order.taken`, `notification.created`, …) va ularning payload'i hujjatlanmagan.

**Kerak:** swagger yangilansin. Keyingi o'zgarishlarni ham avval swagger'da ko'rsatib borish so'raladi.

---

## Ma'lumot uchun: ilova tomonida qilinadigan ishlar (backenddan narsa kerak emas)

- Real-vaqt: `websocket/config` + `websocket/auth` orqali Pusher ulanadi (hozir ilova har 20–60 soniyada so'rov yuboradi).
- Obuna bo'limi: `provider/subscriptions/*` asosida obuna tanlash va sotib olish sahifasi.
- FCM: 10-banddagi fayllar kelgach ulanadi.
