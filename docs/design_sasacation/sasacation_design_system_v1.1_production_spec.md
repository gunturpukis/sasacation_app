# 🎨 Sasacation Design System v1.1
**Dokumentasi Resmi & Spesifikasi Produksi (Figma ➔ Flutter Clean Architecture)**  
*Disusun berdasarkan hasil audit 1.817 node Figma, penyelarasan peran Material 3, dan penutupan temuan P0/P1.*

---

## 1. 🌈 Palet Warna (Color Tokens)
Mengadopsi nama peran Material 3 agar langsung kompatibel dengan `ColorScheme` Flutter (`lib/core/apptheme.dart`). Dilengkapi perbaikan kontras WCAG AA.

| Token Peran | Nilai Hex | Penggunaan di Alur Utama | Rasio Kontras & Aturan Aksesibilitas |
|---|---|---|---|
| `primary` | `#006565` | Tombol utama, judul aktif, ikon navigasi terpilih | **6.89:1** dengan teks putih (Lulus WCAG AA) |
| `primary-container` | `#008080` | Latar kartu fitur, tint 10% latar chip | Gunakan `primary` untuk teks kecil di atasnya |
| `primary-tint` | `#e3fffe` | Latar badge info, tile ikon ListRow, highlight | Dipasangkan dengan teks `primary` `#006565` |
| `accent` | `#ab3500` | Penekanan harga, badge promo, peringatan | **6.19:1** di atas `surface` (Lulus WCAG AA) |
| `cta` | `#fe6a34` | Tombol aksi utama tunggal (*checkout/booking*) | **Gunakan teks `on-surface` (`#1b1c1c`) (5.96:1)**. Dilarang teks putih (2.87:1 Gagal) |
| `on-cta-deep` | `#5d1900` | Teks di atas kartu peringatan oranye | Kontras tinggi untuk pesan darurat |
| `surface` | `#fcf9f8` | Latar belakang halaman (*Scaffold background*) | Netral hangat, mengurangi silau luar ruangan |
| `surface-low` | `#f6f3f2` | Latar kartu sekunder & kontainer grup | Pembeda visual tanpa garis border kaku |
| `surface-container` | `#f0eded` | Kontainer chip filter nonaktif, kolom input | Latar field netral |
| `surface-high` | `#eae7e7` | Badge status netral, kartu tersimpan | Elevasi visual halus |
| `surface-lowest` | `#ffffff` | Kartu utama, bottom sheet, modal dialog | Kontras maksimal untuk pembacaan |
| `on-surface` | `#1b1c1c` | Judul utama, teks isi tebal, label tombol cta | **16.30:1** di atas `surface` (Lulus AAA) |
| `on-surface-variant` | `#3e4949` | Teks sekunder, deskripsi artikel | **8.89:1** di atas `surface` (Lulus AA) |
| `outline` | `#6e7979` | Garis pembatas (*divider*), border, ikon grafis | Cukup 3:1 untuk elemen non-teks |
| `text-tertiary` ⭐ | `#5a6565` | **Teks tersier, keterangan waktu, satuan harga** | **6.03:1** di atas putih (Menggantikan outline untuk teks) |
| `success` | `#16a34a` | Ikon status sukses, indikator sinkronisasi | Indikator visual positif |
| `success-text` ⭐ | `#15803d` | **Teks status "Confirmed" / "Lunas"** | **5.02:1** di atas putih (Menggantikan #16a34a teks) |

---

## 2. 🔤 Tipografi (Plus Jakarta Sans)
*Aturan ketat: Seluruh font asing (Nimbus Sans, Liberation Mono, dan raw text ikon) telah dieliminasi penuh.*

| Token | Spesifikasi (Ukuran/Line-Height & Weight) | Peran & Penggunaan |
|---|---|---|
| `display` | 32/40 px • Bold (700) | Tampilan saldo dompet, angka skor besar |
| `h1` | 24/32 px • Bold (700) | Judul utama layar (*Top App Bar headline*) |
| `title` | 18/24 px • SemiBold (600) | Judul seksi, nama destinasi kartu |
| `body-lg` | 16/24 px • Regular (400) | Paragraf isi utama, rangkuman itinerary |
| `body` | 14/20 px • Regular (400) | Isi deskripsi, alamat hotel, catatan panduan |
| `body-strong` | 14/20 px • SemiBold (600) | Penekanan dalam kalimat, label kolom form |
| `label` | 12/16 px • SemiBold (600) | Chip filter, tab navigasi, badge status, tombol kecil |
| `caption` | 12/16 px • Regular (400) | Keterangan kaki, timestamp, disclaimer legal |

*Catatan: Ukuran 10/15 telah dihapus dan dinaikkan minimum ke 12/16 (`caption`) agar nyaman dibaca di layar HP.*

---

## 3. 📐 Skala Radius (Border Radius)
Penyederhanaan dari 10 nilai acak menjadi 6 skala terstandar:

| Skala Radius | Nilai | Pemetaan dari Figma Lama | Penggunaan Komponen |
|---|---|---|---|
| `radius-sm` | `4px` | 4px | Badge mikro, indikator baris tipis |
| `radius-md` | `8px` | 8px | Kontainer input kecil, tooltip |
| `radius-lg` | `12px` | 12px | Tile ikon ListRow, thumbnail kartu kecil |
| `radius-card` | `16px` | 15px & 20px ➔ **16px** | Tombol CTA, kartu sekunder, kartu daftar |
| `radius-modal` | `24px` | 30px & 32px ➔ **24px** | Kartu destinasi besar, lembar BottomSheet |
| `radius-pill` | `9999px` | pill / full | Filter chip, status badge, tombol aksi FAB |

---

## 4. 🌫️ Skala Elevasi & Bayangan (Shadows)
| Token Elevasi | Nilai Spesifikasi | Penggunaan |
|---|---|---|
| `elevation-sm` | `y: 1, blur: 2, black: 5%` | Kartu daftar horizontal & kartu destinasi standar |
| `elevation-md` | `y: 4, blur: 6, black: 10%` | Kartu rekomendasi menonjol, pop-up dialog |
| `elevation-lg` | `y: 10, blur: 15, black: 10%` | Bottom Navigation Bar, persistent checkout bar |
| `elevation-xl` | `y: 20, blur: 25, black: 10%` | Sasa AI FAB tengah, modal overlay |

**Spasi & Grid Layout:**
* Gutter halaman ponsel: **20 px** (Lebar konten efektif 350 px pada viewport 390 px).
* Skala spasi modular: `4px`, `8px`, `12px`, `16px`, `20px`, `24px`, `32px`.
* Target sentuh interaktif minimum: **44 x 44 px** (memenuhi standar Apple HIG & Android Material).

---

## 5. 🧩 8 Komponen Inti Standar (Core Components)

### 1. `BottomNav`
* **Spesifikasi:** Tinggi 80 px, `elevation-lg`, 5 slot resmi:
  1. **Beranda** (`explore`)
  2. **Jelajah** (`search` / `map`)
  3. **Sasa AI** (Pusat tombol melayang 56 px dengan `elevation-xl`)
  4. **Perjalanan** (`calendar_today` - dengan *badge dot* jika ada pembayaran pending)
  5. **Profil** (`person` - gerbang akun & ekosistem)
* **Status Aktif:** Pill `primary-tint` (`#e3fffe`) di belakang ikon & teks `primary` (`#006565`).

### 2. `AppHeader`
* **Spesifikasi:** Tinggi 64 px, padding horizontal 20 px.
* **Varian:**
  - *Beranda:* Logo Sasacation, ikon lonceng notifikasi (target 44 px), avatar profil 40 px.
  - *Sub-flow / Dalam:* Tombol kembali (target 44 px), judul halaman `h1`, aksi kontekstual.
  - *Checkout Modal:* Judul checkout + tombol tutup silang (tanpa BottomNav).

### 3. `Button`
* **Spesifikasi:** Tinggi reguler 48 px, CTA checkout 56 px, radius 16 px.
* **Varian:**
  - `primary`: Background `#006565`, teks putih `#ffffff`.
  - `cta`: Background `#fe6a34`, **teks gelap `#1b1c1c`**.
  - `tonal`: Background `#e3fffe`, teks `#006565`.
  - `text`: Transparan, teks `#006565` dengan efek *ripple/press-down*.
* **State:** Default, Pressed (scale 0.98), Disabled (opacity 0.4), Loading (spinner terintegrasi).

### 4. `Card`
* **Spesifikasi:** Radius 24 px (sudut luar) & 16 px (sudut dalam), `elevation-sm`, tombol simpan/bookmark 40 px di kanan atas.
* **Varian:**
  - *Besar (350 x 256 px):* Layar Saved & Jelajah dengan gradien bawah untuk teks putih.
  - *Horizontal (288 x 192 px):* Carousel Beranda.
  - *Baris (Thumbnail 96 px):* Hasil pencarian & trending gems.

### 5. `Chip & Badge`
* **Spesifikasi:** Bentuk `pill` (radius 9999px), tipografi `label` (12/16 SemiBold).
* **Ukuran:** Filter chip tinggi 32 px; Status badge tinggi 24 px.
* **Status:**
  - *Filter Aktif:* Background `#006565`, teks putih.
  - *Filter Nonaktif:* Background `#f0eded`, teks `#3e4949`.
  - *Status Sukses:* Background `#dcfce7`, teks `#15803d` (`success-text`).
  - *Status Pending:* Background `#ffedd5`, teks `#ab3500` (`accent`).
  - *Status Batal/Refunded:* Background `#eae7e7`, teks `#5a6565`.

### 6. `PriceText`
* **Aturan Format:** Menjadi satu-satunya jalur render nominal uang (memetakan ke `lib/utils/money.dart`).
* **Format:** `Rp [Jumlah] [Satuan]` (Contoh: `Rp 1.250.000 /malam`).
  - Nominal memakai warna `accent` (`#ab3500`), font `title` atau `body-strong`.
  - Satuan memakai warna `text-tertiary` (`#5a6565`), font `caption`.
  - Jika valas belum live: `USD $85 (estimasi)`.

### 7. `ListRow`
* **Spesifikasi:** Tinggi 76 px, tile ikon 40 x 40 px radius 12 px dengan latar `primary-tint` (`#e3fffe`).
* **Varian:**
  - Dengan *Toggle Switch* (Layar Pengaturan).
  - Dengan *Chevron Right* (Layar Profil & Navigasi).
  - Dengan *Nilai Saldo / Tanggal* (Riwayat Transaksi FinTech).

### 8. `SearchField`
* **Spesifikasi:** Tinggi 48 px (konsisten di seluruh layar), ikon pencarian 20 px, tombol filter terpasang dengan target sentuh 44 px.
* **State:** Kosong, Terisi, Fokus (ring border `primary`), Sugesti Cerdas (Recent searches & AI picks).

---

## 6. 📝 Standar Format & Salinan (Copywriting Rules)
1. **Bahasa:** Indonesia sebagai bahasa primer sistem (`app_id.arb`), Inggris untuk terjemahan (*"Pesan sekarang"*, bukan *"Book Now"*).
2. **Format Mata Uang:** `Rp` + spasi + pemisah ribuan titik tanpa desimal (`Rp 1.250.000`).
3. **Format Tanggal:** Format lokal singkat dengan proyeksi masa depan (`Sab, 12 Des 2026`).
4. **Ikonografi:** Material Symbols Outlined terpasang sebagai font native / SVG; 20 px inline teks, 24 px tombol aksi. Dilarang merender nama string ikon sebagai teks mentah.
5. **Aset Foto:** Bebas watermark, bebas grafis UI tertanam, dan dilengkapi proteksi rasio aspek.
6. **Tombol CTA:** Menggunakan kata kerja aktif (*"Lanjutkan pembayaran"*, *"Jelajahi rute"*), maksimal satu CTA primer per layar.

---

## 7. 🛡️ Pola State Universal (Universal UI States)
*Menutup temuan audit #7 (Zero-Data, Failure & Queue handling):*
* **Empty / Kosong:** Ikon 48 px, judul informatif, satu kalimat penjelasan, satu tombol aksi langsung.
* **No-Fake-Data:** Jika API tidak mengirim data, seksi disembunyikan sepenuhnya (bukan menampilkan data dummy palsu).
* **Loading:** Animasi shimmer skeleton berbentuk kartu sesuai rasio asli (bukan circular spinner satu layar penuh).
* **Error:** Pesan manusiawi dengan pembedaan jelas antara putus koneksi internet dan kegagalan server, disertai tombol *"Coba lagi"*.
* **Offline:** Banner peringatan di bagian atas (*"Mode Offline Aktif"*), konten lokal dari `.sasa-pack` tetap dapat diakses.
* **Tamu (Guest Gate):** BottomSheet modal untuk masuk/daftar ketika mengakses fitur personal (Perjalanan, Profil, Wallet).
* **Pembayaran Pending:** Banner countdown dinamis `HH:MM:SS` (*"Selesaikan dalam 00:14:32"*) dengan tombol langsung ke penyelesaian transaksi.
