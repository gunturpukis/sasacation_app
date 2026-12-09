# Peta Redesign Layar — Sasacation Stitch → Flutter

Dokumen ini memetakan mockup Stitch di `docs/design_sasacation/<screen>/screen.png`
ke layar Flutter yang ada. Source of truth: **Design System v1.1 + Production Spec**
(lihat `DESIGN_SYSTEM_RULES.md`).

## Legenda status

- ✅ **Sesuai** — sudah diselaraskan dengan token/v1.1 pada putaran ini.
- 🔄 **Perlu redesign** — layar Flutter sudah ada, tapi belum mengikuti desain.
- 🆕 **Belum ada** — mockup ada, tapi tidak ada screen/route Flutter (butuh backend & fitur baru).
- ⏸️ **Non-traveler** — mockup operator/partner/SRE; di luar scope app traveler.

## Prioritas P0 — Inti traveler (ada di app, kerjakan dulu)

| Mockup Stitch | Layar Flutter | Status | Catatan |
|---|---|---|---|
| `home_discover_destinations` | `lib/ui/home/home_page.dart` | ✅ | Header, search, shimmer, kartu, price token |
| `search_destinations` | `lib/ui/search/search_results_page.dart` | ✅ | Search 48px, filter pill, recent/AI Pick, shimmer & state views |
| `destination_details` | `lib/ui/hotels/detail_hotels_page.dart`, `lib/ui/explore/destination_detail_screen.dart` | ✅ | Shimmer/error+retry, CTA teks gelap, token warna & radius |
| `saved_destinations` | `lib/ui/wishlist/wishlist_page.dart` | ✅ | Kartu radius 24, shimmer, empty + aksi, badge kontras aman |
| `my_profile_trips` | `lib/ui/booking/booking_page.dart`, `lib/ui/profile/profile_page.dart` | ✅ | Tab pill, shimmer, empty+CTA, kartu radius 24, badge kontras aman |
| `notifications_alerts` | `lib/ui/notification/notification_screen.dart` | ✅ | Chip pill, tile 40px radius 12, shimmer, empty state |
| `settings_preferences` | `lib/ui/settings/setting_screen.dart` | ✅ | ListRow + toggle primary, shimmer, gutter 20 |
| `welcome_onboard_klm_sasacation_phinisi` | — | 🆕 | Ini fitur **boarding kapal** (manifest tamu, briefing, cabin), bukan onboarding login. App onboarding (`onboarding_page.dart`) sudah di-token-kan terpisah. |
| `book_your_trip` | `lib/ui/packages/package_booking_screen.dart`, `lib/ui/checkout/checkout_screen.dart` | ✅ | CTA hero orange (teks gelap), price summary token, form peserta rapi |
| `sasa_ai_chatbot` | `lib/ui/ai/ai_chat_screen.dart` | ✅ | Bubble teal/mist, input bar, onCta |
| `sasa_ai_trip_planner` | `lib/ui/ai/trip_planner_screen.dart`, `agent_trip_plan_result_screen.dart` | ✅ | Chip, state error+retry, timeline |
| `local_impact_ethics` | `lib/ui/sustainibility/sustainibility_screen.dart` | ✅ | Hero token, shimmer + error+retry, kartu radius 24. Angka impact/sertifikat sengaja TIDAK dibuat (no fake data). |

## Prioritas P1 — Fitur lanjutan (sebagian belum ada)

