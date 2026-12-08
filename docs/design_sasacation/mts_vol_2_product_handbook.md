# 📘 Sasacation Master Technical Specification (MTS)
## Volume 2: Product Handbook, Domain Architecture & User Journey
**Version:** 1.0 (Draft Final)  
**Status:** Approved for UI/UX & Backend Architecture  
**Document Owner:** Sasacation Head of Product & Solution Architecture  

---

### Table of Contents
1. Core Product Personas & Behavior Models
2. 5 Core Ecosystem Detailed Functional Requirements
3. Capability Map & Feature Matrix (MVP vs Scale)
4. End-to-End User Journey & State Transitions
5. Information Architecture & Navigation Schema
6. Sasa AI Engine Capability Blueprint
7. UI/UX Translation Guidelines for Mobile Client

---

### Chapter 1 — Core Product Personas & Behavior Models
#### Persona 1: "The Busy Professional & Digital Nomad" (Primary MVP Target)
* **Demografis:** Usia 24–34 tahun, pendapatan middle-to-high, tech-savvy.
* **Pain Points:** Memiliki anggaran tetapi tidak memiliki waktu 20+ jam untuk meneliti ulasan di puluhan tab browser; rentan lelah karena jadwal itinerary yang terlalu padat dan tidak realistis.
* **Pola Perilaku:** Menghargai efisiensi, mengutamakan internet stabil/kafe untuk kerja jarak jauh, menyukai rekomendasi makanan autentik lokal.

#### Persona 2: "The Thoughtful Experience Seeker"
* **Demografis:** Usia 22–30 tahun, pelancong berkelanjutan, sadar etika lingkungan dan komunitas lokal.
* **Pain Points:** Khawatir uang wisata hanya masuk ke konglomerat multinasional; bosan dengan tempat turis "overcrowded" yang dipromosikan algoritma media sosial.
* **Pola Perilaku:** Menggunakan fitur *Local Impact Score* dan *Anti-Algorithm Discovery*.

---

### Chapter 2 — 5 Core Ecosystem Detailed Functional Specifications

#### 1. DISCOVER MODULE (Inspiration Engine)
* **F-DISC-01 (Budget Matcher AI):** Input nominal budget (misal: IDR 7jt) & durasi → AI mengembalikan klaster destinasi beserta breakdown tiket, penginapan, dan sisa uang saku.
* **F-DISC-02 (Climate & Seasonal Intelligence):** Peringatan cuaca riil, musim hujan/topan, dan rekomendasi pakaian.
* **F-DISC-03 (Cultural & Festival Calendar):** Peta agenda acara lokal dan peringatan hari libur nasional destinasi.
* **F-DISC-04 (Visa & Entry Requirement Radar):** Integrasi syarat paspor, e-visa, masa berlaku, dan regulasi vaksin/biometrik.

#### 2. PLAN MODULE (The Core Engine)
* **F-PLAN-01 (Conversational Itinerary Builder):** Menerima prompt multi-kriteria: gaya santai, ramah anak, spot fotografi matahari terbit.
* **F-PLAN-02 (Geospatial & Time Clustering):** Algoritma mengelompokkan POI (Points of Interest) berdekatan untuk memangkas waktu di jalan.
* **F-PLAN-03 (Human-Error Buffer System):** Mendeteksi penurunan energi fisik berdasarkan durasi jalan kaki/trekking dan menyisipkan jeda istirahat di kafe/taman lokal.
* **F-PLAN-04 (Collaborative Multi-User Sync):** Kolaborasi grup, pemungutan suara (voting) restoran, dan split-bill estimasi.

#### 3. BOOK MODULE (Seamless Fulfillment)
* **F-BOOK-01 (One-Click Itinerary Checkout):** Integrasi API partner penyedia tiket penerbangan, hotel, tiket atraksi, dan sewa kendaraan.
* **F-BOOK-02 (Integrated Travel Protection):** Penawaran asuransi keterlambatan penerbangan dan proteksi medis sesuai risiko aktivitas (cth: diving/hiking).
* **F-BOOK-03 (Smart Multi-Currency Travel Wallet):** Pelacakan saldo pengeluaran, konversi valas otomatis, dan pengingat deviasi anggaran harian.

#### 4. EXPERIENCE MODULE (Real-Time AI Companion)
* **F-EXP-01 (Geo-Aware Context Assistant):** Membaca koordinat real-time pengguna untuk memberikan saran proaktif: *"Hujan akan turun 20 menit lagi di Seminyak, geser rencana ke Museum atau Galeri Seni di dekat Anda"*.
* **F-EXP-02 (Voice AI Local Translator):** Penerjemahan audio instan dua arah untuk percakapan dengan supir lokal atau pedagang pasar.
* **F-EXP-03 (Hyper-Local Semantic Query):** Menerima query granular seperti: *"Cari warung kopi dengan colokan listrik dan wifi >50 Mbps dalam jarak 300 meter"*.
* **F-EXP-04 (Offline Mode Cache):** Peta vektor luring, kontak darurat lokal (kedutaan, RS, kepolisian), dan voucher pemesanan tanpa koneksi data.

#### 5. REMEMBER MODULE (Digital Footprint & Archive)
* **F-REM-01 (Automated Trip Storyline):** Menyusun lini masa foto yang dicocokkan otomatis dengan cap waktu GPS dan POI itinerary.
* **F-REM-02 (Financial Reconciliation):** Laporan audit pengeluaran riil vs rencana bujet awal (penghematan atau overbudget per kategori).
* **F-REM-03 (Local Community Impact Summary):** Total kontribusi ekonomi langsung ke UMKM lokal dan sertifikasi digital wisatawan etis.
* **F-REM-04 (Reusable Blueprint):** Kemampuan mempublikasikan itinerary teruji ke komunitas Sasacation agar dapat di-clone oleh traveler lain.

---

### Chapter 3 — Sasa AI Architecture Blueprint

```
┌─────────────────────────────────────────────────────────────┐
│                    Sasa Cognitive Engine                    │
├─────────────────────────────────────────────────────────────┤
│  Intent & Entity Extraction (NLP / LLM Gateway)             │
├───────────────────────────────┬─────────────────────────────┤
│  Deterministic Constraint     │  Predictive Intelligence    │
│  Solvers:                     │  Models:                    │
│  - Geographic Routing & TSP   │  - Energy & Fatigue Scoring │
│  - Hard Budget Ceiling        │  - Weather Impact Radar     │
│  - Visa / Legal Regulations   │  - Hyper-personalized Taste │
├───────────────────────────────┴─────────────────────────────┤
│  Context Store (Vector Embeddings + Memory Database)        │
└─────────────────────────────────────────────────────────────┘
```

---

### Chapter 4 — Information Architecture (IA) & Mobile Client Screens
Struktur antarmuka mobile diorganisasikan agar seluruh 5 siklus ekosistem dapat diakses secara intuitif:
1. **Discover & Home:** Tab Explore, Filter Cerdas, Trending & Hidden Gems, AI Budget Matcher.
2. **Planner / Itinerary:** Dynamic Day Timeline, Human-Error Buffer Alerts, Route Map view.
3. **Sasa AI Companion (Pusat FAB):** Voice/Text AI Chatbot, On-trip Assistant, Local Lens Translator.
4. **Wallet & Booking Hub:** Tiket aktif, ringkasan pembayaran, integrasi booking hotel/transportasi.
5. **Memories & Profile:** Timeline foto perjalanan lampau, Local Impact Score, pengaturan preferensi AI.
