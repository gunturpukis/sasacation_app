# 🚀 Sasacation Travel OS: Comprehensive Execution Roadmap (Poin 1 - 3)

Dokumen ini memetakan implementasi terpadu untuk tiga langkah strategis lanjutan hasil audit dewan ahli:
1. **Interactive Screen Flow & Route Graph Navigation**
2. **Design System Semantic Tokens, Shimmer Skeletons & Universal UI States**
3. **Flutter Clean Architecture Implementation Blueprint & Production Code Guide**

---

# 📍 BAGIAN 1: Peta Alur Interaktif & Navigasi Antar Layar (Screen Flow Graph)

Untuk menyatukan seluruh antarmuka yang telah dibangun menjadi satu prototipe pengalaman pengguna (*End-to-End User Experience*) yang utuh dan kohesif:

```
                              [BOTTOM NAVIGATION BAR]
       ┌───────────────┬───────────────────┼───────────────────┬──────────────┐
       ▼               ▼                   ▼                   ▼              ▼
 ┌───────────┐   ┌───────────┐      ┌─────────────┐     ┌─────────────┐┌────────────┐
 │ DISCOVER  │   │ ITINERARY │      │   SASA AI   │     │ EXPERIENCE  ││  PROFILE   │
 │ (Home 31) │   │ (Plan 18) │      │ (Swarm/Chat)│     │  (HUD 14)   ││(Profile 29)│
 └─────┬─────┘   └─────┬─────┘      └──────┬──────┘     └──────┬──────┘└─────┬──────┘
       │               │                   │                   │             │
       ▼               ▼                   ▼                   ▼             ▼
 [Search 26]     [Sync/Collab]      [Swarm Studio 10]   [Offline Mode] [Wallet 8/25]
       │               │                   │                   │             │
       ▼               ▼                   ▼                   ▼             ▼
 [Details 32]    [Book Trip 30]     [AI Prompt Trace]   [Remember 13]  [Ethics 21]
                                                                             │
                                                                             ▼
                                                                       [Partner 6]
                                                                             │
                                                                             ▼
                                                                       [Cloud Ops 3]
```

### Matriks Rute & Transisi Antar Layar:

1. **Rute Utama (Bottom Bar Navigation):**
   - **Tab 1: Discover / Home** (`SCREEN_31`): Titik awal penjelajahan destinasi, budget matcher, dan rekomendasi AI.
     - *Tap Search Bar / Filter* ➔ Navigasi ke **Search Destinations** (`SCREEN_26`).
     - *Tap Kartu Destinasi (misal Nusa Penida)* ➔ Navigasi ke **Destination Details** (`SCREEN_32`).
     - *Tap CTA "Plan Trip with Sasa"* ➔ Masuk ke **Sasa AI Trip Planner** (`SCREEN_18`).
   - **Tab 2: Itinerary / Plan** (`SCREEN_18`): Jantung orkestrasi jadwal TSP, geospasial, dan human-error rest buffer.
     - *Tap "Review & Checkout Itinerary"* ➔ Navigasi ke **Book Your Trip / Dynamic Checkout** (`SCREEN_30`).
     - *Tap "Switch to On-Trip Live Mode"* ➔ Navigasi ke **Sasa Live Companion HUD** (`SCREEN_14`).
   - **Tab 3: Sasa AI FAB (Pusat Navigasi):**
     - *Single Tap* ➔ Buka **Sasa AI Chatbot & Voice Concierge** (`SCREEN_28`).
     - *Long Press / Dev Switch* ➔ Inspeksi kognitif di **Sasa AI Swarm Studio** (`SCREEN_10`).
   - **Tab 4: Experience / On-Trip HUD** (`SCREEN_14`): Telemetri langsung saat perjalanan aktif (cuaca, radar etika, transit).
     - *Trip Selesai / Arsipkan* ➔ Transisi mulus ke **Trip Memories & Digital Journal** (`SCREEN_13`).
   - **Tab 5: Profile & Ecosystem Hub** (`SCREEN_29`):
     - *Menu FinTech & Saldo* ➔ Navigasi ke **Sasa Travel Wallet & FinTech Hub** (`SCREEN_8`).
     - *Menu Dampak Wisata* ➔ Navigasi ke **Local Impact & Ethics** (`SCREEN_21`).
     - *Menu Pengaturan Sistem* ➔ Navigasi ke **Settings & Preferences** (`SCREEN_22`).
     - *Menu Portal Mitra (Mode Kurator/Merchant)* ➔ Navigasi ke **Sasacation Partner Hub** (`SCREEN_6`).
     - *Developer / SRE Menu (Engineering Access)* ➔ Navigasi ke **Sasacation Cloud & Telemetry Ops Hub** (`SCREEN_3`).

---

# 🎨 BAGIAN 2: Implementasi Semantic Tokens, Shimmer Skeleton & Edge States

