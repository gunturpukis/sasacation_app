# 📘 Sasacation Master Technical Specification (MTS)
## Volume 7: Data Governance, Open Travel Protocol (OTP) & Global Partner API Ecosystem
**Version:** 1.0 (Draft Final)  
**Status:** Approved for Partner Ecosystem, Platform Engineering & API Governance  
**Document Owner:** Head of Platform Ecosystem & Chief Architect of Open Protocols  
**Target Audience:** Enterprise Solutions Architects, Partner Integration Engineers, Third-Party Developers, Compliance Officers  

---

### Table of Contents
1. Executive Summary & Strategic Open Platform Paradigm
2. Open Travel Protocol (OTP) Specification & Event Standards
3. Partner Integration Tiers (Tier 1: Global OTAs, Tier 2: Boutique & Local Guides, Tier 3: Hyper-Local UMKM)
4. Developer Portal, OAuth2/mTLS Security & Rate Limiting (Kong/Envoy)
5. Webhook Architecture & Real-Time Sync Backplane (NATS JetStream & CloudEvents)
6. Data Governance, Cross-Border Telemetry & GDPR/UU PDP Compliance
7. Open Travel Schema Definitions (Protobuf / OpenAPI 3.1)

---

### Chapter 1 — Executive Summary & Strategic Open Platform Paradigm
Sesuai peta jalan strategis **Tahun ke-3 (Ecosystem & Platformization)** yang dirumuskan pada MTS Volume 1, Sasacation bertransformasi dari sekadar aplikasi konsumen (*B2C Travel OS*) menjadi protokol pertukaran data terbuka (**Open Travel Operating System / OT-OS**).

Fragmentasi industri pariwisata global diakibatkan oleh sistem tertutup (*walled gardens*) dari raksasa agregator. Sasacation mempelopori **Open Travel Protocol (OTP)**: standar protokol terbuka berbasis JSON-LD / Protocol Buffers yang memungkinkan maskapai penerbangan, hotel butik, pemandu wisata independen, pengrajin lokal, hingga aplikasi pihak ketiga berinteraksi secara mulus dalam satu *interoperable semantic graph*.

```
                ┌────────────────────────────────────────────────────────┐
                │          Sasacation Open Travel Protocol (OTP)         │
                │        Decentralized Semantic Graph & Event Mesh       │
                └───────────┬────────────────────────────────┬───────────┘
                            │                                │
            ┌───────────────┴───────────────┐┌───────────────┴───────────────┐
            ▼                               ▼▼                               ▼
 ┌──────────────────────┐        ┌──────────────────────┐        ┌──────────────────────┐
 │ Tier 1 Partners      │        │ Tier 2 Curators      │        │ Tier 3 Hyper-Local   │
 │ Global GDS, Airlines,│        │ Boutique Eco-Lodges, │        │ Traditional Warungs, │
 │ Rail & Major Chains  │        │ Independent Guides   │        │ Artisans, Local Boat │
 │ (High-QPS REST/gRPC) │        │ (Partner App & CMS)  │        │ (Offline Ed25519 QR) │
 └──────────┬───────────┘        └──────────┬───────────┘        └──────────┬───────────┘
            │                               │                               │
            └───────────────────────────────┼───────────────────────────────┘
                                            ▼
                         ┌─────────────────────────────────────┐
                         │   Sasacation AI Orchestrator Core   │
                         │   - Autonomous Inventory Routing    │
                         │   - Real-Time Price/Capacity Feed   │
                         │   - Instant Escrow Disbursement     │
                         └─────────────────────────────────────┘
```

---

### Chapter 2 — Open Travel Protocol (OTP) Specification
Open Travel Protocol mengadopsi standar **W3C Semantic Web** dengan ontologi terpadu untuk perjalanan kontekstual:

1. **OTP Entity Graph:**
   - `TravelEntity`: Objek dasar (Akomodasi, Transportasi, Pengalaman, Makanan).
   - `VerifiableCredential (VC)`: Validasi sertifikasi ramah lingkungan (*Eco-Certified*), kehalalan (*Halal-Certified*), dan status keterlibatan UMKM lokal.
   - `InventoryStream`: Format streaming inventaris real-time yang memperbarui status ketersediaan kamar, kursi, atau pemandu dalam hitungan milidetik.
2. **Standard Event Taxonomy (CloudEvents 1.0 Compliant):**
   - `otp.inventory.updated`: Perubahan tarif dinamis atau ketersediaan stok.
   - `otp.booking.dispatched`: Transaksi yang dieksekusi oleh Sasa AI Agent atas persetujuan pengguna.
   - `otp.proof_of_arrival.verified`: Geofence GPS atau pemindaian QR luring yang memicu pelepasan dana *smart escrow*.

---

### Chapter 3 — Partner Integration Tiers
Untuk mengakomodasi disparitas kapabilitas teknologi mitra (dari maskapai global hingga warung tradisional di pelosok desa), Sasacation membagi integrasi menjadi 3 tingkatan:

