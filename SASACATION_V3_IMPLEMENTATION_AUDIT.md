# SASACATION V3 — Implementation Audit & Alignment Report

> **Dokumen audit terpadu** untuk memetakan dokumentasi produk/teknis Sasacation terhadap implementasi Flutter pada repository `sasacation_app`, branch `v3`.
>
> **Baseline audit:** 9 Desember 2026  
> **Repository:** `https://github.com/gunturpukis/sasacation_app`  
> **Branch:** `v3`  
> **Commit yang diaudit:** `ce54ad84546b64283e6e78707718723a95391dc1`  
> **Metode:** inspeksi statis dokumentasi dan source code. Belum merupakan hasil end-to-end runtime test.

---

## 1. Tujuan dan ruang lingkup

Dokumen ini menjadi satu referensi untuk:

1. Merangkum kondisi implementasi aplikasi Flutter Sasacation pada branch `v3`.
2. Memetakan dokumen produk, desain, dan arsitektur di `docs/` terhadap implementasi.
3. Memisahkan fitur yang sudah tersedia, sebagian tersedia, belum terbukti, dan memang berada di luar scope aplikasi Traveler.
4. Mencatat ketidaksesuaian kontrak API, design system, arsitektur, CI, dan testing.
5. Menetapkan urutan tindak lanjut tanpa melakukan rewrite dari awal.

Audit ini berfokus pada repository Flutter. Integrasi backend hanya dapat dinyatakan valid setelah kontrak dan implementasi backend pada branch yang tepat diperiksa bersama.

### Batasan audit

- Status “terlihat di source code” tidak otomatis berarti fitur telah lolos pengujian end-to-end.
- Status API yang berpotensi mismatch harus diverifikasi terhadap response backend aktual.
- Dokumen MTS yang menggambarkan visi jangka panjang tidak boleh dianggap sebagai kewajiban MVP Flutter.
- Tidak semua mockup HTML/PNG telah diuji secara visual pada perangkat. Penilaian desain di sini terutama berdasarkan dokumen aturan desain dan source code yang diperiksa.

---

## 2. Baseline repository

### 2.1 Kondisi branch

| Item | Hasil |
|---|---|
| Repository | `sasacation_app` |
| Branch | `v3` |
| HEAD | `ce54ad84546b64283e6e78707718723a95391dc1` |
| Commit message | `fix(design): selaraskan copy nav, CTA, estimasi USD, dan kurs live; tambah gap audit` |
| Relasi terhadap `v2` | `v3` tercatat 3 commit di depan dan 0 commit di belakang pada saat audit |
| File di bawah `lib/` | 136 |
| Repository/data repository | 18 |
| Model | 12 |
| Kelompok BLoC/Cubit | 7 |

### 2.2 Struktur implementasi

```text
lib/
├── core/
├── data/
│   ├── api/
│   ├── model/
│   └── repo/
├── l10n/
├── route/
├── ui/
│   ├── ai/
│   ├── booking/
│   ├── checkout/
│   ├── explore/
│   ├── groups/
│   ├── home/
│   ├── hotels/
│   ├── packages/
│   ├── profile/
│   ├── search/
│   ├── trip/
│   └── widget/
├── utils/
└── viewmodel/
```

### 2.3 Teknologi dan pola yang terlihat

- Flutter/Dart.
- BLoC/Cubit untuk state management.
- Dio untuk HTTP client.
- GoRouter untuk navigasi.
- Firebase untuk layanan seperti authentication, messaging, dan crash reporting.
- SharedPreferences dan secure storage untuk penyimpanan lokal.
- Google Fonts untuk tipografi.
- Pemisahan praktis antara `ui`, `viewmodel`, `data/model`, `data/repo`, `data/api`, `route`, dan `core`.

**Kesimpulan:** fondasi aplikasi sudah terbentuk dan cukup banyak fitur traveler telah tersedia. Struktur ini sebaiknya dikembangkan secara bertahap, bukan diganti total.

---

## 3. Peta dokumentasi yang diaudit

