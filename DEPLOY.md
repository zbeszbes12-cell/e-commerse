# Saytni internetga chiqarish (doimiy ishlaydigan havola)

GitHub **kodni** saqlaydi, lekin Node.js serverini ishga tushirmaydi. Shuning uchun
`github.io` havolasi bu loyihada ishlamaydi (GitHub Pages faqat statik saytlar uchun).
Doimiy ishlaydigan sayt uchun server kerak. Quyida uchta yo'l bor.

> Muhim: saytning haqiqiy ma'lumotlari (`data/shop.db` va `data/uploads/`) GitHub'ga
> yuborilmaydi — ular maxfiy va katta. Yangi serverga ularni alohida ko'chirish kerak
> (quyidagi "Ma'lumotlarni ko'chirish" bo'limi).

---

## 1-yo'l. Render.com (eng oson, pullik — ~$7.25/oy)

Doimiy ishlaydi, uxlab qolmaydi, diskdagi ma'lumot saqlanadi.

1. https://render.com da GitHub bilan ro'yxatdan o'ting.
2. **New → Blueprint** → `zbeszbes12-cell/e-commerse` repozitoriysini tanlang.
3. Render `render.yaml` ni o'qiydi. So'ralganda:
   - `BASE_URL` = `https://<xizmat-nomi>.onrender.com` (Render beradigan manzil)
   - `ADMIN_PASSWORD` = kuchli parol (kamida 8 belgi)
4. **Apply** → deploy tugaydi. Havola: `https://<xizmat-nomi>.onrender.com`.

Ma'lumotlarni yuklash: Render dashboard → xizmat → **Shell**:
```bash
# lokal kompyuterda:
tar -czf texnoqurilma-data.tar.gz data/shop.db data/uploads
# faylni Render Shell'ga yuklang (yoki `scp`), so'ng:
tar -xzf texnoqurilma-data.tar.gz -C /app
```
Keyin xizmatni **Restart** qiling. `BASE_URL` ni o'zgartirsangiz, qayta deploy qiling.

---

## 2-yo'l. VPS / Oracle Cloud Always Free (doimiy, arzon yoki tekin)

Oracle Always Free uchun qadam-baqadam qo'llanma: **[deploy/oracle-README.md](deploy/oracle-README.md)**
(tayyor skript: `deploy/oracle-setup.sh` — Node 24, Caddy HTTPS, systemd, firewall).

Docker o'rnatilgan har qanday Linux serverda ham ishlaydi (Uzbek VPS va h.k.).

```bash
# serverda:
git clone https://github.com/zbeszbes12-cell/e-commerse.git
cd e-commerse
cp .env.example .env
nano .env          # BASE_URL=https://sizning-domen.uz, ADMIN_PASSWORD=..., TRUST_PROXY=1
docker compose up -d --build
```

Sayt `http://server-ip:3000` da ochiladi. HTTPS va domen uchun oldiga Caddy yoki Nginx qo'ying:

```
# Caddyfile
sizning-domen.uz {
    reverse_proxy 127.0.0.1:3000
}
```

`.env` da `BASE_URL=https://sizning-domen.uz` va `TRUST_PROXY=1` bo'lishi shart
(secure cookie va to'g'ri IP aniqlash uchun).

Yangilash:
```bash
git pull
docker compose up -d --build
```

---

## 3-yo'l. Shu kompyuterda 24/7 + tunnel (tekin, lekin kompyuter yoniq turishi kerak)

Kompyuter o'chsa yoki internet uzilsa, sayt ham to'xtaydi. Doimiy ishlashi kerak bo'lsa,
1- yoki 2- yo'lni tanlang.

```bash
npm start
# boshqa terminalda (Cloudflare quick tunnel):
cloudflared tunnel --url http://localhost:3000
```

`https://<tasodifiy>.trycloudflare.com` havolasi beriladi. Har safar qayta ishga
tushirilganda havola o'zgaradi. Doimiy nom uchun Cloudflare hisobi + domen kerak.

---

## Ma'lumotlarni ko'chirish (lokal → server)

Lokal kompyuterda (loyiha papkasida):
```bash
tar -czf texnoqurilma-data.tar.gz data/shop.db data/uploads
```
Fayl hajmi ~200 MB. Uni serverga yuklang va `data/` ichiga oching:
```bash
tar -xzf texnoqurilma-data.tar.gz
```

SQLite bazani toza ko'chirish uchun avval serverni to'xtating yoki `wal_checkpoint`
qiling. Eng oson: lokalda `npm run backup` bilan nusxa oling, `data/backups/` dagi
`.db` faylni serverga `data/shop.db` sifatida qo'ying, rasmlarni esa
`data/uploads/` ga ko'chiring.

---

## Tekshirish

- `GET /healthz` → `{"ok":true}`
- Admin: `/admin` (email + `ADMIN_PASSWORD`)
- To'lov rejimi: `.env` da `PAYMENT_MODE=test` (sinov) yoki `live` (haqiqiy Payme/Click)
- Telegram bot va AI uchun tokenlar `.env` da

## Xavfsizlik

- `.env` faylini hech qachon GitHub'ga yoki begonaga bermang.
- `ADMIN_PASSWORD` kuchli bo'lsin; birinchi kirishdan keyin almashtiring.
- `BASE_URL` https bo'lsa cookie'lar `Secure` bo'ladi.
- Doimiy zaxira: `npm run backup` (baza `data/backups/` ga tushadi).
