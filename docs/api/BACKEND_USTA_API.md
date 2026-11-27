# Jobbank Usta ilovasi — backenddan kerakli API'lar

> **Kimga:** backend dasturchi
> **Sana:** 2026-11-26
> **Asos:** `https://jobbank.uz/swagger/api-docs.json` (mobil API `/api/mobile/v1`)
> **Ilova:** `jobbank_employeer` (usta / mutaxassis ilovasi, `role = 1`)

Usta ilovasida bor, lekin swagger'da endpointi yo'q yoki chala bo'lgan funksiyalar shu hujjatda. Har bir bo'limda:
- ilovada nima borligi;
- hozir qanday vaqtincha yechim qilinganligi;
- kerakli endpoint va so'rov/javob namunasi.

Yangi endpointlar mavjud API uslubida bo'lsin:
- prefiks `/api/mobile/v1/provider/...`;
- Sanctum Bearer token;
- javob `{success, message, data}`;
- xatoda `{success: false, message, errors}`;
- matnlar `_uz / _ru / _en`.

Muhimlik darajalari:
- 🔴 — ilova to'liq ishlashi uchun shart;
- 🟡 — kerakli, lekin vaqtincha yechim bor;
- 🟢 — qulaylik.

---

## Qisqa ro'yxat

| # | Funksiya | Muhimlik | Endpoint |
|---|---|---|---|
| 1 | MyID orqali shaxsni tasdiqlash | 🔴 | `POST /auth/myid` + `register` da `myid_token` |
| 2 | SMS kodni ro'yxatdan o'tishdan oldin tekshirish | 🟡 | `POST /auth/verify-code` |
| 3 | Bir nechta mutaxassislik (kategoriya) | 🔴 | `category_ids[]` (register, profil) |
| 4 | Ish hududi — bir nechta tuman | 🔴 | `GET/PUT /provider/work-area` |
| 5 | Ish jadvali (hafta kunlari va soatlar) | 🔴 | `GET/PUT /provider/schedule` |
| 6 | Bosh sahifa ko'rsatkichlari (bugungi) | 🟡 | `GET /provider/dashboard` |
| 7 | Daromad hisoboti | 🔴 | `GET /provider/earnings` |
| 8 | Buyurtma: koordinata, vaqtlar, ish izohi | 🔴 | `provider/orders` maydonlari |
| 9 | Tezkor buyurtma: javob berish muddati | 🔴 | `tezkor/orders/available` maydonlari |
| 10 | Bekor qilish / rad etish sabablari ro'yxati | 🟡 | `GET /public/cancel-reasons` |
| 11 | Xizmat: davomiylik, kafolat, statistika, bir nechta rasm | 🟡 | `provider/services` maydonlari + rasm endpointlari |
| 12 | Xizmat sharhlari | 🟢 | `GET /provider/services/{id}/reviews` |
| 13 | Sharhlar teglari ("Mijozlarga yoqqan") | 🟢 | `reviews/summary` ga `tags` |
| 14 | Bildirishnoma matni va turlari | 🔴 | `provider/notifications` maydonlari |
| 15 | Real-vaqt hodisalari (yangi buyurtma, holat, chat) | 🔴 | WebSocket kanallari |
| 16 | Ilova versiyasi (majburiy yangilash), aloqa | 🟡 | `public/app-config` ga `provider_app` |
| 17 | Foydalanish shartlari, maxfiylik, biz haqimizda | 🟢 | `GET /public/pages/{slug}` |
| 18 | Usta akkauntini o'chirish | 🟡 | `/user/security/account` ustaga ham |

---

## 1. MyID orqali shaxsni tasdiqlash 🔴

**Ilovada:** ro'yxatdan o'tish (E1.3–E1.5) MyID bilan boshlanadi. Yuz skanerlanadi, so'ng F.I.Sh, tug'ilgan sana va telefon ko'rsatiladi. Profilda F.I.Sh "MyID orqali tasdiqlangan — o'zgartirib bo'lmaydi" deb qulflanadi.

