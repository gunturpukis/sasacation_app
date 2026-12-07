# Traveler Package API — Contract (Prerequisite for Flutter Fase 1)

> Status: **Approved — discovery + booking + payment + refund/payout implemented** — 07 Desember 2026
> Owner: Backend · Consumer: Flutter traveler app (`sasacation`, branch `v2`)
> Principle: additive; do **not** change existing `/api/*` contracts or the
> organization-scoped APIs. Evolve the existing schema.
>
> Implementation: `sasacation_backend/src/routes/travelerPackages.js`
> (`/api/traveler/*`), controller `travelerPackagesController.js`, tests
> `tests/traveler-packages.test.js` (13/13 pass). Payment intent/list reuse
> `orgPaymentsController` scoped helpers; the Midtrans webhook is unchanged
> and remains the source of truth.
>
> Settlement finalization: **Sasacation is merchant of record** (collects
> traveler funds). Payout operator + refund traceability implemented in
> `orgPaymentsController` (operator-scoped). Tax/refund **policy automation**
> still deferred; refund booking-status tetap ditangani manual oleh operator.

## 1. Why this exists

The backend already implements organizations, package catalog, departures,
package bookings + participants, and Midtrans package payments — **but every
package/departure/booking/payment route is organization-scoped and requires
`organizationAccess` (an active operator membership)**:

```
/api/organizations/:organizationId/packages
/api/organizations/:organizationId/departures
/api/organizations/:organizationId/departures/:departureId/bookings
/api/organizations/:organizationId/bookings/:bookingId/payment-intents
```

A traveler is not an organization member, so the Flutter app **cannot** book a
package today. This contract defines the minimal **public traveler** surface
that reuses the same tables/services without weakening operator tenancy.

## 2. Design constraints

- New routes live under `/api/traveler/*` (namespaced, additive). Old routes
  keep working unchanged.
- Discovery (list/detail/departures) is **public** (optional auth).
- Booking and payment require JWT and are authorized by **booking ownership**
  (`traveler_user_id = req.user.id`), *never* by a client-supplied org id.
- `organization_id` is always derived server-side from the departure/booking.
- Only `travel_packages.status = 'published'` are discoverable/bookable.
- Capacity is reserved atomically (existing conditional `UPDATE ... WHERE
  seats_taken + n <= capacity`), IDR only for payment.
- Money is exact numeric (NUMERIC(14,2)), never float.
- Package/departure terms are snapshotted at booking time.
- Midtrans webhook stays the single source of truth; client redirect is not
  proof of payment.

## 3. Endpoints

All responses use the existing envelope: `{ success: boolean, data?, message?, meta? }`.

### 3.1 `GET /api/traveler/packages`

Public. List published packages across all organizations.

Query: `q` (title/destination search), `destination`, `limit` (default 20, max
100), `offset`.
Response item (from `travel_packages` + first media):
```json
{
  "id": "uuid",
  "title": "3D2N Lombok Escape",
  "slug": "3d2n-lombok-escape",
  "description": "...",
  "destination": "Lombok",
  "duration_days": 3,
  "base_price": "1500000.00",
  "currency": "IDR",
  "booking_cutoff_days": 2,
  "cover_image": "storage-key-or-null",
  "organization": { "id": "uuid", "name": "Operator Name", "slug": "..." }
}
```

### 3.2 `GET /api/traveler/packages/:packageId`

Public. Only published. Adds `media[]`, `inclusions[]`, `exclusions[]`,
`itinerary_days[]` (with `activities[]`), and `departures[]` summary
(next bookable departures with `seats_available`). Missing/unpublished → 404
(anti-enumeration).

### 3.3 `GET /api/traveler/packages/:packageId/departures`

Public. Query `from`, `to` (ISO date), `limit`, `offset`. Returns only bookable
departures: `status in (scheduled, open)`, not past, within booking window,
`seats_taken < capacity`.
```json
{
  "id": "uuid",
  "package_id": "uuid",
  "departure_at": "...",
  "return_at": "...",
  "capacity": 20,
  "seats_taken": 5,
  "seats_available": 15,
  "unit_price": "1500000.00",
  "currency": "IDR",
  "booking_open_at": null,
  "booking_close_at": null,
  "status": "open"
}
```

### 3.4 `POST /api/traveler/packages/:packageId/departures/:departureId/bookings`

Auth required. Create a traveler package booking.

Body:
```json
{
  "participants": [
    { "full_name": "Nama", "email": "", "phone": "",
      "identity_number": "", "special_requests": "" }
  ],
  "customer_note": "optional",
  "expires_in_minutes": 30
}
```

