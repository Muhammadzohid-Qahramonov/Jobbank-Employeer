# Jobbank Usta — backend uchun vazifalar (9-bosqich)

**Sana:** 2026-11-30
**Asos:** 8-bosqich (`BACKEND_USTA_API_8.md`) bajarildi deb xabar berildi. Ilova tomonidan tekshirish natijasi va yangi topilgan xato quyida.
MyID bu ro'yxatga kirmaydi.

> **Eslatma:** Firebase (konfiguratsiya fayllari, APNs kaliti, konsol sozlamalari) va Google Play / App Store bilan bog'liq ishlarni mobil jamoa o'zi bajaradi. 8-bosqich faylidagi 4-band (Firebase fayllari) va do'konga oid izohlar **bekor qilinadi**. Push'ni **yuborish** (FCM orqali server tomonidan) va push `data` formati esa backend vazifasi bo'lib qoladi.

---

## 1. Profilda reyting `0` keladi, lekin ustaga baho berilgan 🔴 (yangi)

**Muammo:** profil sahifasi yangilanganda `GET /provider/profile` ustaning reytingini `0` qaytaradi. Shu ustaning sharhlar sahifasida esa reyting bor: `GET /provider/reviews/summary` → `average_rating > 0`, ro'yxatda baholangan sharhlar ko'rinadi. Demak reyting bir joyda hisoblanadi, boshqa joyda yo'q.

**Tekshirish kerak bo'lgan maydonlar (bir xil qiymat qaytishi shart):**

| Endpoint | Maydon | Hozir |
|---|---|---|
| `GET /provider/profile` | `profile.rating` | **0** |
| `GET /provider/profile` | `statistics.average_rating` | tekshiring |
| `GET /provider/profile` | `statistics.total_reviews`, `profile.total_jobs` | tekshiring |
| `GET /provider/dashboard` | `rating` | tekshiring |
| `GET /provider/reviews/summary` | `average_rating`, `total_reviews` | **to'g'ri** (masalan 4.8) |

**Kerak:**
- Barcha joylarda reyting **bitta manbadan** hisoblansin — ustaga tegishli sharhlarning o'rtachasi (`reviews/summary` dagi kabi), 1 xona aniqlikda.
- Agar `users.rating` / `providers.rating` ustuni ishlatilsa, u har yangi sharhda (va sharh o'chirilganda) yangilansin. Mavjud ustalar uchun bir martalik qayta hisoblash (migration yoki artisan buyrug'i) bajarilsin.
- `profile` keshi (`provider/profile` keshlanadi) yangi sharh kelganda tozalansin. Aks holda eski `0` qaytaveradi.
- `statistics.total_reviews` va `profile.total_jobs` ham shu tarzda tekshirilsin (6-bosqichda "`total_jobs` va `rating` doim 0 qaytar edi — tuzatildi" deb yozilgan edi, lekin muammo qaytgan).

> Ilova vaqtincha o'zini himoya qiladi: `profile.rating` 0 bo'lsa, `statistics.average_rating`, so'ng `reviews/summary` ishlatiladi. Bu vaqtinchalik yechim, backendda tuzatilishi kerak.

---

## 2. 8-bosqich bandlari — swagger'da ko'rinmayapti 🟡

Swagger (`https://jobbank.uz/swagger/api-docs.json`) 30-noyabr ertalabdan beri **o'zgarmagan** (hajmi bir xil). 8-bosqichdagi o'zgarishlarning hech biri unda yo'q. Serverga ilova muhitidan bevosita so'rov yuborib bo'lmaydi, shuning uchun bajarilganini faqat swagger yoki sizning javobingiz orqali tekshira olamiz.

Iltimos, quyidagilarni **swagger'ga kiriting** yoki shu faylga javob tariqasida qisqa izoh yozing (`BACKEND_DONE_8.md` kabi):

| 8-bosqich bandi | Swagger'da hozir | Nima kerak |
|---|---|---|
| 1. Holat o'zgarganda bildirishnoma + push | Provider turlari: faqat `new_order, quick_order, order_cancelled, order_status, new_review, weekly_report, schedule_reminder, profile_verified, chat_message, system` | Yangi turlar (`order_accepted`, `order_started`, `order_completed`, `order_rejected`, `order_taken`) yoki mavjud turlar bilan qanday yechilgani; mijoz tomoni (`user/notifications`) turlari; Android kanallari |
| 2. Obuna tugashi bildirishnomasi | `subscription_expiring` / `subscription_expired` yo'q | Turlar, `data` maydonlari, cron vaqti |
| 3. `app-config` → `provider_app` | Faqat yuqori darajadagi `android` / `ios` (mijoz ilovasi `uz.jobbank.app`), `support_*` yuqori darajada | `provider_app.{android,ios}.{min_version, latest_version, store_url}` maydonlari (qiymatlarini biz beramiz, backend faqat saqlab, qaytaradi); `terms_url`, `privacy_url` |
| 5. Pusher nomlari | `websocket/config`: kanal `provider.123`, hodisalar `new_order, new_tezkor_order, tezkor_order_accepted, order_status_updated, order_removed`; tavsifda `order_taken`, `order_status_reminder` | Bitta rasmiy ro'yxat: kanal nomi (`private-` prefiks bilanmi), har hodisa payload misoli |
| 6. Maxfiylik / "Biz haqimizda" | Mexanizm bor, matn kiritilmagani bilinmaydi | Matn kiritilganini tasdiqlang (3 tilda) |
| 7. Haftalik hisobot / eslatma | — | `.env` bayroqlari yoqilganini tasdiqlang |
| 8. Swagger kamchiliklari | `dashboard` 200 javobi sxemasiz; `provider/orders` sxemasida faqat `data[]`; `provider/notifications` sxemasida faqat eskirgan `notifications` | Sxema va misollar |

---

## 3. Javob formati 🟢

Keyingi safar bajarilgan ishlar bo'yicha `BACKEND_DONE_N.md` faylini (6-bosqichdagidek: band raqami, holat, o'zgargan endpointlar) yuborsangiz va swagger'ni bir vaqtda yangilasangiz, ilovaga ulash va tekshirish ancha tezlashadi.