**Hozir:** MyID endpointi yo'q. F.I.Sh qo'lda kiritiladi.

**Kerak:**

### `POST /api/mobile/v1/auth/myid`
Ilova MyID SDK'dan olingan `code` ni yuboradi. Backend MyID serveridan shaxs ma'lumotini oladi.

So'rov:
```json
{ "code": "myid-sdk-auth-code", "phone": "998901234567" }
```

Javob `200`:
```json
{
  "success": true,
  "data": {
    "myid_token": "tmp-token-15min",
    "person": {
      "full_name": "Akmal Karimov",
      "first_name": "Akmal",
      "last_name": "Karimov",
      "birth_date": "1993-05-12"
    }
  }
}
```

- `myid_token` — `register` da ishlatiladigan vaqtinchalik kalit (masalan 15 daqiqa).
- PINFL va pasport ma'lumotlari ilovaga qaytarilmasin, faqat serverda saqlansin. Maxfiylik siyosatida: "Pasport yoki hujjat rasmlari so'ralmaydi".
- Xatolar:
  - `422` — kod noto'g'ri yoki muddati o'tgan;
  - `409` — bu shaxs (PINFL) allaqachon boshqa usta akkauntiga bog'langan.

### `POST /auth/register` ga qo'shimcha
- `myid_token` (string, usta uchun majburiy). Bo'lsa `full_name` serverda MyID'dan olinadi (so'rovdagisi e'tiborsiz qoldiriladi).
- `user` javobiga quyidagilar qo'shilsin:
  - `is_myid_verified: true`;
  - `birth_date`.

### `GET /provider/profile` va `PUT /provider/profile`
- `profile` ga `is_myid_verified` va `birth_date` qo'shilsin.
- `is_myid_verified = true` bo'lsa, `PUT` da `full_name` o'zgartirilmasin. `422` yoki e'tiborsiz qoldirish mumkin.

---

## 2. SMS kodni ro'yxatdan o'tishdan oldin tekshirish 🟡

**Ilovada:** raqam → SMS kod → 4 bosqichli ro'yxatdan o'tish (MyID, kasb, hudud, jadval).

**Hozir:** kod faqat oxirgi bosqichda (`POST /auth/register`) tekshiriladi. Kod noto'g'ri bo'lsa, usta hamma bosqichni to'ldirib bo'lgach xato oladi. Bundan tashqari kod 10 daqiqada eskiradi, 4 bosqich esa uzoqroq vaqt olishi mumkin.

**Kerak:**

### `POST /api/mobile/v1/auth/verify-code`
So'rov:
```json
{ "phone": "998901234567", "code": "1234" }
```

Javob `200`:
```json
{ "success": true, "data": { "register_token": "tmp-token-60min" } }
```

- Shundan keyin `register` `code` o'rniga `register_token` ni qabul qilsin (amal qilish muddati kamida 60 daqiqa).
- Xatolar: `400` (kod noto'g'ri yoki muddati o'tgan), `429` (urinishlar ko'p).

---

## 3. Bir nechta mutaxassislik (kategoriya) 🔴

**Ilovada:** usta bir nechta yo'nalishni tanlaydi (E1.6, E8.2): santexnika, elektrika, maishiy texnika, tozalash, ta'mirlash, dezinfeksiya.

**Hozir:**
- `register` va `PUT /provider/profile` faqat bitta `category_id` qabul qiladi.
- Ilova birinchi tanlanganini yuboradi, qolganlari yo'qoladi.

**Kerak:**
- `POST /auth/register` va `PUT /provider/profile` ga `category_ids` (int[], 1–6 ta) qo'shilsin. `category_id` eski versiyalar uchun qolsin.
- `GET /provider/profile` → `profile.categories[] {id, title_uz, title_ru, title_en, slug, icon}`.
- Buyurtma va tezkor ariza tarqatish shu kategoriyalar bo'yicha ishlasin.
- Ilova kategoriyani `slug` bo'yicha taniydi. `public/categories` dagi `slug` lar barqaror bo'lsin, masalan: `santexnika`, `elektrika`, `maishiy-texnika`, `tozalash`, `tamirlash`, `dezinfeksiya`.