| Mockup Stitch | Layar Flutter | Status | Catatan |
|---|---|---|---|
| `sasa_travel_wallet_fintech_hub` | — | 🆕 | Perlu route + kontrak backend saldo/FX |
| `travel_wallet_payments` | `lib/ui/payment/payment_history_screen.dart` | ✅ | Riwayat + loyalty/tx card token (saldo palsu sengaja tidak dibuat) |
| `trip_memories_digital_journal` | `lib/ui/trip/trip_management_screen.dart` | ✅ | List trip + shimmer/error/empty selesai; timeline foto & journal perlu backend |
| `sasa_live_companion_on_trip_hud` | `lib/ui/ai/live_companion_screen.dart` | 🔄 | Live companion (screen baru; plan via backend) |
| `sasa_ai_on_trip_guide_labuan_bajo_4d3n` | `lib/ui/ai/ai_on_trip_guide_screen.dart` | 🔄 | On-trip guide (screen baru; plan via backend) |
| `sasa_ai_audio_guide_lembar_cerita_budaya_komodo` | — | 🆕 | Audio guide + cerita budaya |
| `lembar_cerita_sasa_ai_titik_03_kubangan_satwa_loh_liang` | — | 🆕 | Cerita AI per titik |
| `peta_gps_audio_guide_rute_loh_liang` (+ titik 04, 05, 06) | — | 🆕 | Peta GPS + audio guide (5 mockup) |
| `sasa_ai_swarm_studio` | — | 🆕 | Dev/inspeksi kognitif AI |
| `e_voucher_tiket_resmi` | `lib/ui/booking/e_voucher_screen.dart` | 🔄 | E-voucher dari `PackageBookingDetail` (status lunas/pending) |
| `paket_wisata_itinerary_builder` | `lib/ui/packages/package_detail_screen.dart` | 🔄/🆕 | Builder itinerary operator |
| `konfirmasi_naik_sekoci_menuju_klm_sasacation_phinisi` | — | 🆕 | Konfirmasi boarding |
| `reservasi_manifest_peserta` | `lib/ui/packages/package_booking_detail_screen.dart` | ✅/🔄 | Manifest peserta sudah ada |
| `keberangkatan_atomic_seat_allocation` | — | 🆕 | Alokasi kursi |
| `konfirmasi_reservasi_departure_batch` | — | 🆕 | Konfirmasi reservasi |
| `sos_ranger_panggilan_darurat_loh_liang` | — | 🆕 | SOS darurat |
| `verifikasi_pin_pembatalan_sos_ranger` | — | 🆕 | Verifikasi PIN |
| `konfirmasi_sukses_pembatalan_sos_ranger` | — | 🆕 | Konfirmasi pembatalan |
| `ulasan_tip_ranger_patrol_alpha_pak_mansyur` | — | 🆕 | Ulasan & tip |
| `konfirmasi_sukses_ulasan_e_receipt_tip_ranger` | — | 🆕 | E-receipt tip |

## Prioritas P2 — Operator / Partner / SRE (⏸️ di luar scope traveler)

| Mockup Stitch | Keterangan |
|---|---|
| `dashboard_departure_overview` | Dashboard keberangkatan operator |
| `laporan_keuangan_rekonsiliasi_midtrans` | Rekonsiliasi keuangan |
| `pelanggan_leads_crm_operator` | CRM leads operator |
| `pengaturan_organisasi_rbac` | Pengaturan organisasi & RBAC |
| `sasacation_partner_hub_open_protocol` | Portal mitra |
| `sasacation_cloud_telemetry_ops_hub` | Kokpit SRE/telemetri |

## Aturan saat redesign

1. Baca mockup `screen.png` + `code.html` di folder terkait sebelum mengubah UI.
2. Terapkan token v1.1 lewat `lib/core/apptheme.dart` — jangan hardcode.
3. Pegang universal states: loading shimmer, empty, error+retry, offline, guest gate, payment pending.
4. Copy Bahasa Indonesia, `Rp 1.250.000`, maksimal 1 CTA primer per layar.
5. Konflik mockup vs Production Spec → **Production Spec menang** (mis. CTA oranye teks gelap, bukan putih).
6. Jangan buat layar 🆕 dengan data palsu — tunggu kontrak backend.

## Urutan pengerjaan berikutnya

1. P0 — **selesai** — Beranda, Search, Saved, Notifications, Settings, Detail Hotel, My Trips, Local Impact, AI Chat, AI Planner, Checkout/Booking, Explore.
2. P1 — **selesai untuk layar traveler yang ada** — payment history, trip management, package detail, destination details; builder/pengkonfirmasian boarding masih 🆕 (butuh backend & route baru).
3. P2 — traveler scope (`sasa_live_companion_on_trip_hud`, `sasa_travel_wallet_fintech_hub`, `e_voucher`, `sos_ranger`, konfirmasi/boarding, dashboard) — ⏸️ di luar scope traveler pada dokumen ini.