Rules:
- `departureId` must belong to `packageId`; package must be `published`;
  departure must be bookable (else 409).
- Set `traveler_user_id = req.user.id` **server-side** (ignore any
  client-provided traveler_user_id). `organization_id` is taken from the
  departure. Do not create/lookup a `customers` row automatically unless a
  later decision requires it.
- Reserve seats atomically; on conflict → 409.
- Snapshot package/departure terms; total = unit_price × participant count.
- Return 201 with booking + participants; expiry default 30 min.

Response:
```json
{
  "success": true,
  "data": {
    "booking": { "id": "uuid", "booking_code": "BK-...", "status": "pending",
      "participant_count": 2, "subtotal": "...", "total": "...",
      "currency": "IDR", "departure_id": "uuid", "expires_at": "..." },
    "participants": [ { "id": "uuid", "full_name": "Nama" } ]
  }
}
```

### 3.5 `GET /api/traveler/package-bookings`

Auth. List current user's package bookings (`traveler_user_id = req.user.id`),
newest first, paginated. Include `package_title`, `destination`,
`departure_at`, status, total, currency.

### 3.6 `GET /api/traveler/package-bookings/:bookingId`

Auth + ownership. Return booking, participants, status history, and latest
payment attempt status. Non-owner or missing → 404 (anti-enumeration).

### 3.7 `POST /api/traveler/package-bookings/:bookingId/payment-intents`

Auth + ownership. Reuse the existing package payment-intent logic
(`packagePaymentService`, `package_payment_attempts`) but authorize by
`booking.traveler_user_id = req.user.id` instead of `organizationAccess`.
Booking must be `pending`, IDR, total > 0; reuse an active intent if present.
Response: same `attemptView` shape as the organization endpoint
(`id, status, amount, currency, snap_token, redirect_url, expires_at, paid_at`).

### 3.8 `GET /api/traveler/package-bookings/:bookingId/payments`

Auth + ownership. List payment attempts for the booking.

 ### 3.9 `POST /api/traveler/package-bookings/:bookingId/cancel`

 Auth + ownership. Cancel hanya saat `pending`; lepas kursi tepat sekali; catat `booking_status_history`. Booking `confirmed` **tidak dapat dibatalkan oleh traveler** (409). Refund untuk booking `confirmed` hanya diproses secara manual oleh operator di luar alur ini.

### 3.10 Webhook (already exists, unchanged)

`POST /api/package-payments/webhook/midtrans` stays as-is. It already verifies
the Midtrans signature, dedupes events, and transitions bookings idempotently.
No new webhook route. For `transaction_status` `refund`/`partial_refund` it now
also reconciles the refund ledger and reverses an unpaid payout (see 3.11).

### 3.11 Operator refund & payout (organization-scoped, Phase 3 completion)

Semua di bawah `/api/organizations/:organizationId` (butuh `organizationAccess`).
Nominal uang dari server, bukan client.

- `POST /bookings/:bookingId/refunds` — body opsional `{ amount?, reason? }`.
  Syarat: booking IDR & punya attempt `settlement`/`capture`/`partial_refund`.
  Default `amount` = sisa yang belum direfund. Membuat baris `package_refunds`
  (`status='processing'`, `provider_refund_id` dari gateway) dan memanggil
  `packagePaymentService.refundTransaction`. Status final datang dari webhook
  (`refund`/`partial_refund`) → `status='succeeded'`, `gateway_status`, `resolved_at`.
  Refund penuh membatalkan payout yang masih `pending` (`payout_status='failed'`).
  Booking status **tidak** diubah otomatis (kebijakan manual operator).
- `GET /bookings/:bookingId/refunds` — daftar refund ledger booking.
- `GET /payouts` — daftar attempt dengan `payout_status IN ('pending','paid','failed')`
  + ringkasan (`pending_net`, `paid_net`, `failed_net`, `count`).
- `POST /payouts/:attemptId/settle` — body `{ status: 'paid'|'failed', reference?, note? }`.
  Hanya untuk attempt lunas dengan `payout_status='pending'`; menulis state ke
  attempt (`payout_status`, `payout_paid_at`, `payout_reference`, `payout_note`)
  dan baris ledger append-only `package_payouts`.

Kolom baru: `package_payment_attempts.payout_paid_at/payout_reference/payout_note`,
tabel `package_refunds` + `package_payouts`. Migrasi: `db:migrate:org-payouts`,
`db:migrate:org-refunds`.

### 3.12 `GET /api/traveler/package-bookings/:bookingId/trip`