---

## 4. Ish hududi — bir nechta tuman 🔴

**Ilovada:**
- Ro'yxatdan o'tish (E1.7) va "Ish hududi" sahifasi (E5.2): viloyat va bir nechta tuman tanlanadi.
- Izoh: "Faqat tanlangan tumanlardan buyurtmalar qabul qilinadi!".

**Hozir:**
- `register` da bitta `district_id` bor, keyin o'zgartirish endpointi yo'q.
- Tanlov faqat telefonda saqlanadi.
- `public/regions/*` jadvali sinovda bo'sh qaytgan. Toshkent shahri va uning tumanlarini to'ldirish kerak.

**Kerak:**

### `GET /api/mobile/v1/provider/work-area`
```json
{
  "success": true,
  "data": {
    "region": { "id": 10, "name_uz": "Toshkent shahri", "name_ru": "город Ташкент", "name_en": "Tashkent city" },
    "districts": [
      { "id": 101, "name_uz": "Chilonzor", "name_ru": "Чиланзар", "name_en": "Chilanzar" },
      { "id": 107, "name_uz": "Yunusobod", "name_ru": "Юнусабад", "name_en": "Yunusabad" }
    ]
  }
}
```

### `PUT /api/mobile/v1/provider/work-area`
```json
{ "region_id": 10, "district_ids": [101, 107, 112, 115] }
```
- `district_ids` — kamida 1 ta, hammasi `region_id` ichida bo'lsin, aks holda `422`.
- `register` ham `district_ids[]` ni qabul qilsin.
- Buyurtma va tezkor arizalar shu tumanlar bo'yicha tarqatilsin.

---

## 5. Ish jadvali 🔴

**Ilovada:**
- "Ish jadvali" (E1.9, E5.1, E10.1): har bir hafta kuni yoqiladi/o'chiriladi va "dan — gacha" soati belgilanadi.
- Qo'shimcha sozlamalar:
  - tushlik tanaffusi;
  - "Jadval bo'yicha avtomatik onlayn".
- Bosh sahifada: "Bugungi jadval 09:00 — 18:00 · 4 ta tuman".

**Hozir:** endpoint yo'q, faqat telefonda saqlanadi.

**Kerak:**

### `GET /api/mobile/v1/provider/schedule`
```json
{
  "success": true,
  "data": {
    "days": [
      { "weekday": 1, "enabled": true,  "from": "09:00", "to": "18:00" },
      { "weekday": 2, "enabled": true,  "from": "09:00", "to": "18:00" },
      { "weekday": 7, "enabled": false, "from": "10:00", "to": "15:00" }
    ],
    "lunch_break": true,
    "lunch_from": "13:00",
    "lunch_to": "14:00",
    "auto_online": true,
    "today": { "enabled": true, "from": "09:00", "to": "18:00" }
  }
}
```

### `PUT /api/mobile/v1/provider/schedule`
Tanasi `GET` dagi kabi (`today` siz).
- `weekday`: 1 = dushanba … 7 = yakshanba.
- 7 kun ham yuborilishi shart.
- Kamida bitta kun `enabled = true` bo'lishi kerak.
- `from < to`.

`register` ham `schedule` obyektini qabul qilsin.

**Backend mantiqi:**
- `auto_online = true` bo'lsa, ish vaqti boshlanganda `in_line = 1`, tugaganda `in_line = 0`.
- Ish vaqtidan tashqarida tezkor arizalar yuborilmasin.

---

## 6. Bosh sahifa ko'rsatkichlari 🟡

**Ilovada:** onlayn kartada (E2.1) uchta ko'rsatkich: "420 000 Daromadlar", "3 ta Buyurtmalar", "4.9 Reyting".

