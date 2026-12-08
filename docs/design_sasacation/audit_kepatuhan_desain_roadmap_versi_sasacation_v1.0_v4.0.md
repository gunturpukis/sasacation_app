# 📋 Laporan Audit Kepatuhan Desain & Roadmap Versi Sasacation (v1.0 - v4.0)

**Tujuan Audit:** Memeriksa seluruh 18 layar dan artefak desain antarmuka Sasacation untuk mendeteksi elemen usang (*deprecated*), inkonsistensi terhadap konsep dasar *AI Travel Operating System*, deviasi token desain, serta memetakan pengelompokan rilis versi (*Versioned Release Roadmap*) dari MVP hingga Enterprise Scale.

---

## 🔍 BAGIAN 1: Temuan Audit Deprecated & Inkonsistensi Desain

Berdasarkan perbandingan antara layar generasi awal (Fase 1–2) dengan visi mutakhir **AI Travel OS (MTS Vol 1–8)**, ditemukan beberapa area penting yang perlu diselaraskan (*reconciliation*):

### 1.1 Navigasi Bottom Bar (Shell Inconsistency & Deprecated Tabs)
* **Temuan Masalah:**
  - Layar awal seperti `SCREEN_47` (Home Discover), `SCREEN_38` (Search), dan `SCREEN_36` (Wallet) menggunakan bottom navigation 4–5 tab konvensional ala OTA lama (`Explore`, `Saved`, `Sasa AI`, `Bookings`, `Profile`) dengan ikon dan penamaan berbeda-beda.
  - Sedangkan pada roadmap konsisten **The 5 Core Framework (MTS Vol 1-3)** dan `DOCUMENT_2`, navigasi bottom bar resmi Sasacation adalah **5 Pilar Utama**:
    1. **Discover** (`explore`)
    2. **Itinerary / Plan** (`calendar_today` / `map`)
    3. **Sasa AI** (Pusat FAB Melayang / `auto_awesome`)
    4. **Experience** (On-Trip HUD / `directions_walk` / `lens`)
    5. **Profile** (`person` - pintu masuk ke Wallet, Memories, Ethics, Partner & Ops)
* **Status:** ⚠️ **DEPRECATED SHELL ON LEGACY SCREENS**.
* **Solusi Penyelarasan:** Layar-layar generasi awal perlu diacu menggunakan shell modern 5 pilar (`Discover - Itinerary - Sasa AI FAB - Experience - Profile`) sebagaimana yang telah dipakai pada `SCREEN_4` dan `SCREEN_7`.

### 1.2 Format Shell & Layout Tipe Layar (Web Dashboard vs Mobile Tab)
* **Temuan Masalah:**
  - Pada `SCREEN_43` (My Profile & Trips), terdeteksi shell bertipe `web_dashboard` dengan sidebar, padahal layar ini berorientasi mobile screen.
  - Pada `SCREEN_41` (Sasa AI Chatbot) dan `SCREEN_49` (Destination Details), shell yang terpasang berjenis `web_standard` (Top bar + footer).
* **Status:** ⚠️ **LAYOUT METADATA DRIFT**.
* **Solusi Penyelarasan:** Di tingkat mobile app Flutter (`sasacation_app`), seluruh layar mobile harus mengadopsi 2 pola murni:
  - **Pattern A: Main Tab Screen** (dengan Bottom Navigation Bar 5 pilar).
  - **Pattern B: Sub-Flow Stack Screen** (dengan App Bar tombol *Back/Close* tanpa Bottom Navigation Bar, seperti `SCREEN_45` Book Your Trip).

### 1.3 Redundansi Layar Dompet (Wallet Screens Duplication)
* **Temuan Masalah:**
  - Terdapat dua layar dompet: `SCREEN_36` (*Travel Wallet & Payments* - versi awal utilitas sederhana) dan `SCREEN_10` (*Sasa Travel Wallet & FinTech Hub* - versi MTS Vol 6 berstandar bank dengan Double-Entry Ledger, Multi-FX Vault, Group Debt Graph Solver, dan Ed25519 QR).
* **Status:** ⚠️ **SCREEN_36 DEPRECATED BY SCREEN_10**.
* **Solusi Penyelarasan:** `SCREEN_36` dinyatakan *legacy/deprecated*. Seluruh alur dompet resmi diarahkan ke `SCREEN_10` sebagai *single source of truth*.

### 1.4 Redundansi Fitur AI Chatbot vs Swarm Studio
* **Temuan Masalah:**
  - `SCREEN_41` (*Sasa AI Chatbot*) merupakan interface obrolan tunggal prompt biasa (*single-turn*). Sementara pada MTS Vol 5, Sasa telah bertransformasi menjadi *Multi-Agent Cognitive Swarm*.
