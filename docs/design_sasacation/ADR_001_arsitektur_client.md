# ADR 001 — Arsitektur client Flutter (DRAFT, menunggu keputusan)

Status: **ACCEPTED — Opsi A** (8 Des 2026). Branch: `v3`.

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

## Keputusan

**Opsi A: pertahankan MVVM + BLoC** sesuai `AGENTS.md`.

- Fitur baru (termasuk v2–v4) mengikuti struktur `lib/data`, `lib/viewmodel`, `lib/ui`.
- Tidak ada migrasi ke `features/<f>/{data,domain,presentation}`.
- Blueprint di `roadmap_implementasi_terpadu_*.md` (Bagian 3) dan `MTS Volume 3 Chapter 2` dianggap **referensi konsep**, bukan aturan struktur folder.

## Yang masih terbuka di bawah keputusan ini

- **Offline cache (F-EXP-04)**: memerlukan keputusan terpisah tentang database lokal (Drift, sqflite, atau lainnya). Menambah dependency baru tidak tercakup oleh ADR ini.
- **WebSocket, NATS, CRDT, Ed25519, certificate pinning**: tiap item perlu ADR sendiri saat mulai dikerjakan.

## Konsekuensi

- `AGENTS.md` tetap menjadi sumber aturan struktur. Tidak perlu diubah.
- `roadmap_implementasi_terpadu_*.md` bagian 3 dan `MTS Volume 3 Chapter 2` perlu diberi catatan bahwa struktur folder di dalamnya tidak berlaku. Belum saya ubah; menunggu persetujuan.

## Catatan

ADR ini tidak menambah dependency dan tidak memindahkan file apa pun.