**Hozir:** `GET /provider/profile` → `statistics` dan:
- `processed_amount` — umumiy summa;
- `completed_orders` — umumiy son.

Bular **bugungi** emas.

**Kerak:**

### `GET /api/mobile/v1/provider/dashboard`
```json
{
  "success": true,
  "data": {
    "in_line": true,
    "today_earnings": 420000,
    "today_completed": 3,
    "active_orders": 1,
    "new_requests": 2,
    "rating": 4.9,
    "unread_notifications": 3,
    "schedule_today": { "enabled": true, "from": "09:00", "to": "18:00" },
    "districts_count": 4
  }
}
```

Bu alternativa: `GET /provider/profile` → `statistics` ga `today_earnings` va `today_completed` qo'shilsa ham bo'ladi.

---

## 7. Daromad hisoboti 🔴

**Ilovada:** "Daromad" (E6.1) va "Xizmatlar bo'yicha daromad" (E6.2):
- davr: hafta / oy / yil / ixtiyoriy oraliq;
- jami summa va oldingi davrga nisbatan foiz;
- ustunli grafik;
- bajarilgan buyurtmalar soni va o'rtacha chek;
- oxirgi tushumlar ro'yxati;
- xizmatlar bo'yicha taqsimot.

**Hozir:**
- Ilova `GET /provider/orders?status=done&per_page=300` ni yuklab, hammasini o'zi hisoblaydi.
- Bu sekin va noaniq: sahifalash cheklovi bor, `done` bo'lgan vaqti yo'q, `updated_at` ishlatiladi.

**Kerak:**

### `GET /api/mobile/v1/provider/earnings`
Query:
- `period=week|month|year|custom`;
- `from=2026-11-01` va `to=2026-11-30` (`custom` uchun).

```json
{
  "success": true,
  "data": {
    "period": "week",
    "from": "2026-11-23",
    "to": "2026-11-29",
    "total": 1860000,
    "previous_total": 1660000,
    "change_percent": 12,
    "completed_orders": 14,
    "average_check": 132857,
    "bars": [
      { "label": "1", "date": "2026-11-23", "amount": 170000 },
      { "label": "2", "date": "2026-11-24", "amount": 300000 }
    ],
    "recent": [
      {
        "order_id": 2477,
        "title": "Unitaz o'rnatish",
        "category": { "id": 1, "slug": "santexnika" },
        "amount": 145000,
        "completed_at": "2026-11-26T14:22:00+05:00"
      }
    ],
    "by_service": [
      { "service_id": 12, "title": "Kran almashtirish", "category": { "id": 1, "slug": "santexnika" }, "orders": 4, "amount": 600000 }
    ]
  }
}
```

`bars` ning tuzilishi:
- `week` — 7 ta (dushanba … yakshanba);
- `month` — 4–5 ta (haftalar);
- `year` — 12 ta (oylar).

Summa qoidasi:
- `final_price` bo'lsa — `final_price`;
- bo'lmasa xizmat narxi;
- `call_fee` alohida ko'rsatilishi mumkin.

---

## 8. Buyurtma ma'lumotlari 🔴

**Ilovada:**
- Buyurtma tafsiloti (E3.3–E3.7): xaritada marshrut (Yandex), "Yo'nalish" tugmasi (navigatorga koordinata), ish boshlangan vaqt va taymer.
- Yakunlashda: ish izohi va narx izohi.

**Hozir:**
- `GET /provider/orders` da koordinata yo'q. Xarita va navigatorlar ishlamaydi, faqat manzil matni bor.
- Ish boshlangan va tugagan vaqt o'rniga `updated_at` olinadi.

**Kerak — `GET /provider/orders` va `/provider/orders/{id}` ga qo'shimcha maydonlar:**