* **Status:** ℹ️ **TIER SEPARATION (B2C Chat vs Developer/Pro Mode)**.
* **Solusi Penyelarasan:** `SCREEN_41` tetap dipertahankan sebagai UI obrolan traveler kasual (Voice/Text), sedangkan `SCREEN_13` (*Sasa AI Swarm Studio*) diposisikan sebagai Pro Mode / Developer Cognitive Trace.

---

## 🗺️ BAGIAN 2: Pembagian Roadmap Rilis Berdasarkan Versi (Version 1.0 s/d Version 4.0)

Untuk memfasilitasi sprint implementasi di Flutter engineering (`sasacation_app`), seluruh 18 layar diklasifikasikan ke dalam 4 rilis versi yang terstruktur:

```
┌──────────────────────────────────────────────────────────────────────────────────┐
│                   SASACATION ROADMAP VERSIONING STRUCTURE                        │
├─────────────────────┬────────────────────┬───────────────────┬───────────────────┤
│    VERSION 1.0      │    VERSION 2.0     │    VERSION 3.0    │    VERSION 4.0    │
│     (MVP Core)      │ (Companion & Sync) │ (FinTech & B2B)   │ (Enterprise Mesh) │
├─────────────────────┼────────────────────┼───────────────────┼───────────────────┤
│ • Home Discover     │ • AI Trip Planner  │ • FinTech Hub     │ • Cloud Ops Hub   │
│ • Search & Detail   │ • Live HUD On-Trip │ • Partner Studio  │ • Swarm Studio    │
│ • Sasa Chatbot      │ • Trip Memories    │ • Local Ethics    │ • Chaos DR Engine │
│ • Book Dynamic      │ • Saved & Alerts   │ • Ed25519 QR POS  │ • Multi-Region    │
│ • User Profile      │ • Offline Cache    │ • Debt Solver     │ • Anycast DDoS    │
└─────────────────────┴────────────────────┴───────────────────┴───────────────────┘
```

---

### 📦 VERSION 1.0: "Core MVP & Smart Discovery"
*Fokus: Menggantikan fungsi OTA konvensional dengan rekomendasi berbasis AI budget matcher dan alur checkout terpadu.*

* **Daftar Layar Resmi v1.0:**
  1. `SCREEN_47`: **Home - Discover Destinations** (Budget Matcher, Visual Hero, Trending & Hidden Gems).
  2. `SCREEN_38`: **Search Destinations** (Pencarian semantik multi-filter gaya perjalanan).
  3. `SCREEN_49`: **Destination Details** (Eksplorasi atraksi lokal, ulasan etis, rincian biaya).
  4. `SCREEN_41`: **Sasa AI Chatbot** (Asisten teks dan panduan cepat perjalanan).
  5. `SCREEN_45`: **Book Your Trip (Dynamic Checkout)** (Kompilasi satu transaksi untuk hotel, tiket, dan transportasi).
  6. `SCREEN_43`: **My Profile & Trips** (Akun pengguna, identitas traveler, dan riwayat perjalanan).
* **Target Delivery:** Sprint 1–4.
* **Spesifikasi Teknis:** REST API v1, Auth JWT, SQLite Cache lokal, integrasi gateway pembayaran mid-transaksi.

---

### 📦 VERSION 2.0: "Autonomous Companion & Digital Memories"
*Fokus: Mewujudkan janji 5 pilar (PLAN, EXPERIENCE, REMEMBER) dengan telemetri live on-trip dan auto-journaling.*

* **Daftar Layar Resmi v2.0:**
  1. `SCREEN_24`: **Sasa AI Trip Planner** (Algoritma TSP, geospatial clustering, dan *Human-Error Rest Buffer*).
  2. `SCREEN_19`: **Sasa Live Companion (On-Trip HUD)** (Telemetri radar cuaca real-time, sensor fusion, peringatan etika lokal luring).
  3. `SCREEN_17`: **Trip Memories & Digital Journal** (Rekonsiliasi deviasi anggaran riil vs rencana, storyline foto GPS otomatis).
  4. `SCREEN_34`: **Saved Destinations** (Koleksi wishlist & inspirasi terkurasi).
  5. `SCREEN_27`: **Notifications & Proactive Alerts** (Peringatan delay penerbangan dan saran cuaca).
  6. `SCREEN_31`: **Settings & Preferences** (Preferensi AI, privasi zero-knowledge, dan unduhan `.sasa-pack` offline).
* **Target Delivery:** Sprint 5–8.
* **Spesifikasi Teknis:** CRDT Bidirectional Sync, Isar/Drift DB, WebSocket live telemetry, On-device SLM (Gemma 2B via ONNX).

---

### 📦 VERSION 3.0: "Monetary Ecosystem & Open Partner Protocol (OTP)"
*Fokus: Transformasi menjadi Travel Monetary Layer dan platform terbuka bagi ekosistem merchant & UMKM lokal.*