### 3.1 Dokumen utama di `docs/`

| Dokumen | Peran dalam pemetaan |
|---|---|
| `docs/AGENTS.md` | Panduan kerja dan aturan repository untuk agent/developer |
| `docs/AI_FEATURES_BE_PLAN.md` | Rencana fitur AI dan kebutuhan backend |
| `docs/ORGANIZATION_FOUNDATION.md` | Fondasi organisasi, tenancy, dan akses operator |
| `docs/SASACATION_MASTER_SPEC.md` | Spesifikasi induk produk dan sistem |
| `docs/SASACATION_PRODUCT_STRATEGY.md` | Arah bisnis, positioning, target pasar, dan prioritas produk |
| `docs/TRAVELER_PACKAGE_API_CONTRACT.md` | Kontrak API untuk pengalaman package di aplikasi traveler |

### 3.2 Dokumen desain di `docs/design_sasacation/`

Dokumen yang masuk dalam pemetaan:

- `DESIGN_SYSTEM_RULES.md`
- `GAP_AUDIT_2026-12-08.md`
- `REDESIGN_SCREEN_MAP.md`
- `audit_design_system_sasacation_multi_disciplinary_board.md`
- `mts_vol_1_executive_handbook.md`
- `mts_vol_2_product_handbook.md`
- `mts_vol_3_engineering_architecture_system_design.md`
- `mts_vol_4_security_edge_privacy_offline_protocols.md`
- `mts_vol_5_ai_agentic_workflows_multi_agent_swarm.txt`
- `mts_vol_6_multi_currency_travel_wallet_fintech_rails_payment_architecture.md`
- `mts_vol_7_open_travel_protocol_partner_ecosystem.md`
- `mts_vol_8_cloud_infrastructure_resilience.txt`
- `roadmap_implementasi_terpadu_interactivity_design_system_states_flutter_clean.md`
- `sasacation_master_spec.md`
- `sasacation_design_system_v1.1_production_spec.md`
- `sasacation/DESIGN.md`
- `sasacation_design_system_v1.1/DESIGN.md`

Folder tersebut juga memuat mockup HTML dan aset gambar. Keberadaan mockup tidak membuktikan bahwa seluruh state dan interaksi sudah diimplementasikan pada Flutter.

### 3.3 Cara membaca status

| Status | Arti |
|---|---|
| **Implemented** | Implementasi atau struktur fiturnya terlihat di source code yang diaudit |
| **Partial** | Sebagian alur/komponen tersedia, tetapi belum memenuhi keseluruhan spesifikasi |
| **Not evidenced** | Belum ditemukan bukti implementasi yang cukup pada source code yang diperiksa |
| **Backend-dependent** | Tidak dapat dipastikan hanya dari repository Flutter |
| **Out of Flutter scope** | Secara arsitektur lebih tepat berada di backend, Operator Workspace web, atau infrastruktur |

Status ini bukan tanda bahwa seluruh acceptance test sudah lulus.

---

## 4. Ringkasan kesesuaian produk dan implementasi