| Maydon | Turi | Izoh |
|---|---|---|
| `number` | string | Ko'rsatish uchun raqam, masalan `JB-2481`. Bo'lmasa ilova `JB-{id}` qiladi |
| `lat`, `lng` | number \| null | Mijoz manzili koordinatasi (marshrut uchun) |
| `apartment`, `entrance`, `floor` | string \| null | Xonadon, podyezd, qavat |
| `quantity` | int | Soni ("Rozetka o'rnatish (3 ta)") |
| `price` | number | Kelishilgan narx (hozir faqat `service.price` / `price_range`) |
| `accepted_at` | datetime \| null | Usta qabul qilgan vaqt |
| `started_at` | datetime \| null | `on_the_way` ga o'tgan vaqt (ish taymeri uchun) |
| `completed_at` | datetime \| null | `done` ga o'tgan vaqt |
| `final_price`, `call_fee` | number \| null | Ro'yxat javobida ham bo'lsin |
| `work_comment` | string \| null | Usta yakunlashda yozgan izoh |
| `price_note` | string \| null | Summa o'zgarganda sababi ("Qo'shimcha quvur almashtirildi") |
| `canceled_by`, `cancel_reason`, `cancel_comment` | string \| null | Bekor qilingan buyurtmalarda |
| `unread_messages` | int | Shu buyurtma chatidagi o'qilmagan xabarlar |
| `user.phone` | string | Qabul qilingandan keyin to'liq raqam (qo'ng'iroq uchun) |

**`POST /provider/orders/{id}/status` ga qo'shimcha:** `status = done` bo'lganda quyidagilar qabul qilinsin:
- `work_comment` (≤ 500);
- `price_note` (≤ 300).

`final_price` va `call_fee` allaqachon bor.

**Xatolar:** hozir `status` endpointi barcha xatoda `400` qaytaradi. `404` / `409` / `422` ni ajratish kerak (`BACKEND_DONE_5` da yozilgan holat qoidalari bilan bir xil).

---

## 9. Tezkor buyurtma — javob berish muddati 🔴

**Ilovada:** tezkor so'rov kartasida (E2.1, E2.3) 1 daqiqalik orqaga sanash bor, vaqt tugasa "Vaqt tugadi" oynasi chiqadi (E9.3).

**Hozir:**
- `GET /tezkor/orders/available` da muddat yo'q. Ilova `created_at + 60 s` deb hisoblaydi.
- Ustaga ariza boshqa ustalardan keyin yetib kelgan bo'lsa, bu noto'g'ri bo'ladi.
- Arizada mijoz izohi, xizmat nomi va narxi ham kam.

**Kerak — `available` dagi har bir arizaga:**

| Maydon | Turi | Izoh |
|---|---|---|
| `offered_at` | datetime | Shu ustaga taklif qilingan vaqt |
| `expires_at` | datetime | Shu usta uchun javob muddati |
| `seconds_left` | int | Server hisoblagan qolgan soniyalar |
| `distance_km` | number \| null | Ustadan masofa (usta joylashuvi bo'lsa) |
| `title` | string | Xizmat nomi (`notes` dan alohida) |
| `lat`, `lng` | number \| null | Taxminiy koordinata |

Usta joylashuvi kerak bo'lsa: `POST /provider/location {lat, lng}`. Ilova onlayn paytda har 5 daqiqada yuborishi mumkin.

---

## 10. Bekor qilish / rad etish sabablari 🟡

**Ilovada:**
- Rad etish (E2.4): "Manzil juda uzoq", "Bu ishni bajarmayman", "Kerakli asbob yo'q", "Boshqa sabab".
- Bekor qilish (E10.4): "Mijoz javob bermayapti", "Mijoz bekor qilishni so'radi", "Manzil noto'g'ri yoki topilmadi", "Ehtiyot qism yoki material yo'q", "Boshqa sabab" + majburiy izoh.

**Hozir:** ilova sabab matnini `cancel_reason` ga (≤ 40 belgi), izohni `cancel_comment` ga yuboradi.

**Kerak:** kodlar ro'yxati, mijoz ilovasi bilan bir xil ishlatish uchun.

### `GET /api/mobile/v1/public/cancel-reasons?role=provider&action=reject|cancel`
```json
{
  "success": true,
  "data": [
    { "code": "too_far", "title_uz": "Manzil juda uzoq", "title_ru": "Слишком далеко", "title_en": "Too far", "comment_required": false },
    { "code": "no_parts", "title_uz": "Ehtiyot qism yoki material yo'q", "title_ru": "Нет запчастей", "title_en": "No parts", "comment_required": true },
    { "code": "other", "title_uz": "Boshqa sabab", "title_ru": "Другая причина", "title_en": "Other", "comment_required": true }
  ]
}
```

Status endpointi `cancel_reason` sifatida shu `code` ni qabul qilsin.

---

## 11. Xizmat: davomiylik, kafolat, statistika, rasmlar 🟡

**Ilovada:**
- Xizmat qo'shish (E4.2): "Taxminiy davomiylik" (30 daq / 1 / 2 / 3 soat yoki qo'lda) va 6 tagacha rasm.
- Mijozga ko'rinishi (E4.4): "~1 soat · Toshkent shahri · Kafolat 3 oy".
- Xizmat tafsiloti (E4.6): ko'rishlar, buyurtmalar, reyting, qo'shilgan sana.