#### Tier 1: Global Travel Suppliers & GDS
* **Target:** Maskapai (IATA NDC/One Order), Jaringan Hotel Internasional, Aggregator API (Amadeus, Sabre).
* **Protokol:** High-throughput gRPC & REST API v3 dengan latency <120ms.
* **Fitur:** Direct NDC ticketing, real-time seat selection, dan multi-currency settlement via SWIFT/SEPA.

#### Tier 2: Curated Boutique & Independent Experience Curators
* **Target:** Operator diving lokal, eco-resort, pemandu wisata budaya, rental campervan.
* **Protokol:** Sasacation Partner Studio (Web/Mobile Portal), Webhooks, dan Zapier/Make integrations.
* **Fitur:** Dynamic scheduling, automated AI translation for host descriptions, instant bank payout.

#### Tier 3: Hyper-Local UMKM & Traditional Micro-Merchants
* **Target:** Warung makan tradisional, tukang ojek lokal, pedagang cinderamata, penyewa perahu nelayan.
* **Protokol:** Zero-Code, Zero-Hardware.
* **Fitur:** Universal QRIS / Cross-border Southeast Asia QR, voucher mikro luring berbasis tanda tangan kriptografi Ed25519 (dapat diverifikasi tanpa koneksi internet sama sekali).

---

### Chapter 4 — Developer Portal, Security & Rate Limiting
Arsitektur gerbang integrasi mitra diatur melalui Kong Enterprise Gateway:

```
[External Partner / Client]
       │ (HTTPS / TLS 1.3 / mTLS for Tier 1)
       ▼
[Kong API Gateway]
   ├── Auth Engine: OAuth2.0 / OpenID Connect + JWT Bearer Token
   ├── Dynamic Rate Limiter (Redis Cluster):
   │     - Tier 1: 5,000 req/min (Burst 10,000)
   │     - Tier 2: 500 req/min
   │     - Tier 3 / Public: 60 req/min
   └── HMAC-SHA256 Signature Verification on every POST payload
       │
       ▼
[Internal Service Mesh (Envoy / Istio)]
       ▼
[Partner Core Microservice (NestJS / Go)]
```

---

### Chapter 5 — Webhook Architecture & Real-Time Sync Backplane
Untuk menjamin kesinambungan status jadwal perjalanan pengguna tanpa *polling* berulang yang boros daya baterai pada perangkat mobile:
1. **Event Mesh via NATS JetStream:**
   - Seluruh event perubahan jadwal (misal: penerbangan *delayed* 45 menit atau kamar hotel di-*upgrade*) dipublikasikan ke cluster NATS JetStream dengan persistensi WAL terdistribusi.
2. **Intelligent Companion Bridge:**
   - Event yang diterima diteruskan langsung ke *Contextual Companion Agent* (MTS Vol 5) pengguna melalui WebSocket terenkripsi, memicu saran proaktif di HUD On-Trip secara seketika (*zero latency*).

---

### Chapter 6 — Data Governance & Privacy Compliance
Sebagai platform global yang memproses data perlintasan batas (*cross-border data flow*):
1. **Regulasi Kepatuhan:**
   - Kepatuhan penuh terhadap **UU Perlindungan Data Pribadi (UU PDP No. 27/2022 - Indonesia)**, **GDPR (Uni Eropa)**, dan **APPI (Jepang)**.
2. **Prinsip Minimalisasi Data & Pseudonimisasi:**
   - Partner pihak ketiga hanya menerima token pseudonim pengguna (`anonymous_traveler_id: "urn:sasa:usr_99f2a"`), bukan nama asli, email, atau nomor paspor, kecuali saat diwajibkan oleh manifes imigrasi penerbangan resmi.
3. **Audit Trail Data Access:**
   - Setiap permintaan akses terhadap profil selera pengguna oleh partner dicatat dalam *Immutable Access Ledger* yang dapat dipantau langsung oleh pengguna di menu privasi.

---

### Chapter 7 — Open Travel Protocol (OTP) Data Contract
Contoh spesifikasi skema Open API untuk publikasi penawaran mitra:

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "SasacationOpenTravelOffer",
  "type": "object",
  "properties": {
    "offer_id": { "type": "string", "format": "uuid" },
    "partner_id": { "type": "string" },
    "partner_tier": { "type": "string", "enum": ["TIER_1_ENTERPRISE", "TIER_2_CURATOR", "TIER_3_LOCAL_UMKM"] },
    "category": { "type": "string", "enum": ["LODGING", "EXPERIENCE", "GASTRONOMY", "MOBILITY"] },
    "title": { "type": "string" },
    "geo_point": {
      "type": "object",
      "properties": {
        "latitude": { "type": "number" },
        "longitude": { "type": "number" },
        "geohash": { "type": "string" }
      },
      "required": ["latitude", "longitude", "geohash"]
    },
    "impact_certification": {
      "type": "object",
      "properties": {
        "is_verified_local_umkm": { "type": "boolean" },
        "sustainability_rating": { "type": "number", "minimum": 1.0, "maximum": 5.0 },
        "halal_verified": { "type": "boolean" }
      }
    },
    "dynamic_pricing": {
      "type": "object",
      "properties": {
        "base_currency": { "type": "string", "default": "IDR" },
        "amount": { "type": "number" },
        "escrow_supported": { "type": "boolean", "default": true }
      }
    }
  }
}
```
