# Sasacation Design System Rules (Wajib Diikuti)

Dokumen ini adalah aturan wajib untuk setiap pengembangan UI di app Flutter Sasacation.
Tujuan: menjaga konsistensi visual, aksesibilitas, dan kualitas produk sesuai desain resmi.

## 1. Source of Truth (Prioritas)

Gunakan urutan berikut saat ada konflik:

1. `docs/design_sasacation/sasacation_design_system_v1.1_production_spec.md` (source of truth produksi)
2. `docs/design_sasacation/sasacation_design_system_v1.1/DESIGN.md` (token M3 & komponen)
3. `docs/design_sasacation/sasacation/DESIGN.md` (referensi brand/historis Stitch)

Jika ada konflik nilai/token/aturan, **Production Spec v1.1 menang**.

## 2. Token & Styling (WAJIB)

- DILARANG hardcode warna/spacing/radius/shadow di widget baru. Pakai token dari `lib/core/apptheme.dart` (atau token design system terpusat).
- Gunakan palet M3 Sasacation:
  - Primary: `#006565` (aksi utama, state aktif)
  - Primary container: `#008080` (surface/brand container)
  - CTA: `#FE6A34` dengan teks `on-surface #1B1C1C` (BUKAN teks putih)
  - Accent/harga: `#AB3500`
  - Surface: `#FCF9F8` (scaffold), surface tiers sesuai spec
  - Text utama: `#1B1C1C`, sekunder: `#3E4949`, tersier: `#5A6565`
- Status colors (semantik): success `#16A34A` / success-text `#15803D`, warning/pending `#AB3500` + container, error `#BA1A1A`.
- Radius standar: `sm 4`, `md 8`, `lg 12`, `card 16`, `modal 24`, `pill 9999`.
- Spacing: gutter halaman 20px, skala 4/8/12/16/20/24/32, touch target minimum 44x44.
- Shadow/elevation: gunakan token elevation (sm/md/lg/xl) sesuai spec; hindari shadow keras custom.
- Typography: **Plus Jakarta Sans** saja. Jangan tambah font lain.

## 3. Komponen Inti (Gunakan Ulang)

Sebelum membuat komponen baru, cek dan gunakan pola komponen inti:
- BottomNav (5 slot: Beranda, Jelajah, Sasa AI, Perjalanan, Profil; FAB Sasa AI tengah)
- AppHeader (64px, touch target 44px)
- Button (primary/cta/tonal/text; tinggi 48, CTA 56, radius 16)
- Card (radius 24 luar / 16 dalam, elevation-sm)
- Chip & Badge (pill, tinggi chip 32 / badge 24)
- PriceText (format Rupiah konsisten)
- ListRow (tinggi 76, tile 40x40 radius 12)
- SearchField (tinggi 48, ikon 20, touch target 44)

Jika perlu komponen baru, letakkan di `lib/ui/widget/` dan buat reusable.

## 4. Copywriting & Format Data

- Bahasa primer: **Indonesia** (`app_id.arb`). Inggris di `app_en.arb`.
- CTA gunakan kata kerja aktif: "Lanjutkan pembayaran", "Jelajahi rute" (bukan "Submit"/"Book Now" mentah).
- Maksimal **1 CTA primer** per layar.
- Format mata uang: `Rp 1.250.000` (spasi setelah Rp, pemisah ribuan titik, tanpa desimal). Satuan pakai `text-tertiary` (contoh: `/malam`).
- Jika valas belum live: tampilkan estimasi jelas, contoh `USD $85 (estimasi)`.
- Format tanggal: lokal singkat (contoh: `Sab, 12 Des 2026`).
- Ikon: Material Symbols/Icons Outlined; 20px inline, 24px aksi. Jangan render nama ikon sebagai teks.
- Jangan pakai emoji di UI produksi kecuali diminta eksplisit.

## 5. Universal UI States (WAJIB per layar/fitur data)

Setiap layar/komponen data wajib punya state:
- **Loading:** shimmer skeleton sesuai bentuk konten (bukan spinner full-screen tunggal).
- **Empty:** ikon + judul jelas + 1 kalimat penjelasan + 1 aksi.
- **Error:** pesan manusiawi, bedakan gangguan koneksi vs server, ada tombol "Coba lagi".
- **Offline:** banner "Mode Offline Aktif" bila relevan; konten lokal tetap bisa dibaca.
- **Guest gate:** untuk fitur personal (Perjalanan, Profil, Wishlist/tersimpan, Wallet) tampilkan ajakan login/daftar.
- **Payment pending:** tampilkan status/countdown jelas dan CTA lanjutkan pembayaran.

Aturan tambahan:
- **No fake data:** jika API tidak mengirim data, sembunyikan section (jangan tampilkan dummy).
- Backend tetap sumber kebenaran harga/availability/booking/payment/permission.

## 6. Aksesibilitas & UX

- Kontras teks minimal WCAG AA (normal text >= 4.5:1).
- Touch target interaktif minimum 44x44 px.
- Gunakan hierarki tipografi dari design system (jangan ukuran ad-hoc).
- Jaga "one primary action per screen" dan hindari clutter.

## 7. Proses Saat Implementasi

- Sebelum buat UI baru: cek dokumen di `docs/design_sasacation/` dan token di `lib/core/apptheme.dart`.
- Sebelum pakai library UI baru: cek `pubspec.yaml` dan pola yang sudah ada.
- Setelah perubahan kode: jalankan `flutter analyze` lalu `flutter test` (minimal yang relevan).
- Jangan ubah kontrak API/backend tanpa koordinasi; jangan hitung nominal bayar final di client.

## 8. Referensi

- `docs/design_sasacation/sasacation_design_system_v1.1_production_spec.md`
- `docs/design_sasacation/sasacation_design_system_v1.1/DESIGN.md`
- `docs/design_sasacation/roadmap_implementasi_terpadu_interactivity_design_system_states_flutter_clean.md`
- `docs/design_sasacation/audit_design_system_sasacation_multi_disciplinary_board.md`
