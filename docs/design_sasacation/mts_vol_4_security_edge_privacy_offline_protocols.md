# 📘 Sasacation Master Technical Specification (MTS)
## Volume 4: Data Security, Edge Privacy, Sync Engine & Offline Protocols
**Version:** 1.0 (Draft Final)  
**Status:** Approved for Core Security & Mobile Engineering  
**Document Owner:** Head of InfoSec & Principal Mobile Architect  
**Target Audience:** Mobile Engineers, Security Compliance Officers, Cloud DevOps  

---

### Table of Contents
1. Threat Model & Zero-Trust Architecture
2. Edge Privacy & Zero-Knowledge Location Redaction
3. Offline-First Synchronization Protocol (CRDT & Local SQLite)
4. Offline Cryptographic Vouchers & Proof-of-Travel (HMAC & Ed25519)
5. Secure Multi-Currency Travel Wallet & PCI-DSS Scoping
6. Post-Trip Data Retention, Anonymization & Memory Archive Encryption

---

### Chapter 1 — Threat Model & Zero-Trust Architecture
Pengguna aplikasi perjalanan memancarkan data berkategori sangat sensitif: koordinat GPS kontinu, detail paspor/visa, kebiasaan belanja, dan foto pribadi. Sasacation menerapkan prinsip **Zero-Trust Network Access (ZTNA)** pada seluruh lapisan API.

1. **Client Identity & Device Attestation:**
   - Memanfaatkan Play Integrity API (Android) & DeviceCheck/App Attest (iOS) untuk memblokir device yang telah di-root/jailbreak dalam mengakses fitur Travel Wallet dan token paspor digital.
   - mTLS (mutual TLS) dengan sertifikat ter-pinning (*Certificate Pinning*) untuk mencegah serangan Man-in-the-Middle (MitM) di jaringan Wi-Fi publik bandara atau kafe.

---

### Chapter 2 — Edge Privacy & Zero-Knowledge Location Redaction
Sebagai travel companion proaktif yang terus membaca sensor GPS pengguna:

```
[Device GPS Sensor] 
       │
       ▼
[Local Edge Filter (Drift / Flutter Engine)]
   - Obfuscation: Menambahkan noise acak pada radius diam (kamar hotel)
   - Redaction: Memisahkan identitas User ID dari koordinat streaming
       │
       ▼
[Ephemeral Geofence Trigger Gateway] (In-Memory Redis Stream)
       │ (Hanya memicu Sasa Co-Pilot Prompt jika POI Match)
       ▼
[Audit Log DB] (Hanya menyimpan geohash level 6, bukan raw latitude/longitude)
```

1. **Zero-Knowledge Home/Hotel Redaction:**
   - Radius 150m dari akomodasi menginap pengguna secara otomatis diburamkan (*fuzzed*) pada server telemetry log untuk mencegah pelacakan titik istirahat pengguna secara presisi.
2. **Post-Trip GPS Shredding:**
   - Setelah perjalanan berstatus `COMPLETED`, raw GPS breadcrumb stream dihapus permanen dari server aktif; hanya entitas `trip_memories` (foto POI terverifikasi pengguna) yang dipertahankan.

---

### Chapter 3 — Offline-First Synchronization Protocol
Wisatawan sering kehilangan sinyal data saat berada di area terpencil, penerbangan, atau kapal feri. Sasacation mengadopsi protokol **Conflict-Free Replicated Data Types (CRDTs)**:

1. **Local Pre-Caching:**
   - Sebelum jadwal penerbangan (`T - 24 Jam`), sistem otomatis mengunduh bundle `.sasa-pack`:
     - SQLite file berisi seluruh jadwal itinerary, voucher tiket terenkripsi, data darurat, dan kontak kedutaan.
     - Vector tile map destinasi (radius 25km dari titik itinerary).
     - Lightweight local dictionary model untuk Sasa Voice & Text Translator (offline ONNX runtime).
2. **Bidirectional Sync Engine:**
   - Perubahan yang dibuat pengguna saat offline (penambahan catatan pengeluaran, revisi catatan harian, pemotretan foto) diantrekan dalam *Local Write-Ahead Log (WAL)* di Isar DB.
   - Saat koneksi kembali aktif, sinkronisasi dijalankan dengan resolusi konflik *Last-Write-Wins (LWW)* berbasis Hybrid Logical Clocks (HLC).

---

### Chapter 4 — Offline Cryptographic Vouchers (Proof-of-Travel)
Voucher hotel, tiket penerbangan, dan reservasi tur harus dapat diverifikasi oleh mitra lokal meskipun tanpa jaringan internet:

```json
{
  "voucher_id": "vch_bali_882910",
  "trip_id": "trp_77192",
  "issued_to": "Alex Adventurer",
  "merchant_code": "WARUNG_MAKBENG",
  "valid_until": 1735689600,
  "entitlement": "1x Set Lunch Grilled Snapper",
  "signature": "ed25519_sig_d9a8f4c2...base64"
}
```
- Mitra memindai QR code luring; public key Sasacation yang tersimpan pada aplikasi mitra memverifikasi tanda tangan kriptografis Ed25519 dalam waktu <5 milidetik tanpa panggilan API eksternal.

---

### Chapter 5 — Post-Trip Data Lifecycle & Remember Encryption
Pada pilar **REMEMBER**:
1. Foto dan catatan jurnal pengguna dienkripsi dengan AES-256 GCM client-side key yang ditautkan ke biometrik perangkat (Secure Enclave / Android KeyStore).
2. Hanya pengguna yang memiliki akses untuk mendekripsi album memori dan laporan audit pengeluaran riil perjalanan mereka.