| Area | Status | Temuan |
|---|---|---|
| Traveler mobile foundation | **Implemented** | Aplikasi Flutter memiliki struktur layar, navigasi, state management, data layer, dan integrasi layanan |
| Home dan discovery | **Implemented / Partial** | Home, explore, pencarian, destination, dan discovery tersedia; kelengkapan state dan konsistensi desain perlu validasi lanjutan |
| Hotel journey | **Implemented / Partial** | Pencarian/detail hotel dan alur booking terkait tersedia; perlu pengujian lifecycle end-to-end |
| AI travel assistant | **Partial** | Chat/AI dan beberapa alur perencanaan tersedia; orkestrasi multi-agent belum terbukti |
| Trip planning dan itinerary | **Partial** | Trip planner dan hasil rencana perjalanan tersedia; optimasi rute/telemetri real-time tingkat lanjut belum terbukti |
| Group travel | **Implemented / Partial** | Fitur grup, polling, dan task terlihat; perlu validasi sinkronisasi, permission, dan edge cases |
| Package discovery | **Implemented** | Model, repository, list, detail, dan booking screens tersedia |
| Package booking lifecycle | **Partial** | Alur booking dan pembayaran terlihat; integrasi backend, status final, pembatalan, refund, dan concurrency perlu diuji |
| Payment | **Partial / Backend-dependent** | Integrasi checkout/Midtrans terlihat; lifecycle pembayaran penuh belum dapat dinyatakan terverifikasi |
| Travel profile/preferences | **Implemented / Partial** | Repository dan UI profil/preferensi terlihat; penanganan error perlu diperbaiki |
| Compare hotels | **Partial** | Fitur perbandingan ada, tetapi fallback data dapat menampilkan nilai seolah-olah valid |
| Live companion/on-trip AI | **Partial / Not evidenced** | Beberapa layar atau alur pendamping perjalanan terlihat; telemetry dan kemampuan real-time penuh belum terbukti |
| Organization tenancy dan RBAC | **Backend-dependent / Not evidenced in traveler app** | Fondasi organisasi didokumentasikan; aplikasi traveler bukan tempat utama untuk mengelola organisasi dan role operator |
| Operator Workspace | **Out of Flutter scope** | Pengelolaan operator sebaiknya menjadi aplikasi web/workspace tersendiri |
| Multi-agent swarm | **Not evidenced** | Belum ada bukti implementasi orkestrasi multi-agent yang lengkap pada Flutter |
| Offline-first CRDT | **Not evidenced** | Spesifikasi jangka panjang belum terbukti terimplementasi |
| Multi-currency ledger/wallet | **Not evidenced** | Dokumen arsitektur bukan bukti bahwa ledger dan wallet sudah tersedia |
| Open travel protocol/partner ecosystem | **Not evidenced** | Perlu implementasi backend dan integrasi partner |
| Cloud resilience | **Out of Flutter scope / Backend-dependent** | Perlu diverifikasi pada infrastruktur dan backend |

---

## 5. Pemetaan fitur yang sudah terlihat di Flutter

### 5.1 Traveler experience

Source code yang diperiksa menunjukkan area berikut:

- Home.
- Explore dan discovery.
- Search.
- Hotel list/detail dan fitur hotel terkait.
- Destination detail.
- Wishlist.
- Nearby dan featured hotel.
- AI chat dan smart search.
- Trip planner dan hasil rencana perjalanan.
- Hotel comparison.
- Travel profile/preferences.
- Trip management.
- Group travel, polling, dan task.
- Package list, detail, booking, daftar booking, dan detail booking.
- Checkout dan integrasi pembayaran.

**Catatan:** daftar ini adalah inventaris kemampuan yang tampak pada source code, bukan pernyataan bahwa setiap flow sudah production-ready.

### 5.2 Package booking

Lokasi implementasi yang diperiksa:

```text
lib/data/model/package_model.dart
lib/data/repo/package_repository.dart
lib/ui/packages/
├── package_list_screen.dart
├── package_detail_screen.dart
├── package_booking_screen.dart
├── package_bookings_screen.dart
├── package_booking_detail_screen.dart
└── package_widgets.dart
```

Alur yang terlihat:

```text
Package discovery
    ↓
Package detail
    ↓
Select departure
    ↓
Participant form
    ↓
Create booking
    ↓
Payment intent / checkout
    ↓
Booking status
```

Pemisahan package booking dari hotel booking merupakan keputusan yang tepat. Keduanya memiliki domain, lifecycle, dan data yang berbeda; jangan dipaksakan menjadi satu model booking generik tanpa batas domain yang jelas.

Hal yang masih perlu divalidasi:

- Kapasitas departure dan race condition ketika beberapa pengguna memesan seat terakhir.
- Validasi harga dan ketersediaan di server.
- Idempotency saat membuat booking/payment intent.
- Payment callback/webhook dan rekonsiliasi status.
- Pembatalan, refund, dan perubahan peserta.
- Sinkronisasi booking dengan organisasi/operator pemilik package.

