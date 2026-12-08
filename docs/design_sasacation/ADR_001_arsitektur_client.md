# ADR 001 — Arsitektur client Flutter (DRAFT, menunggu keputusan)

Status: **DRAFT** — belum diputuskan. Tanggal: 8 Des 2026. Branch: `v3`.

## Konteks

Dua dokumen menentukan arsitektur client dan keduanya tidak sejalan:

- `AGENTS.md` (root repo): MVVM + BLoC. Struktur `lib/core`, `lib/data/{api,repo,model}`, `lib/viewmodel/<feature>`, `lib/ui/<feature>`. Aturan "Evolve existing code; do not rewrite".
- `docs/design_sasacation/roadmap_implementasi_terpadu_*.md` (Bagian 3) dan `MTS Volume 3, Chapter 2`: Feature-first Clean Architecture (`features/<f>/{data,domain,presentation}`), Drift (SQLite offline-first), NATS, WebSocket, CRDT sync, Ed25519 voucher, certificate pinning.

Kondisi kode saat ini: mengikuti `AGENTS.md`. Tidak ada Drift, WebSocket, NATS, CRDT, Ed25519, atau pinning (lihat gap audit bagian 8).

## Opsi

### A. Pertahankan MVVM + BLoC (ikuti `AGENTS.md`)
- Plus: sesuai kode yang ada, tidak perlu migrasi besar, sesuai aturan "evolve, don't rewrite".
- Minus: blueprint v2+ (offline-first, sync) harus ditambal ke struktur ini. Risiko struktur campur.

### B. Migrasi penuh ke Feature-first Clean Architecture (ikuti roadmap)
- Plus: sesuai blueprint dan MTS. Memisahkan domain dengan jelas.
- Minus: ±34.000 baris Dart harus dipindah. Bertentangan dengan `AGENTS.md`. Risiko regresi tinggi dan menunda fitur v1–v2.

### C. Hybrid: pertahankan struktur lama, adopsi pola blueprint hanya untuk modul baru (**rekomendasi**)
- Modul baru (mis. offline cache, wallet v3, partner hub) memakai `features/<f>/{data,domain,presentation}` dengan Drift untuk penyimpanan lokal.
- Kode lama tetap di `lib/data`, `lib/viewmodel`, `lib/ui` sampai disentuh.
- Update `AGENTS.md` agar mencerminkan dua pola ini secara eksplisit.
- Plus: sesuai "small additive, reversible changes", menyambungkan kebutuhan v2+ tanpa migrasi total.
- Minus: dua pola berjalan bersamaan untuk sementara. Perlu aturan kapan modul lama dimigrasikan.

## Keputusan yang dibutuhkan

1. Pilih A, B, atau C.
2. Jika C: tentukan modul pertama yang memakai pola baru (rekomendasi: offline cache, karena ini blocker F-EXP-04 dan state "Offline Sync Queue").
3. Tentukan apakah Drift masuk sekarang atau setelah v2 dirilis.

## Konsekuensi

Apa pun pilihannya, dokumen-dokumen berikut perlu diselaraskan: `AGENTS.md`, `roadmap_implementasi_terpadu_*.md` bagian 3, dan `MTS Volume 3 Chapter 2`.

## Catatan

Sebelum keputusan ini diambil, saya tidak menambahkan dependency baru (Drift, WebSocket, NATS, dll.) dan tidak memindahkan file apa pun.