* **Daftar Layar Resmi v3.0:**
  1. `SCREEN_10`: **Sasa Travel Wallet & FinTech Hub** (*Menggantikan SCREEN_36*: Multi-FX Vault, Smart Geofenced Escrow, Directed Debt Simplification Graph).
  2. `SCREEN_7`: **Sasacation Partner Hub & Open Protocol** (Portal merchant Tier 1–3, CloudEvents v1.0, rilis dana instan, API keys).
  3. `SCREEN_29`: **Local Impact & Ethics** (Sertifikasi dampak lingkungan, jejak karbon, kalkulasi kontribusi langsung ke warung lokal).
* **Target Delivery:** Sprint 9–12.
* **Spesifikasi Teknis:** Double-entry ledger di PostgreSQL 16, Ed25519 offline voucher QR, Kong API Gateway with mTLS, NATS JetStream event broker.

---

### 4. 📦 VERSION 4.0: "Enterprise SRE, AI Swarm & Global Mesh"
*Fokus: Skala enterprise multi-region active-active dengan toleransi bencana (RPO=0, RTO<15s) dan inspeksi kognitif AI.*

* **Daftar Layar Resmi v4.0:**
  1. `SCREEN_4`: **Sasacation Cloud & Telemetry Ops Hub** (Kokpit SRE: monitoring klaster Jakarta `id-jkt-1`, Singapore `ap-se-1`, Tokyo `ap-ne-1`, Anycast DDoS radar, dan tombol simulasi Chaos DR).
  2. `SCREEN_13`: **Sasa AI Swarm Studio** (Visualisasi LangGraph StateGraph, penalaran multi-agen: Planner, Companion, Fiscal, Safety, dan bias tuning).
* **Target Delivery:** Sprint 13–16.
* **Spesifikasi Teknis:** Multi-Raft CockroachDB distributed consensus, NATS Supercluster cross-region sync, Cloudflare Magic Transit, ArgoCD GitOps, H100 GPU Swarm Node.

---

## 🏁 Matriks Status Layar & Rangkuman Keputusan Desain

| Layar / Screen ID | Judul Layar | Versi Rilis | Status Audit | Catatan Rekonsiliasi |
|---|---|---|---|---|
| `SCREEN_47` | Home - Discover Destinations | **v1.0** | ACTIVE | Gunakan bottom nav standard 5 pilar |
| `SCREEN_38` | Search Destinations | **v1.0** | ACTIVE | Standar search semantik |
| `SCREEN_49` | Destination Details | **v1.0** | ACTIVE | Pastikan mode stack navigation (back button) |
| `SCREEN_41` | Sasa AI Chatbot | **v1.0** | ACTIVE | Casual traveler conversational UI |
| `SCREEN_45` | Book Your Trip | **v1.0** | ACTIVE | Dynamic single checkout (Stack mode) |
| `SCREEN_43` | My Profile & Trips | **v1.0** | ACTIVE | Ganti metadata web-dashboard ke mobile-tab |
| `SCREEN_24` | Sasa AI Trip Planner | **v2.0** | ACTIVE | Jantung pilar PLAN (TSP + Rest Buffer) |
| `SCREEN_19` | Sasa Live Companion HUD | **v2.0** | ACTIVE | Jantung pilar EXPERIENCE (Live sensor) |
| `SCREEN_17` | Trip Memories & Journal | **v2.0** | ACTIVE | Jantung pilar REMEMBER (Financial audit) |
| `SCREEN_34` | Saved Destinations | **v2.0** | ACTIVE | Wishlist sync |
| `SCREEN_27` | Notifications & Alerts | **v2.0** | ACTIVE | Real-time proactive alerts |
| `SCREEN_31` | Settings & Preferences | **v2.0** | ACTIVE | Offline cache & privacy management |
| `SCREEN_36` | Travel Wallet (Old) | **v1.0** | ⚠️ **DEPRECATED** | Digantikan penuh oleh `SCREEN_10` |
| `SCREEN_10` | Sasa Travel Wallet & FinTech | **v3.0** | ACTIVE (GOLD) | Single source of truth modul FinTech |
| `SCREEN_7` | Partner Hub & Open Protocol | **v3.0** | ACTIVE | Portal merchant & Tier 1-3 OTP |
| `SCREEN_29` | Local Impact & Ethics | **v3.0** | ACTIVE | Bio-Score & UMKM metrics |
| `SCREEN_13` | Sasa AI Swarm Studio | **v4.0** | ACTIVE (DEV) | Cognitive trace untuk Engineer/Pro |
| `SCREEN_4` | Cloud & Telemetry Ops Hub | **v4.0** | ACTIVE (SRE) | High-availability multi-region monitoring |

---
*Laporan audit ini menjadi acuan mutlak bagi tim desain dan developer Flutter agar tidak ada layar rancangan yang mubazir atau menyimpang dari arsitektur Sasacation.*