---

## 6. Pemetaan design system

### 6.1 Token desain yang menjadi acuan

| Elemen | Acuan dokumen |
|---|---|
| Primary | `#006565` |
| Primary container | `#008080` |
| CTA | `#FE6A34` |
| CTA text | `#1B1C1C` |
| Accent | `#AB3500` |
| Font | Plus Jakarta Sans |
| Horizontal gutter | 20 px |
| Minimum touch target | 44 px |
| Card radius | 16 px |
| Modal radius | 24 px |
| Search field height | 48 px |
| Bottom navigation height | 80 px |

### 6.2 Kondisi implementasi

- `lib/core/apptheme.dart` telah menjadi tempat sentral untuk sebagian konfigurasi tema dan token.
- Source code masih memiliki banyak literal style.
- Gap audit mencatat sekitar 376 penggunaan literal `fontSize:` dan 92 penggunaan `Colors.white`.
- Terdapat perbedaan radius: implementasi `radiusCard=20` sementara acuan desain menyebut 16 px.
- Konsistensi penggunaan typography, spacing, radius, warna, dan komponen belum sepenuhnya tercapai.

### 6.3 Rekomendasi migrasi

1. Jadikan `ThemeData` dan `TextTheme` sebagai sumber utama typography.
2. Pindahkan warna dan dimensi berulang ke token terpusat.
3. Migrasikan komponen yang paling sering dipakai terlebih dahulu.
4. Prioritaskan komponen global: button, input, card, dialog, bottom sheet, navigation, dan loading/empty/error state.
5. Hindari perubahan massal yang berisiko mengubah layout layar yang sudah stabil.
6. Tambahkan golden/widget tests untuk komponen penting setelah migrasi.

---

## 7. Pemetaan navigasi

Implementasi `main_navigation_page.dart` menunjukkan empat tab utama:

1. Beranda
2. Jelajah
3. Perjalanan
4. Profil

Sasa AI hadir sebagai central floating action entry.

Terdapat perbedaan representasi dengan dokumen yang menjelaskan lima pilar Discover, Plan, Sasa AI, Experience, dan Profile. Design System v1.1 juga menggambarkan lima slot visual dengan AI sebagai salah satu slot.

### Keputusan yang disarankan

- Pertahankan struktur navigasi yang sudah berjalan sampai ada keputusan UX final.
- Dokumentasikan hubungan antara empat tab dan lima pilar produk.
- Jangan menambah atau mengubah tab hanya untuk menyamakan jumlah pilar.
- Pastikan label, CTA, deep link, selected state, dan back navigation konsisten di semua layar.

---

## 8. Temuan teknis dan gap yang perlu ditindaklanjuti

### 8.1 Potensi mismatch kontrak Package API

Perbandingan dokumen kontrak dengan parser Flutter menunjukkan dua area yang perlu diperiksa terhadap backend aktual:

| Area | Bentuk pada kontrak | Bentuk yang dibaca model Flutter | Tindakan |
|---|---|---|---|
| Itinerary | `itinerary_days[]` | `itinerary` | Konfirmasi payload backend dan sepakati satu schema |
| Organization | nested `organization` | flat `organization_id`, `organization_name`, `organization_slug` | Konfirmasi response backend dan sesuaikan DTO/adapter |

Ini adalah **potensi mismatch**, bukan defect produksi yang telah dibuktikan. Jangan mengubah parser sebelum response aktual backend diperiksa.

Rekomendasi:
- Simpan contoh JSON response sebagai contract fixture.
- Tambahkan serialization/deserialization tests.
- Gunakan DTO/adapter untuk menjaga kompatibilitas jika backend perlu mendukung lebih dari satu versi payload.
- Hindari mengubah model UI langsung mengikuti bentuk response tanpa batas pemisahan.

### 8.2 Error handling repository

