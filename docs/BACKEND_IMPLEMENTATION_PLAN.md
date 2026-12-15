# Backend Implementation Plan — Sasacation (Partner: Flutter Traveler v3)

## 1. Tujuan dan Prinsip

Menjadi single source of truth untuk pricing, availability, booking, payment, dan permissions yang dikonsumsi oleh `sasacation_app` branch `v3`.

- Backend source of truth: harga, ketersediaan, booking, pembayaran, dan permission.
- Tidak percaya client-supplied organization/role claims tanpa membership validation.
- Payment redirect / deep link bukan bukti pembayaran berhasil.
- Tidak menghitung final payable amount di client-side.

## 2. Endpoint Kontrak Traveler (`/api/traveler/*`)

Envelope response: `{ success, data, meta? }`

| Area | Endpoint | Catatan |
|---|---|---|
| Package | `GET /api/traveler/packages` | Publik, guest-accessible |
| Package Detail | `GET /api/traveler/packages/:id` | Key `itinerary`, organisasi flat |
| Departure | `GET /api/traveler/departures/:id` | Status, tanggal, batas waktu, sisa seat, harga, batas peserta |
| Booking | `POST /api/traveler/bookings` | Idempotency, cegah overbooking |
| My Bookings | `GET /api/traveler/bookings` | History booking traveler |
| Booking Detail | `GET /api/traveler/bookings/:id` | Status lifecycle yang jelas |
| Payment | `POST /api/traveler/payments` | Midtrans, webhook, rekonsiliasi status |
| Payment History | `GET /api/traveler/payments` | Riwayat transaksi |
| Auth / Profile | `GET /api/traveler/profile` | 401 clear session, error jaringan retry |
| Explore / Hotel | `GET /api/traveler/explore`, `GET /api/traveler/hotels` | Publik |
| Wishlist | `GET/POST/DELETE` | Lokal guest, sinkron saat login |

## 3. Schema Perlu Konfirmasi (Dari Backend)

Sebelum perubahan DTO/adapter di Flutter, konfirmasi bentuk payload berikut:

### `itinerary`
1. Response detail package (`GET /api/traveler/packages/:id`) — apakah key data package detail bernama `itinerary` atau `itinerary_days[]`?
2. Apakah `itinerary` adalah array of objects dengan field apa saja (mis. `day`, `title`, `description`, `activities`)?
3. Apakah ada field meta tambahan di dalam `itinerary` (mis. `total_days`, `start_date`, `end_date`)?
4. Apakah structure `itinerary` konsisten antara environment development dan staging?

### `organization`
1. Response detail package — apakah data organisasi dalam bentuk flat (`organization_id`, `organization_name`, `organization_slug`) atau nested (`organization: { id, name, slug, ... }`)?
2. Apakah field organisasi selalu ada di detail package, atau opsional (nullable)?
3. Apakah ada field organisasi tambahan (mis. `role`, `member_status`, `verified_at`) yang perlu dipertimbangkan Flutter?

### Umum
1. Apakah envelope response selalu `{ success, data, meta? }` untuk semua endpoint `/api/traveler/*`?
2. Apakah error response menggunakan envelope yang sama dengan field `message` dan `code`?
3. Apakah ada versioning strategi untuk perubahan kontrakt API di masa depan?
4. Base URL dan environment yang digunakan untuk validasi (development/staging), tanpa membagikan secret atau credential.

## 4. Validasi Sisi Server (Wajib)

Backend wajib memvalidasi berikut, tidak hanya diandalkan pada client:

- Status departure.
- Tanggal dan batas waktu pemesanan.
- Sisa seat dan kapasitas departure.
- Harga (tidak dipercaya dari client).
- Batas peserta.
- Status organisasi / operator.
- Konflik booking bersamaan (race condition seat terakhir).
- Idempotency pada pembuatan booking dan payment intent.

## 5. Pembayaran (Midtrans)

- Payment intent dan callback/webhook Midtrans.
- Rekonsiliasi status pembayaran dari backend / payment provider.
- Status pembayaran final berasal dari backend / payment provider, bukan dari redirect klien.
- Pembatalan, refund, dan perubahan peserta.
- Retry tidak boleh membuat booking atau payment intent duplikat.

## 6. Auth & Permission

- Session store di Flutter (shared preferences / secure storage).
- Validasi membership di backend, tidak diandalkan pada client-supplied org/role.
- 401 → clear session.
- Error jaringan → state tetap, tampilkan retry.

## 7. Pengujian & CI

- Backend: `npm test` (node --test tests/).
- Migrations: `npm run db:migrate:<name>`.
- Seed: `npm run db:seed`.
- Contract fixture untuk payload JSON backend.
- Serialization / deserialization tests.
- CI sequence Flutter: `flutter pub get` → `flutter analyze --no-fatal-infos` → `flutter test` → `flutter build apk --debug`.
- Branch backend `main@50aa76f` dipasangkan dengan Flutter `v3`.

## 8. Out of Scope Flutter

Berikut berada di sisi backend, Operator Workspace, atau infrastruktur, bukan Flutter traveler:

- Operator Workspace: package, departure, participant, booking, customer, dan operational management.
- Tenancy, RBAC, business rules, payment reconciliation, AI orchestration, integrations, audit trail.
- Infrastruktur: deployment, observability, scaling, backup, disaster recovery, security operations.
- Multi-agent swarm, advanced route optimization, multi-currency ledger, open travel protocol.

## 9. Acceptance Criteria Minimum

- Pengguna dapat melihat package dan departure yang tersedia.
- Detail harga, kapasitas, dan status berasal dari backend.
- Backend mencegah overbooking.
- Booking memiliki ID dan status lifecycle yang jelas.
- Payment status berasal dari sumber otoritatif backend / payment provider.
- Retry tidak membuat booking atau payment intent duplikat.
- Error jaringan dan server ditampilkan berbeda dari empty state.
- Booking detail dapat dimuat kembali setelah aplikasi ditutup / dibuka.
- Response backend memiliki schema yang terdokumentasi.
- Model Flutter dapat mem-parsing payload valid.
- Payload null / missing / malformed memiliki perilaku yang diuji.
- Perubahan kontrak memiliki versioning atau strategi backward compatibility.
- Contract tests dijalankan pada CI.
