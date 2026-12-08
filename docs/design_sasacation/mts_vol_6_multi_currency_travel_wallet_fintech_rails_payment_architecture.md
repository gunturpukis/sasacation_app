# 📘 Sasacation Master Technical Specification (MTS)
## Volume 6: Multi-Currency Travel Wallet, FinTech Rails & Autonomous Settlement Engine
**Version:** 1.0 (Draft Final)  
**Status:** Approved for FinTech, Compliance & Core Payment Architecture  
**Document Owner:** Head of FinTech Engineering & Principal Payments Architect  
**Target Audience:** Payment Engineers, Core Banking Integrators, Security Officers, Compliance Auditors  

---

### Table of Contents
1. Executive FinTech Architecture & Core Ledger Model
2. Multi-Currency Virtual Accounts & FX Hedging Engine
3. Frictionless Fulfillment & Dynamic Checkout Orchestration (F-BOOK)
4. Group Travel Split-Bill & Algorithmic Debt Minimization
5. Micro-Transactions for Hyper-Local UMKM (QRIS / Local Rails & Zero-Network Proof)
6. PCI-DSS Scoping, Tokenization & Fraud Detection Swarm
7. Database Schema & Immutable Financial Audit Trails

---

### Chapter 1 — Executive FinTech Architecture & Core Ledger Model
Sasacation bertransformasi dari sekadar agregator checkout menjadi sistem operasi moneter perjalanan (*Travel OS Monetary Layer*). Dompet perjalanan Sasacation (**Sasa Travel Wallet**) didesain menggunakan arsitektur **Double-Entry Bookkeeping Ledger** berstandar perbankan yang tahan terhadap inkonsistensi transaksi jaringan dan *split-brain*.

```
                         ┌─────────────────────────────────────────┐
                         │      User Payment Intent / Sasa AI      │
                         └────────────────────┬────────────────────┘
                                              │
                                              ▼
                         ┌─────────────────────────────────────────┐
                         │   Sasa FinTech Payment Orchestrator     │
                         │    (PCI-DSS Level 1 Encrypted Vault)    │
                         └───────┬─────────────────────────┬───────┘
                                 │                         │
            ┌────────────────────┘                         └────────────────────┐
            ▼                                                                   ▼
 ┌──────────────────────┐                                            ┌──────────────────────┐
 │ Multi-Currency FX    │                                            │  Split-Bill Engine   │
 │ - Real-Time Mid-Mkt  │                                            │ - Debt Graph Solver  │
 │ - FX Rate Lock (24h) │                                            │ - Equity Balance AI  │
 │ - Auto-Hedging Node  │                                            │ - Dispute Resolution │
 └──────────┬───────────┘                                            └──────────┬───────────┘
            │                                                                   │
            └────────────────────┐                         ┌────────────────────┘
                                 ▼                         ▼
                         ┌─────────────────────────────────────────┐
                         │     Double-Entry Immutable Ledger       │
                         │       (PostgreSQL 16 & Event WAL)       │
                         └────────────────────┬────────────────────┘
                                              │
                                              ▼
                         ┌─────────────────────────────────────────┐
                         │      Payment Rails Gateway Routing      │
                         │   (QRIS, Stripe, Visa/MC, Local PPOB)   │
                         └─────────────────────────────────────────┘
```

#### 1.1 Double-Entry Bookkeeping Invariants
Setiap pergerakan dana mencatat setidaknya dua entri jurnal yang seimbang (*debit* dan *credit*). Saldo tidak pernah diubah melalui operasi `UPDATE balance = balance + x`, melainkan diturunkan dari penjumlahan agregat transaksi yang telah diaudit secara kriptografis (*immutable event stream*).

---

### Chapter 2 — Multi-Currency Virtual Accounts & FX Hedging Engine
Saat pengguna merencanakan perjalanan lintas negara (misal: IDR menuju JPY atau EUR):
1. **Multi-Currency Sub-Wallets:** Pengguna dapat memegang saldo multi-valuta simultan tanpa biaya administrasi tersembunyi.
2. **Predictive FX Rate Locking:** Algoritma mendeteksi fluktuasi valas. Pengguna dapat mengunci kurs mata uang destinasi (*Rate Lock Buffer*) hingga 72 jam sebelum pemesanan tiket penerbangan atau akomodasi.
3. **Auto-Hedging & Conversion Safeguard:** Saat transaksi terjadi di luar negeri, sistem mengeksekusi konversi otomatis dari kantong valas yang paling menguntungkan (*Best-Execution Route*) dengan spread tipis mendekati kurs mid-market antarbank.