Mengadopsi seluruh rekomendasi dewan audit multi-disiplin:

### 2.1 Spesifikasi Token Semantik & Fleksibilitas Radius (Design Token Extension)
```json
{
  "semantic_colors": {
    "status_success": "#10B981",
    "status_success_container": "#D1FAE5",
    "status_warning": "#F59E0B",
    "status_warning_container": "#FEF3C7",
    "status_error": "#EF4444",
    "status_error_container": "#FEE2E2",
    "status_info_mesh": "#06B6D4",
    "status_info_container": "#CFFAFE",
    "partner_tier_gold": "#D97706",
    "partner_tier_badge": "#FDE68A"
  },
  "border_radius_tokens": {
    "radius_micro": "4px",
    "radius_sm": "8px",
    "radius_md": "12px",
    "radius_lg": "16px",
    "radius_xl": "24px",
    "radius_full": "9999px"
  },
  "motion_durations": {
    "tap_feedback": "150ms",
    "bottom_sheet_swipe": "300ms",
    "page_transition": "250ms"
  }
}
```

### 2.2 Standarisasi 4 Universal UI States (Edge Case Coverage)
Setiap widget dan layar wajib mengimplementasikan 4 state:
1. **Loading / Shimmer Skeleton State:** Menggunakan animasi gradien pulsa lembut (`surface-container` ke `surface-container-high`) tanpa layout shift.
2. **Empty / Zero Data State:** Ilustrasi ramah bernuansa Teal, judul yang jelas, dan tombol aksi pemandu (cth: *"Belum ada tiket aktif. Mulai rancang perjalanan bersama Sasa AI"*).
3. **Offline Sync Queue State:** Indikator badge luring bertuliskan *"Mode Offline Aktif — 3 transaksi tersimpan dalam antrean lokal Ed25519"*.
4. **Error & Retry State:** Penjelasan error manusiawi dengan tombol re-attempt deterministik (*"Gagal menghubungkan ke cluster Jakarta. [Coba Lagi via Edge Singapore]"*).

---

# 🏗️ BAGIAN 3: Blueprint Implementasi Flutter Clean Architecture

> **Catatan (ADR 001, 8 Des 2026):** Struktur folder di bagian ini **bukan aturan** untuk repo `sasacation_app`. Keputusannya: tetap MVVM + BLoC sesuai `AGENTS.md` (`lib/data`, `lib/viewmodel`, `lib/ui`). Pola Clean Architecture di sini dianggap referensi konsep. Lihat `ADR_001_arsitektur_client.md`.


Struktur direktori produksi untuk repositori Flutter (`sasacation_app`), mengadopsi prinsip **Feature-First + Clean Architecture**:

```
lib/
├── app/
│   ├── app.dart                     # MaterialApp.router & Root BlocProvider
│   ├── routes/
│   │   ├── app_router.dart          # GoRouter konfirgurasi rute 5 pilar
│   │   └── route_names.dart         # Konstanta string URL/Deep link
│   └── theme/
│       ├── app_colors.dart          # Token Teal (#008080) & M3 Surfaces
│       ├── app_semantic_tokens.dart # Semantic Status Tokens (A11y WCAG 2.1)
│       ├── app_typography.dart      # Plus Jakarta Sans styling
│       └── app_theme.dart           # ThemeData & ThemeExtension
│
├── core/
│   ├── constants/                   # API Endpoints, NATS Topics
│   ├── errors/                      # Failure & Exception classes
│   ├── network/
│   │   ├── dio_client.dart          # HTTP client + Certificate Pinning
│   │   ├── nats_client.dart         # NATS JetStream event listener
│   │   └── websocket_client.dart    # Real-time HUD telemetry stream
│   ├── local_storage/
│   │   ├── drift_database.dart      # SQLite offline-first database
│   │   ├── secure_vault.dart        # Biometric encrypted token storage
│   │   └── crdt_sync_engine.dart    # Last-Write-Wins offline WAL sync
│   └── widgets/                     # Core reusable Atomic Design widgets
│       ├── sasa_top_app_bar.dart
│       ├── sasa_bottom_nav_bar.dart
│       ├── sasa_shimmer_card.dart
│       ├── sasa_empty_state_view.dart
│       └── sasa_offline_banner.dart
│
└── features/
    ├── discover/                    # Pilar 1: DISCOVER
    │   ├── data/
    │   │   ├── datasources/         # Remote API & Local Drift Cache
    │   │   ├── models/              # DestinationModel JSON-LD
    │   │   └── repositories/        # DiscoverRepositoryImpl
    │   ├── domain/
    │   │   ├── entities/            # Destination, BudgetMatchResult
    │   │   ├── repositories/        # IDiscoverRepository
    │   │   └── usecases/            # MatchBudgetUseCase, GetTrendingUseCase
    │   └── presentation/
    │       ├── bloc/                # DiscoverBloc, DiscoverEvent, DiscoverState
    │       ├── screens/             # HomeScreen, SearchScreen, DetailsScreen
    │       └── widgets/             # BudgetMatcherSheet, DestinationCard
    │
    ├── plan/                        # Pilar 2: PLAN
    │   ├── domain/usecases/         # OptimizeTspRouteUseCase, InsertRestBufferUseCase
    │   └── presentation/screens/    # TripPlannerScreen, ItineraryTimelineScreen
    │
    ├── fintech_wallet/              # Pilar 3: BOOK & WALLET (MTS Vol 6)
    │   ├── domain/usecases/         # LockFxRateUseCase, SolveDebtGraphUseCase
    │   └── presentation/screens/    # TravelWalletScreen, EscrowStatusSheet
    │
    ├── experience_companion/        # Pilar 4: EXPERIENCE & HUD (MTS Vol 3 & 5)
    │   ├── domain/usecases/         # StreamLiveSensorTelemetryUseCase
    │   └── presentation/screens/    # LiveCompanionHudScreen, VoiceTranslatorModal
    │
    ├── remember/                    # Pilar 5: REMEMBER (MTS Vol 4)
    │   ├── domain/usecases/         # GenerateTripStorylineUseCase, ReconcileBudgetUseCase
    │   └── presentation/screens/    # TripMemoriesScreen, MemoryTimelineScreen
    │
    └── ecosystem_ops/               # Portal Mitra & SRE Kokpit (MTS Vol 7 & 8)
        └── presentation/screens/    # PartnerHubScreen, CloudOpsTelemetryScreen
```