Temuan:
- `getPackages()` menangkap exception dan mengembalikan `[]`; kondisi server error dapat terlihat seperti daftar package kosong.
- `getProfile()` mengembalikan `null` saat exception; kegagalan jaringan dapat terlihat seperti profil belum dibuat.

Perbaikan:
- Bedakan success-empty, unauthorized, network error, server error, dan parsing error.
- Gunakan typed result/failure atau mekanisme error yang konsisten.
- UI harus memiliki state loading, success, empty, dan error yang berbeda.
- Jangan mengubah kegagalan request menjadi data kosong.

### 8.3 Data fallback pada hotel comparison

Temuan:
- Fungsi `_stars(dynamic v)` memiliki fallback rating `3` ketika nilai tidak tersedia.
- Harga dapat jatuh ke nilai default `0`.

Risiko:
- Pengguna dapat mengira rating 3 atau harga 0 adalah data aktual.

Perbaikan:
- Tampilkan “Rating belum tersedia” jika rating tidak ada.
- Tampilkan “Harga belum tersedia” jika harga tidak ada.
- Jangan membuat fallback angka yang tampak seperti data asli.
- Tambahkan test untuk null, malformed, dan missing fields.

### 8.4 Validasi departure

Pemeriksaan `Departure.isBookable` di client dapat membantu UX, tetapi tidak boleh menjadi otoritas final.

Backend wajib memvalidasi:
- Status departure.
- Tanggal dan batas waktu pemesanan.
- Sisa seat.
- Harga.
- Batas peserta.
- Status organisasi/operator.
- Konflik booking bersamaan.

### 8.5 CI branch

Workflow `.github/workflows/flutter-ci.yml` yang diperiksa memiliki trigger branch:

```text
main
master
develop
v2
```

Branch `v3` belum tercantum.

Tindakan: tambahkan `v3` ke trigger CI dan pastikan workflow menjalankan format/lint, unit tests, dan build validation yang relevan.

### 8.6 Test coverage

Test yang terinventarisasi mencakup:

- `json_helper_test.dart`
- `money_test.dart`
- `package_model_test.dart`
- `widget_test.dart`

Cakupan ini belum cukup untuk mengunci lifecycle produk. Prioritas test tambahan:

- Repository API success/error/empty.
- BLoC/Cubit state transitions.
- Package booking lifecycle.
- Payment intent dan status reconciliation.
- Authentication/session expiry.
- Navigation dan deep links.
- Offline/retry behavior.
- Parsing kontrak API.
- Widget state loading/empty/error.

---

## 9. Pemetaan MTS Vol. 1–8 terhadap scope Flutter

MTS menggambarkan visi Sasacation sebagai AI Travel OS. Tidak semua bagian MTS harus diwujudkan dalam aplikasi traveler MVP.

| Dokumen | Tema | Posisi terhadap Flutter saat ini |
|---|---|---|
| Vol. 1 — Executive Handbook | Visi dan arah eksekutif | Menjadi konteks strategi; bukan checklist implementasi layar |
| Vol. 2 — Product Handbook | Produk dan pengalaman pengguna | Sebagian konsep tercermin pada traveler features |
| Vol. 3 — Engineering Architecture | Arsitektur sistem | Implementasi Flutter memiliki layer praktis, tetapi belum menunjukkan pemisahan domain/use-case secara penuh |
| Vol. 4 — Security, Edge, Privacy, Offline | Keamanan dan offline-first | Belum terbukti ada implementasi CRDT/offline-first menyeluruh |
| Vol. 5 — AI Agentic Workflows | Multi-agent AI | AI dasar tersedia; swarm/orchestration belum terbukti |
| Vol. 6 — Multi-currency Wallet/Fintech | Wallet, ledger, FX, payment rails | Belum terbukti ada ledger double-entry dan wallet multi-currency lengkap |
| Vol. 7 — Open Travel Protocol | Partner ecosystem | Belum terbukti; dominan backend/platform scope |
| Vol. 8 — Cloud Infrastructure | Reliability dan cloud resilience | Harus dinilai di backend/infrastruktur, bukan Flutter saja |