**Hozir:**
- Davomiylik faqat telefonda saqlanadi.
- Statistika 0 ko'rsatiladi.
- Faqat bitta rasm (`image`) bor.

**Kerak — `provider/services` (GET/POST/PUT) ga:**

| Maydon | Turi | Izoh |
|---|---|---|
| `duration_minutes` | int \| null | Taxminiy davomiylik, `null` — kelishiladi |
| `warranty_months` | int \| null | Kafolat, oy |
| `images[]` | `{id, url}` | 6 tagacha rasm (`image` — birinchisi sifatida qolsin) |
| `views_count` | int | Ko'rishlar |
| `orders_count` | int | Shu xizmat bo'yicha buyurtmalar |
| `average_rating`, `reviews_count` | number, int | Xizmat reytingi |

**Rasm endpointlari:**
- `POST /provider/services/{id}/images`:
  - multipart `images[]`;
  - jpg / png / webp / heic;
  - har biri ≤ 5 MB;
  - jami ≤ 6 ta.
  - Javob `data.images[] {id, url}`.
- `DELETE /provider/services/{id}/images/{image_id}`.

Bitta tilda yozish:
- Hozir `title_uz/ru/en` va `description_uz/ru/en` uchalasi ham majburiy.
- Usta bitta tilda yozadi, ilova bir xil matnni uchala tilga qo'yadi.
- Faqat `title_uz` va `description_uz` majburiy bo'lsin, qolganlari bo'sh bo'lsa `uz` dan olinsin (yoki server tarjima qilsin).

**Tasdiqlash:**
- Tasdiqlanmagan usta xizmat qo'sha olmaydi (`403`).
- Ro'yxatdan o'tgan yangi usta `is_verified = true` bo'ladimi? Shu qoidani aniq yozib bering.
- Admin tekshiruvi bo'lsa, profil javobida `verification_status` (`pending | approved | rejected`) va `rejection_reason` kerak. Ilovada "Tekshiruvda" sahifasi (E1.10) bor.

---

## 12. Xizmat sharhlari 🟢

**Ilovada:** xizmat tafsilotida "So'nggi sharhlar" (2 ta) va "Barchasi ›".

**Kerak:**

### `GET /api/mobile/v1/provider/services/{id}/reviews?per_page=2&page=1`
Javob `GET /provider/reviews` bilan bir xil (`data.reviews[]`, `data.pagination`).

Alternativa: `GET /provider/reviews` ga `service_id` filtri qo'shilsin.

---

## 13. Sharhlar teglari 🟢