### Contoh Kode Produksi: Flutter Clean Architecture (FinTech Travel Wallet)

#### 1. Domain Entity & Use Case:
```dart
// lib/features/fintech_wallet/domain/entities/wallet_account.dart
class WalletAccount {
  final String id;
  final double balanceIdr;
  final Map<String, double> foreignCurrencies;
  final double? lockedFxRate;
  final DateTime? fxLockExpiresAt;

  const WalletAccount({
    required this.id,
    required this.balanceIdr,
    required this.foreignCurrencies,
    this.lockedFxRate,
    this.fxLockExpiresAt,
  });

  bool get isFxLockActive =>
      fxLockExpiresAt != null && fxLockExpiresAt!.isAfter(DateTime.now());
}

// lib/features/fintech_wallet/domain/usecases/solve_group_debt_usecase.dart
class SolveGroupDebtUseCase {
  final IFinTechRepository repository;
  SolveGroupDebtUseCase(this.repository);

  Future<Either<Failure, GroupDebtSimplification>> execute(String tripId) async {
    return await repository.getSimplifiedDebtGraph(tripId);
  }
}
```

#### 2. BLoC State Management:
```dart
// lib/features/fintech_wallet/presentation/bloc/wallet_bloc.dart
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletAccountUseCase getWallet;
  final SolveGroupDebtUseCase solveDebt;

  WalletBloc({required this.getWallet, required this.solveDebt}) : super(WalletInitial()) {
    on<LoadWalletDashboard>((event, emit) async {
      emit(WalletLoadingState()); // Memunculkan Shimmer Skeleton
      final result = await getWallet.execute();
      result.fold(
        (failure) => emit(WalletErrorState(failure.message)),
        (account) => emit(WalletLoadedState(account)),
      );
    });
  }
}
```

#### 3. Presentation Layer dengan Shimmer Skeleton & Semantic Tokens:
```dart
// lib/features/fintech_wallet/presentation/widgets/wallet_vault_card.dart
Widget buildVaultCard(BuildContext context, WalletState state) {
  final theme = Theme.of(context);
  final semantic = theme.extension<AppSemanticTokens>()!;

  if (state is WalletLoadingState) {
    return const SasaShimmerCard(height: 180, borderRadius: 16);
  }

  if (state is WalletLoadedState) {
    final account = state.account;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF008080), // Teal Brand Core
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TRAVEL VAULT & MULTI-FX', style: theme.textTheme.labelMedium?.copyWith(color: Colors.white70)),
              if (account.isFxLockActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(9999), // ROUND_FULL token
                  ),
                  child: Text('USD/IDR ${account.lockedFxRate} • 48h Lock', style: const TextStyle(color: Colors.white, fontSize: 11)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Rp ${NumberFormat('#,###', 'id_ID').format(account.balanceIdr)}',
            style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  return const SasaEmptyStateView(title: 'Gagal Memuat Saldo Vault');
}
```

---

Dengan master blueprint eksekusi ini, transisi dari desain UI dan spesifikasi MTS Vol 1–8 menuju kode nyata Flutter di repositori `sasacation_app` telah terpetakan 100% secara presisi.