### Prinsip scope

- Traveler App: discovery, planning, booking, trip experience, profile, dan AI assistant.
- Operator Workspace: package, departure, participant, booking, customer, dan operational management.
- Backend/platform: tenancy, RBAC, business rules, payment reconciliation, AI orchestration, integrations, audit trail, dan resilience.
- Infrastruktur: deployment, observability, scaling, backup, disaster recovery, dan security operations.

---

## 10. Ketidakkonsistenan dokumentasi yang perlu dibereskan

| Temuan | Dampak | Tindakan |
|---|---|---|
| `docs/AGENTS.md` masih menyebut branch `v2` | Agent/developer dapat bekerja dengan asumsi branch lama | Perbarui aturan branch aktif dan strategi merge |
| CI tidak memasukkan `v3` | Perubahan pada branch `v3` mungkin tidak mendapat validasi otomatis | Tambahkan branch `v3` ke workflow |
| `REDESIGN_SCREEN_MAP.md` menyebut sejumlah layar selesai, sedangkan `GAP_AUDIT_2026-12-08.md` menyebut sebagian masih partial | Status implementasi menjadi ambigu | Gunakan satu status source-of-truth dengan tanggal dan bukti |
| GAP audit menyebut tidak ada `screen.png`, sementara repository memiliki aset PNG | Kesimpulan inventaris aset dapat menyesatkan | Perjelas apakah yang dimaksud file bernama spesifik atau screenshot hasil audit |
| MTS menggambarkan AI Travel OS luas, sedangkan Master Spec memprioritaskan MVP B2B2C | Scope dapat melebar tanpa urutan | Tegaskan hierarchy: Product Strategy → Master Spec → phase/implementation backlog |
| Empat tab navigasi vs lima pilar produk | Tim dapat menganggap ada tab yang hilang | Dokumentasikan mapping pilar ke navigasi aktual |

### Hierarki dokumen yang disarankan

1. `SASACATION_PRODUCT_STRATEGY.md` — mengapa produk dibuat, untuk siapa, model bisnis, positioning, dan prioritas.
2. `SASACATION_MASTER_SPEC.md` — apa yang harus dibangun dan batas scope produk/sistem.
3. `ORGANIZATION_FOUNDATION.md` — detail domain organization, tenancy, dan RBAC.
4. `TRAVELER_PACKAGE_API_CONTRACT.md` — kontrak integrasi package traveler-backend.
5. `AI_FEATURES_BE_PLAN.md` — detail rencana AI dan backend.
6. Dokumen `design_sasacation/` — standar visual, desain layar, dan roadmap implementasi.
7. Dokumen audit ini — kondisi aktual implementasi terhadap dokumen di atas.

---

## 11. Prioritas implementasi

### P0 — Stabilization dan contract alignment

Tujuan: memastikan fitur yang sudah ada tidak memberi data keliru dan terhubung ke backend secara benar.

- [x] Konfirmasi branch backend yang menjadi pasangan `sasacation_app:v3`. (Dikonfirmasi 2026-12-09: `sasacation_backend` branch `main@50aa76f`, clean; bukan branch bernama `v3`.)
- [x] Cocokkan seluruh endpoint dan JSON package dengan backend aktual. (2026-12-09: endpoint `/api/traveler/*` + envelope `{success,data,meta?}` cocok; detail paket pakai key `itinerary` dan org flat — selaras dengan model Flutter.)
- [ ] Tetapkan schema response untuk `itinerary` dan `organization`.
- [x] Tambahkan contract fixture dan parser tests. (2026-12-09: fixture shape backend ditambah di `test/package_model_test.dart`; 20 tes lolos.)
- [~] Ubah repository agar error tidak disamarkan menjadi empty list/null. (2026-12-09: `PackageRepository` + layar paket, `PreferencesRepository`/TravelProfile, `BookingRepository.getMyBookings()`/`BookingBloc`/MyBookings, `PaymentRepository.getPaymentHistory()`/PaymentHistory, `AuthRepository.getProfile()`/AuthBloc (401 logout, error jaringan = sesi tetap + state retry), dan `BookingRepository.getResumeInfo()`/countdown pembayaran, `ExploreRepository.getExplore()`/ExploreBloc/ExploreScreen/perilaku wishlist, `HotelRepository`/`HotelBloc`/HotelSearch/Wishlist, `CheckoutRepository`/`CheckoutScreen`, dan `TripRepository.getTrips()` diperbaiki; repo lain masih bertahap.)
- [x] Hapus fallback rating/harga yang menampilkan angka seolah-olah valid. (2026-12-09: `compare_screen` menampilkan "Belum tersedia".)
- [ ] Pastikan validasi booking dan departure dilakukan server-side.
- [x] Tambahkan branch `v3` pada CI. (2026-12-09: `.github/workflows/flutter-ci.yml`.)
- [ ] Tambahkan test minimum untuk repository, BLoC/Cubit, dan package booking.