**Ilovada:** "Reyting va sharhlar" (E7.1) da "Mijozlarga nima yoqdi" bloki bor: "⚡ Tez keldi 86", "🛠 Sifatli ish 74" kabi.

**Hozir:** mijoz sharhda `tags[]` (`fast, quality, polite, cheap, recommend, master`) yuboradi, lekin ustaga yig'indisi qaytmaydi. Ilovada bu blok yashirin.

**Kerak:** `GET /provider/reviews/summary` ga:
```json
"tags": [
  { "key": "fast", "title_uz": "Tez keldi", "title_ru": "Быстро приехал", "title_en": "Came fast", "count": 86 },
  { "key": "quality", "title_uz": "Sifatli ish", "title_ru": "Качественно", "title_en": "Quality work", "count": 74 }
]
```

`GET /provider/reviews` dagi har bir sharhga `tags[]` qo'shilsin.

---

## 14. Bildirishnomalar matni va turlari 🔴

**Ilovada (E8.3):** har bir bildirishnomada:
- sarlavha va matn;
- turga qarab ikonka;
- amal tugmasi ("So'rovni ko'rish", "Hisobotni ko'rish");
- yangi bahoda yulduzlar;
- bosilganda tegishli sahifa ochiladi.

**Hozir:**
- `GET /provider/notifications` da `title` / `body` yo'q.
- Faqat `notification_type`, `order_id` va qisqa `order` bor.
- Ilova sarlavhani turidan o'zi yasaydi, matn o'rniga "JB-123 · manzil" chiqadi.
- `notification_type` qiymatlari swagger'da sanab berilmagan.

**Kerak:**

| Maydon | Turi | Izoh |
|---|---|---|
| `type` | enum | `new_order`, `quick_order`, `order_cancelled`, `order_status`, `new_review`, `weekly_report`, `schedule_reminder`, `profile_verified`, `chat_message`, `system` |
| `title` | string | Foydalanuvchi tilida (`Accept-Language`) |
| `body` | string | Masalan "Kran almashtirish · Chilonzor 9-kv, 2.4 km" |
| `data` | object | `order_id`, `order_number`, `review_id`, `rating`, `amount`, `period` (hammasi ixtiyoriy) |
| `is_read`, `created_at` | — | Hozir bor |

**Hozir faqat buyurtma bildirishnomalari keladi.** Quyidagilar ham shu ro'yxatga tushsin:
- yangi baho;
- haftalik hisobot;
- jadval eslatmasi;
- profil tasdiqlandi.

**Push (FCM) uchun** `data` da ham shu kalitlar bo'lsin (hammasi string): `type`, `notification_id`, `order_id`, `order_number`, `review_id`. Ilova push bosilganda shu bo'yicha sahifa ochadi:
- tezkor so'rov (E2.3);
- buyurtma tafsiloti (E3.3);
- sharhlar (E7.1).

---

## 15. Real-vaqt hodisalari 🔴

**Ilovada:** yangi tezkor so'rov 1 daqiqa ichida qabul qilinishi kerak. Mijoz buyurtmani bekor qilsa yoki chatga yozsa, usta darhol ko'rishi kerak.

**Hozir:** ilova har 20 soniyada `provider/orders`, `tezkor/orders/available` va `provider/notifications` ni qayta so'raydi.

**Kerak:**
- `websocket/config` va `websocket/auth` swagger'da bor. Ustalar uchun kanal va hodisalarni hujjatlashtiring.
- Taklif:
  - `private-provider.{user_id}`:
    - `order.offered` — yangi oddiy yoki tezkor ariza, payload — buyurtma obyekti + `expires_at`;
    - `order.taken` — tezkor arizani boshqa usta oldi, ro'yxatdan olib tashlash uchun;
    - `order.updated` — mijoz bekor qildi yoki ma'lumot o'zgardi, payload `{order_id, status, canceled_by}`;
    - `notification.created`.
  - `private-order.{order_id}` — `message.sent`, `messages.read` (mijoz ilovasidagi bilan bir xil).