Auth + ownership (non-owner → 404). Read-only trip operations info untuk
traveler: `{ booking_id, booking_status, departure{ id, departure_at,
return_at, package_title, destination }, trip | null }`. `trip` null bila
operator belum membuat trip untuk departure tersebut (trip dibuat manual via
`POST /api/organizations/:id/trips { departure_id }`). Hanya status & timestamp
trip yang diekspos — tanpa notes/tasks/assignment/payout operator.

## 4. Authorization & security invariants

1. Public endpoints expose only `published` packages; never drafts/archived.
2. Booking/payment ownership is `traveler_user_id`; client-supplied org/role
   ids are ignored.
3. Cross-user access returns 404, not 403, to avoid enumeration.
4. Seat reservation and expiry reuse the existing atomic/exactly-once logic.
5. Duplicate/late webhooks must not duplicate confirmations or regress
   terminal states (existing behavior, keep it).
6. Never log tokens/participant identity data.
7. Rate-limit booking/payment endpoints (reuse existing limiter).

## 5. Mapping to existing tables (no new tables required)

| Need | Existing source |
|---|---|
| Packages/media/itinerary | `travel_packages`, `package_media`, `package_inclusions/exclusions`, `package_itinerary_days/activities` |
| Departures | `departures` |
| Booking + participants | `package_bookings`, `booking_participants`, `booking_status_history` |
| Payment | `package_payment_attempts`, `packagePaymentService`, webhook |
| Ownership | `package_bookings.traveler_user_id` |
| Org tenant | derived from `departures.organization_id` |

If a lightweight `customer_note` is wanted, reuse `booking_participants.special_requests`
or add a nullable column later — not required for MVP.

## 6. Error model

- `400` invalid input / bad UUID / invalid participants.
- `401` missing/invalid JWT (booking/payment).
- `404` package unpublished/missing, departure mismatch, booking not owned.
- `409` departure not bookable, capacity exhausted, booking not pending/expired.
- `500` unexpected; no stack traces in production.

## 7. Backward compatibility

- Existing `/api/organizations/*`, hotel `bookings`, `payments`, `checkout`
  routes are untouched.
- No `ALTER`/`DROP` on existing tables for this slice.
- Flutter continues to use existing hotel/explore endpoints until it migrates.

## 8. Open decisions (resolve before implementation)

1. Merchant of record: **Sasacation mengumpulkan dana traveler dan menyalurkannya ke operator**. Payout dilakukan saat booking `confirmed`; komisi Sasacation **12%** dari total booking (dikonfigurasikan via `PAYOUT_COMMISSION_RATE_PCT`, default 12%, reversible). Net payout = total − komisi, dicatat pada `package_payment_attempts` (kolom `commission_amount`, `net_amount`, `payout_status`).
2. Apakah booking `confirmed` bisa dibatalkan traveler, dan kebijakan refundnya? **Tidak** — hanya `pending` yang bisa dibatalkan (kursi dilepas tepat sekali). Refund `confirmed` diproses oleh operator lewat endpoint refund (3.11) dengan jejak ledger; status booking tetap diputuskan manual oleh operator (tidak diubah otomatis oleh webhook refund).
3. Default seat-hold duration 30 menit (`BOOKING_HOLD_MINUTES`, maks 1440); apakah operator-configurable belum ditetapkan.
4. **`customers` otomatis dibuat per booking** untuk CRM organisasi (link via `traveler_user_id`, `source='booking'`); `customer_id` diisi di `package_bookings`.

## 9. Test plan (backend, `node --test`)

1. Published-only: draft/archived package absent from list/detail (404).
2. Booking requires auth; unauthenticated → 401.
3. `traveler_user_id` cannot be spoofed; ownership enforced on read/pay/cancel.
4. Departure from another package/org → 404; unpublished → 404.
5. Concurrent last-seat bookings → exactly one 201, one 409.
6. Expired pending booking releases seats exactly once.
7. Payment intent reuses active intent; non-owner pay → 404.
8. Duplicate Midtrans webhook → single confirmation, no duplicate ledger.
9. Cross-user booking access → 404.
10. Legacy org/hotel routes unchanged (regression).

## 10. Flutter consumer contract (after approval)

- Add `PackageModel`, `DepartureModel`, `PackageBookingModel`, `Participant`
  models and `PackageRepository` (Dio via `ApiClient`).
- Add routes: package list/detail, departure selection, participant form,
  booking status, payment (reuse Snap `redirectUrl` + status polling pattern
  from the hotel checkout).
- Prices rendered as IDR (exact numeric from server); do not compute payable
  totals client-side.