### P1 — Traveler product foundation

Tujuan: menyelesaikan pengalaman inti traveler secara konsisten.

- [ ] Stabilkan package discovery → detail → departure → participant → booking → payment → status.
- [ ] Validasi lifecycle pembayaran dan penanganan callback/webhook.
- [ ] Pastikan hotel booking dan package booking tetap memiliki domain yang jelas.
- [ ] Selesaikan loading, empty, error, retry, dan offline messaging pada layar inti.
- [ ] Rapikan navigasi dan mapping empat tab terhadap lima pilar produk.
- [ ] Migrasikan design tokens pada komponen global secara bertahap.
- [ ] Perkuat AI planner, comparison, dan travel preferences berdasarkan acceptance criteria.

### P2 — Integrasi Operator Workspace

Tujuan: menghubungkan traveler booking dengan proses operasional operator.

- [ ] Tetapkan organization context dan tenant boundary.
- [ ] Integrasikan package owner/operator.
- [ ] Sinkronkan package dan departure availability.
- [ ] Sinkronkan booking dan participant.
- [ ] Tetapkan lifecycle perubahan status, cancellation, dan refund.
- [ ] Tambahkan notifikasi perubahan booking/departure.
- [ ] Bangun pengelolaan operasional pada Operator Workspace web, bukan memaksakan seluruh fungsi admin ke Flutter traveler.

### P3 — Ekspansi AI Travel OS

Tujuan: mengembangkan visi jangka panjang setelah fondasi MVP stabil.

- [ ] Multi-agent orchestration.
- [ ] Advanced route optimization.
- [ ] Live companion dengan telemetry yang terdefinisi.
- [ ] Offline-first dan conflict resolution.
- [ ] Digital travel memories.
- [ ] Multi-currency wallet dan ledger.
- [ ] Audio guide dan emergency/SOS workflow.
- [ ] Partner ecosystem/open travel protocol.
- [ ] Cloud resilience dan disaster recovery.

> Checklist di atas adalah backlog tindakan berdasarkan audit, bukan klaim bahwa item-item tersebut telah selesai. Tandai `[x]` hanya setelah ada bukti implementasi dan verifikasi yang sesuai.

---

## 12. Acceptance criteria minimum

### Package booking

- Pengguna dapat melihat package dan departure yang tersedia.
- Detail harga, kapasitas, dan status berasal dari backend.
- Backend mencegah overbooking.
- Booking memiliki ID dan status lifecycle yang jelas.
- Payment status berasal dari sumber otoritatif backend/payment provider.
- Retry tidak membuat booking atau payment intent duplikat.
- Error jaringan dan server ditampilkan berbeda dari empty state.
- Booking detail dapat dimuat kembali setelah aplikasi ditutup/dibuka.

### API contract

- Response backend memiliki schema yang terdokumentasi.
- Model Flutter dapat mem-parsing payload valid.
- Payload null/missing/malformed memiliki perilaku yang diuji.
- Perubahan kontrak memiliki versioning atau strategi backward compatibility.
- Contract tests dijalankan pada CI.