- Usta ilovasi uchun ham FCM push: `quick_order` yuqori ustuvorlik (high priority) bilan, ovozli.

---

## 16. Ilova versiyasi va aloqa ma'lumotlari 🟡

**Ilovada:**
- Splash (E0.4): "Yangi versiya" majburiy yangilash oynasi.
- "Qo'llab-quvvatlash" oynasi (E10.12): telefon, Telegram, email.

**Kerak:** `GET /public/app-config` ga usta ilovasi uchun alohida blok:
```json
"provider_app": {
  "android": { "latest_version": "1.1.0", "min_version": "1.0.0", "store_url": "https://play.google.com/..." },
  "ios": { "latest_version": "1.1.0", "min_version": "1.0.0", "store_url": "https://apps.apple.com/..." }
},
"support": { "phone": "+998 71 200 00 00", "telegram": "@jobbank_support", "email": "support@jobbank.uz" }
```

`min_version` dan past versiyada majburiy yangilash ko'rsatiladi.

---

## 17. Foydalanish shartlari, maxfiylik siyosati, biz haqimizda 🟢

**Ilovada (E8.4–E8.6):** matnlar ilova ichida statik yozilgan, 3 tilda.

**Kerak:**

### `GET /api/mobile/v1/public/pages/{slug}`
`slug`: `provider-terms`, `privacy`, `about`.
```json
{
  "success": true,
  "data": {
    "title": "Foydalanish shartlari",
    "updated_at": "2026-11-01",
    "sections": [
      { "title": "1. Umumiy qoidalar", "body": "Jobbank Usta ilovasidan foydalanib..." }
    ]
  }
}
```

"Biz haqimizda" statistikasi uchun `GET /public/stats` (`providers_count`, `orders_count`, `average_rating`) yetarli — ilovaga ulanadi.

---

## 18. Usta akkauntini o'chirish 🟡

**Ilovada:** "Akkauntni o'chirish" (E9.8) — tasdiqlash oynasi.

**Savol:**
- `POST /user/security/account/send-code` va `DELETE /user/security/account {code}` ustalar tokeni bilan ham ishlaydimi?
- O'chirilganda ustaning faol buyurtmalari va xizmatlari nima bo'ladi?

Agar ustalar uchun alohida qoida kerak bo'lsa — `DELETE /provider/account {code}`:
- javob `200`;
- faol buyurtma bo'lsa `409`, `data.active_orders` bilan.

---

## Mavjud API'dagi kichik muammolar

1. **Ro'yxat javoblari bir xil emas:**
   - `provider/orders`: `data[]` + alohida `pagination`;
   - `provider/notifications`: `data.notifications[]` + `data.pagination`.

   Hammasi bitta formatda bo'lsin: `data.items[]`, `data.pagination`.
2. **`in_line` turi har xil:** `provider/profile` da `in_line` 0/1 (int), `line/status` da boolean. Bir xil bo'lsin.
3. **Statistika ochiq:** `provider/statistics` tokensiz ochiq va ustalarning telefon raqamlarini qaytaradi. Himoyalash kerak.
4. **Javobga xato:** `provider/reviews/{id}/reply` da `reply` bo'lmasa `500` qaytadi, `422` bo'lishi kerak.
5. **Narxlar string:** `price` ba'zan string (`"150000.00"`) keladi. Hamma joyda number bo'lsin.
6. **Regionlar bo'sh:** `public/regions/*` sinovda bo'sh qaytdi. Toshkent shahri va 12 ta tuman to'ldirilsin, `slug` bilan.

---

## Bog'liq fayllar (ilovada)

- `lib/core/constants/api_const.dart` — barcha ulangan endpointlar.
- `lib/core/helpers/static_mode.dart` — `STATIC_MODE=true` bilan backendsiz demo rejim.
- Har bir `features/*/data/data_source/*_remote_data_source.dart` — API yo'q joylar `// API:` izohi bilan belgilangan.