---

### Chapter 3 — Frictionless Fulfillment & Dynamic Checkout (F-BOOK)
Mengimplementasikan spesifikasi **F-BOOK-01** dan **F-BOOK-02**:
* **One-Click Itinerary Checkout:** Setelah *Planner Agent* memvalidasi jadwal, seluruh reservasi (penerbangan, hotel boutique, sewa skuter, tiket atraksi) dikompilasi menjadi satu transaksi terpadu (*Single Master Transaction*).
* **Smart Staggered Payments:** Pembayaran dapat dipecah menjadi DP otomatis (*Escrow*) yang hanya dilepaskan ke mitra lokal ketika pengguna memindai kode verifikasi kedatangan di destinasi (*Proof-of-Checkin*).
* **Embedded Activity Protection:** Penjaminan asuransi perjalanan mikro parametrik yang otomatis aktif saat sensor mendeteksi pengguna memasuki zona berisiko (misal: diving di Nusa Penida atau mendaki Gunung Batur).

---

### Chapter 4 — Group Travel Split-Bill & Algorithmic Debt Minimization
Perjalanan grup sering menimbulkan konflik pelacakan hutang-piutang. Sasacation mengintegrasikan algoritma graf terarah (**Directed Debt Simplification Algorithm** berbasis *Min-Cost Flow*):
1. **Penyederhanaan Rantai Hutang:** Jika A berhutang pada B Rp 200k, dan B berhutang pada C Rp 200k, algoritma memangkas transaksi menjadi A langsung melunasi ke C.
2. **Group Budget Equity Guardian (MTS F-PLAN-04):** Notifikasi proaktif jika ada anggota grup yang pengeluarannya melampaui batas kenyamanan finansial bersama, merekomendasikan opsi santap bersama yang inklusif bagi seluruh anggaran.

---

### Chapter 5 — Micro-Transactions for Hyper-Local UMKM
Sesuai misi **Local Community Impact**:
1. **Universal Local QR (QRIS & Southeast Asia Cross-Border QR):** Wisatawan asing dapat memindai QR pedagang kaki lima tanpa perlu menukar uang tunai fisik.
2. **Offline-Tolerant Micro-Vouchers:** Untuk pedagang di daerah minim sinyal (pantai terpencil, pegunungan), transaksi menggunakan token terenkripsi Ed25519 yang disimpan di perangkat dan disinkronkan saat salah satu pihak mendapatkan koneksi data.

---

### Chapter 6 — PCI-DSS Scoping & Fraud Detection Swarm
1. **Zero Raw Card Storage:** Sasacation tidak pernah menyimpan nomor kartu kredit (PAN) atau CVV di database primer. Seluruh data kartu ditokenisasi melalui penyedia berlisensi PCI-DSS Level 1.
2. **Behavioral Fraud Detection:** Swarm AI memonitor deviasi geografis mendadak. Jika transaksi terjadi di lokasi yang berjarak 500km dari titik telemetri GPS aktif perangkat tanpa ada manifes penerbangan tercatat, transaksi di-freeze dan membutuhkan konfirmasi biometrik instan.

---

### Chapter 7 — Core Database Schema: Financial Ledger & Group Split

```sql
CREATE TABLE wallet_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    currency VARCHAR(3) NOT NULL, -- IDR, USD, SGD, JPY, EUR
    account_type VARCHAR(30) DEFAULT 'STANDARD_TRAVELER',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT unique_user_currency UNIQUE (user_id, currency)
);

CREATE TABLE ledger_entries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_id UUID NOT NULL,
    account_id UUID NOT NULL REFERENCES wallet_accounts(id),
    entry_type VARCHAR(10) NOT NULL, -- DEBIT, CREDIT
    amount NUMERIC(14, 4) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    category VARCHAR(50) NOT NULL, -- ACCOMMODATION, FOOD_UMKM, TRANSIT, FX_SWAP, SPLIT_SETTLEMENT
    description TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE group_split_pools (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES trips(id),
    pool_name VARCHAR(100) NOT NULL,
    settlement_currency VARCHAR(3) DEFAULT 'IDR',
    total_spent NUMERIC(14, 2) DEFAULT 0,
    is_settled BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```