### Design system

- Komponen inti menggunakan token terpusat.
- Typography tidak ditentukan dengan literal berulang tanpa alasan.
- Touch target memenuhi minimum desain.
- Loading, empty, error, disabled, dan selected states konsisten.
- Perubahan komponen global dilindungi widget/golden tests yang relevan.

### Reliability

- CI berjalan pada branch aktif.
- Test gagal bila terjadi regresi pada model/repository/flow inti.
- Error tidak disamarkan sebagai data kosong.
- Logging tidak membocorkan credential, token, atau data sensitif.

---

## 13. Strategi arsitektur: evolve, bukan rewrite

Prinsip utama pengembangan Sasacation:

**Evolve existing codebase, not rewrite from scratch.**

Penerapan prinsip:

1. Pertahankan fitur dan alur yang sudah bekerja.
2. Refactor berdasarkan risiko dan kebutuhan bisnis, bukan demi keseragaman abstrak.
3. Tambahkan domain/use-case layer secara bertahap pada area yang membutuhkan business logic kompleks.
4. Jangan memindahkan semua fitur sekaligus.
5. Jaga kompatibilitas model dan API selama migrasi.
6. Gunakan tests untuk mengamankan behavior sebelum refactor.
7. Pisahkan tanggung jawab Traveler App, Operator Workspace, backend, dan infrastructure.
8. Setiap perubahan harus memiliki alasan, scope, acceptance criteria, dan bukti verifikasi.

### Urutan refactor yang aman

```text
Audit behavior existing
        ↓
Tambah tests pada flow penting
        ↓
Perbaiki error handling dan contract
        ↓
Ekstrak domain/use-case pada fitur yang kompleks
        ↓
Migrasi design tokens dan shared components
        ↓
Perluas coverage dan observability
```

---

## 14. Rencana verifikasi berikutnya

Audit ini perlu dilanjutkan dengan pemeriksaan backend dan runtime agar status `Partial`/`Backend-dependent` dapat dipastikan.

Urutan verifikasi:

1. Tetapkan branch backend yang benar-benar dipasangkan dengan Flutter `v3`.
2. Cocokkan endpoint Flutter dengan route/controller/service backend.
3. Cocokkan request/response schema dan error contract.
4. Jalankan unit/widget tests.
5. Jalankan aplikasi pada target Android/iOS.
6. Uji alur package booking dan payment end-to-end pada environment yang aman.
7. Rekam bukti hasil test dan update status checklist.

### Informasi yang masih dibutuhkan

- Repository backend: `sasacation_backend`.
- Branch backend yang menjadi pasangan `sasacation_app:v3`.
- Base URL/environment yang digunakan untuk validasi (development/staging), tanpa membagikan secret atau credential.

---

## 15. Kesimpulan

Branch `v3` sudah memiliki fondasi Flutter traveler yang cukup luas: navigasi, discovery, hotel journey, AI entry points, trip/group features, package booking, checkout, dan profile/preferences.

Namun, **keberadaan layar atau repository belum sama dengan kesiapan production**. Risiko terpenting saat ini berada pada kontrak API yang belum dikonfirmasi terhadap backend aktual, error handling yang dapat menyamarkan kegagalan sebagai data kosong, fallback angka pada comparison, coverage testing yang terbatas, serta CI yang belum memasukkan branch `v3`.

Fokus yang paling aman adalah:

1. Stabilkan kontrak dan error handling.
2. Verifikasi package booking dan payment end-to-end.
3. Perkuat test dan CI.
4. Selesaikan konsistensi traveler experience dan design system.
5. Integrasikan Operator Workspace melalui backend contract yang jelas.
6. Kembangkan visi AI Travel OS setelah fondasi MVP stabil.

Dokumen ini menjadi baseline audit statis per 9 Desember 2026. Status checklist harus diperbarui berdasarkan bukti implementasi dan hasil verifikasi berikutnya, bukan hanya karena suatu fitur telah tercantum dalam dokumen desain.
