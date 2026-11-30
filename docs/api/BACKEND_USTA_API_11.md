# Jobbank Usta — backend uchun vazifalar (11-bosqich)

**Sana:** 2026-11-30
**Bog'liq:** 9-bosqich (reyting xatosi) va 10-bosqich (chat push) hali ochiq.
Firebase / Play Market / App Store ishlari bu ro'yxatga kirmaydi.

---

## 1. Ustalar qidiruvida reyting kelmaydi 🔴 (yangi)

**So'rov:**
```
GET https://jobbank.uz/api/mobile/v1/public/providers?keywords=Muhammadzohid+Qahramonov&per_page=50
```
**Muammo:** qidiruv natijasidagi usta ma'lumotlarida reyting kelmayapti (yo'q yoki `0`), holbuki ustaga baho berilgan — usta ilovasidagi "Reyting va sharhlar" sahifasida (`GET /provider/reviews/summary`) reyting va sharhlar bor. Natijada mijoz ilovasida qidiruvda usta reytingsiz ko'rinadi.

**Kerak:**
- Har bir element (`data[]` / `data.items[]`) da:
  ```json
  { "average_rating": 4.8, "reviews_count": 12, "orders_count": 31 }
  ```
  — `GET /provider/reviews/summary` dagi qiymatlar bilan **bir xil** (bitta manbadan hisoblansin, 9-bosqich 1-band bilan birga).
- `GET /public/providers/{id}` → `provider.statistics.average_rating`, `reviews_count`, `rating_breakdown` ham shu qiymatlarni qaytarsin.
- Qidiruv natijalari keshlangan bo'lsa — yangi sharh kelganda kesh tozalansin.
- Reyting bo'yicha saralash (`sort=rating`) bo'lsa — shu maydon bo'yicha ishlasin.

**Tekshirish:** yuqoridagi so'rovdagi usta uchun `average_rating` ≈ `GET /provider/reviews/summary` → `average_rating` (usta tokeni bilan).

---

## 2. Usta sharhlarida mijoz rasmlari va avatar 🟡 (yangi)

Usta ilovasi endi sharhga biriktirilgan rasmlarni ko'rsatadi (bosilsa — to'liq ekranda). Swagger'da `GET /public/providers/{id}/reviews` elementida `images: ["https://…/reviews/a.jpg"]` bor.

**Kerak — xuddi shu format usta endpointlarida ham:**
- `GET /provider/reviews` — har bir sharhda `images: [url, …]` (to'liq URL, bo'lmasa `[]`).
- `GET /provider/services/{id}/reviews` — xuddi shunday.
- Sharhdagi `user` obyektida `avatar` (yo'q bo'lsa `null`, `ui-avatars.com` havolasi emas).
- Iloji bo'lsa — kichik nusxa: `images: [{ "url": "…", "thumb_url": "…" }]` (ilova ikkala formatni ham o'qiydi).

---

## 3. Chat: mijoz avatari va suhbatni o'chirish 🟢 (yangi)

- `GET /user/chats` → `peer.avatar` va buyurtma javoblaridagi `user.avatar` — usta ilovasi suhbatlar ro'yxati va chat sarlavhasida mijoz rasmini ko'rsatadi. Avatar yo'q bo'lsa `null`.
- **Suhbatni o'chirish:** usta ilovasida suhbatni bosib turib "O'chirish" mumkin. Hozircha bu faqat shu qurilmada (ro'yxatdan yashiriladi, yangi xabar kelsa yana chiqadi). Server tomonida saqlanishi uchun ixtiyoriy endpoint:
  ```
  DELETE /user/chats/{order_id}   → faqat shu foydalanuvchi uchun yashirish ("delete for me")
  ```
  `GET /user/chats` yashirilgan suhbatni yangi xabar kelguncha qaytarmasin.
