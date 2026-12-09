# 📘 Sasacation Master Technical Specification (MTS)
## Volume 3: Engineering Architecture, System Design & Data Contracts
**Version:** 1.0 (Draft Final)  
**Status:** Approved for Core Platform Engineering  
**Document Owner:** Sasacation Chief Technology Officer & Principal Systems Architect  
**Target Audience:** Lead Engineers, Backend / Frontend / AI Infrastructure Teams, DevOps  

---

### Table of Contents
1. High-Level Enterprise System Topology
2. Client Architecture (Flutter Clean Architecture)
3. Backend Microservices Blueprint (NestJS & Go Services)
4. AI Cognitive Gateway & Orchestration Architecture
5. Database Schemas (PostgreSQL & Vector Store)
6. Event-Driven Messaging & Real-Time Sync (Redis & Kafka/NATS)
7. Security, Offline Resilience & API Specifications

---

### Chapter 1 — High-Level Enterprise System Topology
Sasacation beroperasi di atas arsitektur hybrid multi-cloud dengan fokus pada low-latency AI orchestration dan offline-first synchronization pada client device.

```
                  ┌─────────────────────────────────────────────────┐
                  │          Edge Network & CDN (Cloudflare)        │
                  └────────────────────────┬────────────────────────┘
                                           │
                                           ▼
                  ┌─────────────────────────────────────────────────┐
                  │            API Gateway (Kong / Envoy)           │
                  │   Rate Limiting | JWT Auth | Device Fingerprint │
                  └──────┬─────────────────┬─────────────────┬──────┘
                         │                 │                 │
         ┌───────────────▼────────┐ ┌──────▼─────────┐ ┌─────▼────────────────┐
         │ Travel Services        │ │ AI Orchestrator│ │ Real-Time Companion  │
         │ (NestJS Microservices) │ │ (LangGraph/Go) │ │ (WebSocket / gRPC)   │
         └──────┬─────────────────┘ └──────┬─────────┘ └─────┬────────────────┘
                │                          │                 │
 ┌──────────────▼──────────────────────────▼─────────────────▼────────────────┐
 │                 Enterprise Data & Streaming Backplane                      │
 │ - Transactional DB: PostgreSQL 16 (TimescaleDB for GPS/telemetry)          │
 │ - Vector Embeddings: pgvector & Qdrant (Semantic Travel Retrieval)         │
 │ - Event Stream: Kafka / Redis Cluster (Real-time Pub/Sub)                  │
 └────────────────────────────────────────────────────────────────────────────┘
```

---

### Chapter 2 — Client Architecture (Flutter Clean Architecture)

> **Catatan (ADR 001, 8 Des 2026):** Struktur folder di bagian ini **bukan aturan** untuk repo `sasacation_app`. Keputusannya: tetap MVVM + BLoC sesuai `AGENTS.md` (`lib/data`, `lib/viewmodel`, `lib/ui`). Pola Clean Architecture di sini dianggap referensi konsep. Lihat `ADR_001_arsitektur_client.md`.

Aplikasi mobile Sasacation dibangun dengan Flutter memanfaatkan **Clean Architecture & Feature-First Modular Pattern**:

1. **Presentation Layer:**
   - State Management: BLoC / Cubit.
   - UI Engine: Reusable Design System Tokens (Teal #008080 primary palette, Plus Jakarta Sans, M3 spacing).
   - Local HUD Widgets: Floating Sasa AI trigger, Real-time telemetry overlay.
2. **Domain Layer:**
   - Pure Dart business logic without framework dependencies.
   - Use cases: `GenerateItineraryUseCase`, `AuditExpenseStreamUseCase`, `ProcessLiveTranslationUseCase`.
   - Domain Entities & Value Objects.
3. **Data Layer:**
   - Repository Implementations.
   - Local Data Source: SQLite (Drift) & Isar DB untuk offline-first capabilities.
   - Remote Data Source: Retrofit / Dio HTTP client & WebSocket channel.

---

### Chapter 3 — AI Cognitive Gateway & Pipeline
Sasa AI Engine menggunakan pendekatan **Orchestrated Agentic Workflows** (Multi-Agent Swarm):

1. **Planner Agent:** Menangani constraint satisfaction problem (TSP, budget caps, transit time matrices).
2. **Contextual Companion Agent:** Mengintegrasikan live sensor inputs (GPS coordinates, accelerometer activity state, current local weather API).
3. **Memory & Reflective Agent:** Melakukan post-trip ingestion terhadap metadata foto EXIF, transaksi dompet, dan sentimen log harian.

---

### Chapter 4 — Core Database Schemas & Data Contracts

#### 4.1 Schema: Trips & Dynamic Itineraries
```sql
CREATE TABLE trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total_budget NUMERIC(12, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'IDR',
    status VARCHAR(30) DEFAULT 'PLANNING', -- PLANNING, ACTIVE_ON_TRIP, COMPLETED
    local_impact_score INT DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE itinerary_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
    day_number INT NOT NULL,
    time_slot TIME NOT NULL,
    title VARCHAR(255) NOT NULL,
    category VARCHAR(50), -- SIGHTSEEING, FOOD, TRANSIT, REST_BUFFER
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    estimated_cost NUMERIC(10, 2) DEFAULT 0,
    is_buffer_pause BOOLEAN DEFAULT FALSE,
    ai_rationale TEXT,
    order_index INT NOT NULL
);
```

#### 4.2 Schema: Live Companion Telemetry & Memory
```sql
CREATE TABLE trip_memories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES trips(id),
    poi_id UUID REFERENCES itinerary_items(id),
    photo_url TEXT NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    captured_at TIMESTAMP WITH TIME ZONE,
    ai_story_caption TEXT,
    local_impact_verified BOOLEAN DEFAULT FALSE
);
```

---

### Chapter 5 — Security, Edge Privacy & Offline Resilience
1. **Zero-Knowledge GPS Redaction:** Koordinat GPS dienkripsi saat transit; data lokasi historis di-anonymize setelah trip selesai.
2. **Offline Mode Bundle:** Sebelum berangkat, client mengunduh SQLite package yang berisi vector map lokal, voucher QR offline terverifikasi (HMAC signature), dan translation dictionary lokal.
