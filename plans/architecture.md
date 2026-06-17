# MBGTrack — Technical Architecture Document

**Project:** MBGTrack (Makan Bergizi Gratis Monitoring Platform)
**Stack:** Flutter · Firebase · Riverpod · Clean Architecture · Feature-First · Offline-First · AI Food Scanner
**Scale:** Government-scale (Indonesia, ~80M+ beneficiaries projected)
**Document Status:** v1.0 — Architecture Blueprint (no implementation code)

---

## 1. Product Vision

### 1.1 Mission
MBGTrack is the national digital backbone of the **Makan Bergizi Gratis (MBG)** program. It captures, verifies, and reports every meal distributed across schools, pesantren, posyandu, and disaster zones — turning a logistical operation into an auditable, AI-assisted, real-time public health initiative.

### 1.2 Vision Statement
> "Every meal counted. Every child verified. Every rupiah traceable."

### 1.3 Strategic Goals
| Goal | KPI |
|------|-----|
| **Distribution Integrity** | ≥ 99% meals reconciled (planned vs delivered vs consumed) |
| **Nutritional Compliance** | ≥ 95% meals meet AKG (Angka Kecukupan Gizi) standards |
| **Operational Transparency** | 100% transactions auditable end-to-end |
| **Field Usability** | App usable on entry-level Android (1GB RAM) with intermittent 2G/3G |
| **Fraud Prevention** | Multi-modal verification (geo + photo + AI + biometric optional) |
| **Reporting Velocity** | National dashboards refreshed ≤ 5 minutes from field event |

### 1.4 Differentiators
- **AI Food Scanner** — on-device + cloud nutrition recognition tuned for Indonesian cuisine.
- **Offline-first** — every field role must work for hours without connectivity.
- **Government-scale** — designed for 80M beneficiaries, ~50K SPPG (Satuan Pelayanan Pemenuhan Gizi) units, and 600K+ schools.
- **Auditability** — immutable event log compliant with BPK / Inspectorate requirements.

---

## 2. User Roles

Hierarchical, mirroring the BGN (Badan Gizi Nasional) operational structure.

| # | Role | Scope | Primary Device | Primary Use |
|---|------|-------|----------------|-------------|
| 1 | **Super Admin (BGN Pusat)** | National | Web / Tablet | Policy, master data, national KPIs |
| 2 | **Regional Admin (Provinsi/Kabupaten)** | Province / Regency | Web / Tablet | Regional oversight, anomaly review |
| 3 | **SPPG Manager (Dapur)** | Single SPPG unit | Tablet / Phone | Menu planning, procurement, staff |
| 4 | **Nutritionist (Ahli Gizi)** | SPPG / Regional | Tablet | Menu nutrition validation, AKG compliance |
| 5 | **Kitchen Staff (Juru Masak)** | SPPG | Phone | Cooking checklist, batch photos, hygiene log |
| 6 | **Logistics / Driver (Distribusi)** | SPPG → School | Phone | Pickup, transport, GPS tracking, handover |
| 7 | **School Coordinator (Guru/PIC Sekolah)** | School | Phone / Tablet | Receive meals, headcount, feedback |
| 8 | **Beneficiary / Parent (View-only)** | Self / Child | Phone | Verify child got meal, view nutrition info |
| 9 | **Auditor / Inspectorate (BPK, Itjen)** | Read-only national | Web | Read-only audit trail, export reports |
| 10 | **Vendor / Supplier** | Procurement | Phone / Web | Receive POs, confirm delivery to SPPG |

### 2.1 Role Hierarchy

```mermaid
graph TD
    A[Super Admin BGN Pusat] --> B[Regional Admin Provinsi]
    B --> C[Regional Admin Kabupaten]
    C --> D[SPPG Manager]
    D --> E[Nutritionist]
    D --> F[Kitchen Staff]
    D --> G[Logistics Driver]
    D --> H[School Coordinator]
    H --> I[Beneficiary Parent]
    A --> J[Auditor Read-only]
    D --> K[Vendor Supplier]
```

---

## 3. User Journey

### 3.1 Daily Operational Flow (per SPPG)

```mermaid
sequenceDiagram
    participant N as Nutritionist
    participant M as SPPG Manager
    participant V as Vendor
    participant K as Kitchen Staff
    participant AI as AI Food Scanner
    participant L as Logistics
    participant S as School Coord
    participant B as Beneficiary

    N->>M: Submit weekly menu plan AKG-validated
    M->>V: Issue Purchase Orders ingredients
    V->>M: Confirm delivery batches
    K->>K: Cooking checklist hygiene log
    K->>AI: Scan finished meal portion
    AI-->>K: Nutrition profile compliance pass/fail
    K->>L: Handover packed batches QR sealed
    L->>L: GPS tracked transit
    L->>S: Deliver QR scan handover
    S->>S: Mark headcount per class
    S->>B: Distribute meal scan student NIK or card
    B->>S: Optional rating photo feedback
    S-->>M: End-of-day reconciliation
    M-->>Region: Auto report sync
```

### 3.2 Beneficiary Journey (parent view)
1. Onboard via NIK + child's NISN (or one-time school invite code).
2. Subscribe to child's meal feed.
3. Receive push when meal is logged.
4. View today's menu, photo, nutrition breakdown.
5. Submit feedback (rating, allergy report, missed meal complaint).

### 3.3 Auditor Journey
1. SSO via Pusat IT (SIKD / SSO BGN).
2. Filter by region / period / SPPG.
3. Pull immutable event log + reconciliation deltas.
4. Export signed PDF / CSV with hash for evidence.

---

## 4. Information Architecture

### 4.1 Core Domain Entities

```mermaid
erDiagram
    USER ||--o{ ROLE_ASSIGNMENT : has
    ROLE_ASSIGNMENT }o--|| ORG_UNIT : scoped_to
    ORG_UNIT ||--o{ ORG_UNIT : parent_of
    SPPG ||--o{ MENU_PLAN : owns
    MENU_PLAN ||--o{ MENU_ITEM : contains
    MENU_ITEM }o--|| FOOD_CATALOG : references
    SPPG ||--o{ PURCHASE_ORDER : issues
    PURCHASE_ORDER }o--|| VENDOR : assigned_to
    SPPG ||--o{ COOKING_BATCH : produces
    COOKING_BATCH ||--o{ MEAL_SCAN : verified_by
    COOKING_BATCH ||--o{ DISTRIBUTION : sent_via
    DISTRIBUTION }o--|| SCHOOL : delivered_to
    SCHOOL ||--o{ BENEFICIARY : enrolls
    DISTRIBUTION ||--o{ CONSUMPTION_RECORD : produces
    CONSUMPTION_RECORD }o--|| BENEFICIARY : for
    CONSUMPTION_RECORD ||--o{ FEEDBACK : optional
    BENEFICIARY }o--|| PARENT : guardian
```

### 4.2 Information Layers
| Layer | Examples | Refresh |
|------|----------|---------|
| **Master Data** | Provinces, regencies, schools, vendors, food catalog, AKG rules | Weekly / on-change |
| **Operational** | Menu plans, POs, cooking batches, distributions | Real-time |
| **Transactional** | Meal scans, consumption records, feedback | Real-time / offline-queue |
| **Analytical** | Aggregated KPIs, anomaly flags | Near real-time (≤ 5 min) |
| **Audit** | Immutable event log, hashes | Append-only |

---

## 5. Navigation Structure

### 5.1 Shell Strategy
- **Adaptive shell** using `go_router` with `StatefulShellRoute`.
- **Phone:** Bottom nav (3–5 items, role-dependent).
- **Tablet/Web:** Side rail + nested detail pane (master-detail).

### 5.2 Per-Role Top-Level Navigation

| Role | Tab 1 | Tab 2 | Tab 3 | Tab 4 | Tab 5 |
|------|-------|-------|-------|-------|-------|
| Super/Regional Admin | Dashboard | Regions | Anomalies | Reports | Settings |
| SPPG Manager | Today | Menu Plan | Procurement | Distribution | Reports |
| Nutritionist | Menus | AKG Checker | Food Catalog | Reports | — |
| Kitchen Staff | Today's Batch | Scan Meal | Hygiene Log | Notifications | — |
| Logistics | Pickups | Active Trip | History | Notifications | — |
| School Coord | Today's Meals | Headcount | Distribute | Feedback | Reports |
| Parent | Child Feed | Today's Menu | Feedback | Profile | — |
| Auditor | Search | Trail Viewer | Exports | — | — |
| Vendor | POs | Deliveries | Invoices | Profile | — |

### 5.3 Route Tree (illustrative)

```mermaid
graph LR
    Root[/] --> Auth[/auth]
    Auth --> Login[/auth/login]
    Auth --> OTP[/auth/otp]
    Root --> Shell[App Shell]
    Shell --> Home[/home]
    Shell --> Menu[/menu]
    Menu --> MenuDetail[/menu/:id]
    Menu --> AKG[/menu/:id/akg]
    Shell --> Procurement[/procurement]
    Procurement --> PO[/procurement/po/:id]
    Shell --> Cooking[/cooking]
    Cooking --> Scan[/cooking/scan]
    Shell --> Distribution[/distribution]
    Distribution --> Trip[/distribution/trip/:id]
    Shell --> School[/school]
    School --> Headcount[/school/:id/headcount]
    School --> Distribute[/school/:id/distribute]
    Shell --> Reports[/reports]
    Shell --> Settings[/settings]
    Shell --> Sync[/sync]
```

---

## 6. Complete Feature Breakdown

Organized as **bounded contexts**; each becomes a top-level feature folder.

### 6.1 Identity & Access
- Multi-method auth: phone OTP, NIK + password, SSO (Pusat IT), biometric unlock.
- RBAC + ABAC (scope by orgUnitPath).
- Device binding & trusted device list.
- Session policies, forced re-auth on role escalation.

### 6.2 Org & Master Data
- Organizational tree (Pusat → Provinsi → Kabupaten → SPPG → School).
- School registry (NPSN), beneficiary registry (NISN/NIK).
- Vendor registry (NIB), food catalog with TKPI mapping.
- AKG rule sets (per age band, per region).

### 6.3 Menu Planning & Nutrition
- Weekly/cycle menu builder.
- AKG validator (calories, macro, micronutrients, halal flag, allergens).
- Menu approval workflow (Nutritionist → Manager → Regional).
- Cost projection vs HPS.

### 6.4 Procurement
- Purchase Order lifecycle (draft → issued → fulfilled → reconciled).
- Vendor confirmation, partial delivery, rejection.
- Goods receipt with photo + weight scale integration (optional).

### 6.5 Cooking & Production
- Daily batch sheet from menu plan.
- Hygiene checklist (HACCP-lite).
- Photo-required steps; AI scan of finished portion.
- Batch QR generation with cryptographic seal.

### 6.6 AI Food Scanner (see §12)
- On-device classification + portion estimation.
- Cloud verification + nutrition computation.
- Anomaly detection (portion too small, missing protein, etc.).

### 6.7 Distribution & Logistics
- Trip planning, manifest, QR-sealed batches.
- GPS tracking with offline trail buffering.
- Cold-chain / temperature logging (BLE thermometer optional).
- Handover scan at school.

### 6.8 School Reception & Distribution
- Headcount per class, absence reasons.
- Per-student distribution scan (card/NIK/face-optional).
- Leftover & wastage logging.

### 6.9 Beneficiary & Parent
- Child feed, today's menu, photo of received meal.
- Allergy & medical flag, exemption requests.
- Feedback (rating, photo, complaint categories).

### 6.10 Reporting & Analytics
- Real-time KPI dashboards (per role scope).
- Anomaly center (mismatch, fraud signals, SLA breach).
- Export (PDF, XLSX, CSV) with digital signature.
- BPK / Itjen audit views.

### 6.11 Notifications
- FCM with topic + token strategies.
- In-app inbox, SMS fallback (Twilio / local provider) for critical alerts.

### 6.12 Sync & Offline Engine
- Outbox queue, conflict resolution policies, background sync.
- Delta sync for master data; full snapshot fallback.

### 6.13 Observability & Telemetry
- Crashlytics, Performance Monitoring, custom analytics events, feature flags (Remote Config).

### 6.14 Settings & Support
- Language (id, en, regional later), accessibility, data usage mode.
- In-app help center, ticketing, version & data integrity panel.

---

## 7. Firestore Database Design

### 7.1 Design Principles
- **Hybrid model:** Firestore for operational + transactional, **BigQuery** (via Firestore export) for analytics, **Cloud Storage** for media, **Realtime DB** only for live presence/GPS streams.
- **Sharding key:** `orgPath` (materialized path) on every operational doc to enable scoped reads, security rules, and efficient indexing.
- **Denormalization:** read-optimized projections for dashboards.
- **Append-only audit:** `audit_events` collection, never updated, hashed.

### 7.2 Top-Level Collections

```
/users/{userId}
/roleAssignments/{assignmentId}
/orgUnits/{orgUnitId}                       // tree via parentId + path
/schools/{schoolId}
/sppgs/{sppgId}
/vendors/{vendorId}
/foodCatalog/{foodId}
/akgRules/{ruleId}
/beneficiaries/{beneficiaryId}
/parents/{parentId}

/menuPlans/{planId}
   /items/{itemId}                          // subcollection
/purchaseOrders/{poId}
   /lines/{lineId}
/cookingBatches/{batchId}
   /steps/{stepId}
   /scans/{scanId}                          // AI scan results
/distributions/{distributionId}
   /stops/{stopId}
   /events/{eventId}                        // GPS, status
/consumptionRecords/{recordId}              // per-beneficiary meal event
/feedback/{feedbackId}

/notifications/{notificationId}
/auditEvents/{eventId}                      // append-only, hashed chain
/syncCheckpoints/{deviceId}
/featureFlags/{flagId}

/aggregates/daily/{yyyyMMdd}/sppg/{sppgId}  // pre-computed via Cloud Functions
/aggregates/daily/{yyyyMMdd}/region/{regionId}
```

### 7.3 Key Document Shapes (conceptual, not code)

**users/{userId}**
- id, name, phone, nik (hashed), email, status
- defaultRoleId, deviceTokens[], lastActiveAt, locale, kycStatus

**roleAssignments/{id}**
- userId, role, orgUnitId, orgPath, validFrom, validTo, grantedBy

**orgUnits/{id}**
- type (pusat|provinsi|kabupaten|sppg|school), parentId, path (e.g., `/ID/JB/BDG/SPPG-001`), code, name, geo

**cookingBatches/{id}**
- sppgId, orgPath, menuPlanId, dateOps, plannedPortions, producedPortions
- hygieneChecklist[], staffIds[], status, sealHash, createdAt, updatedAt

**cookingBatches/{id}/scans/{scanId}**
- imageRef (Cloud Storage path), onDeviceLabels[], cloudLabels[], nutrition{kcal, protein, ...}
- akgComplianceScore, anomalies[], modelVersion, deviceId, capturedAt, syncedAt

**distributions/{id}**
- batchId, sppgId, schoolId, orgPath, driverId, vehicleId
- manifest[{batchId, portions, sealHash}], status, gpsTrailRef
- pickupAt, arrivedAt, handoverAt, handoverSignatureRef

**consumptionRecords/{id}**
- distributionId, schoolId, beneficiaryId, classId, orgPath
- method (card|nik|face|manual), photoRef, status, recordedAt, recordedBy
- offlineCreatedAt, syncedAt, clientId (idempotency)

**auditEvents/{id}**
- actorId, action, resourceRef, before, after (sanitized), prevHash, hash, signedAt
- orgPath, deviceId, ip, geo

### 7.4 Indexing Strategy
- Composite indexes on `(orgPath, dateOps, status)` for nearly all operational collections.
- TTL on transient collections (`/sync_sessions`, ephemeral GPS in RTDB).
- Avoid hot partitions: prefix `dateOps` with sharded suffix when writes exceed 500/sec on a single SPPG (rare).

### 7.5 Storage Strategy (Cloud Storage)
- Buckets per environment + per region (`mbgtrack-media-asia-southeast2`).
- Path: `/{orgPath}/{yyyy}/{MM}/{dd}/{collection}/{docId}/{filename}`.
- Image variants (thumb / md / original) generated by Cloud Functions trigger.

### 7.6 Analytics Pipeline
- Firestore → BigQuery export (managed extension).
- Scheduled Cloud Functions roll up `/aggregates/daily/...`.
- Looker Studio / Metabase dashboards consume BigQuery.

---

## 8. Security Model

### 8.1 Defense Layers
1. **Identity** — Firebase Auth (Phone OTP, Email, Custom token via SSO Pusat IT), App Check, reCAPTCHA Enterprise on web.
2. **Authorization** — Custom claims (`role`, `orgPath`, `orgUnitId`, `scopes[]`) + Firestore Security Rules + Cloud Function gatekeepers.
3. **Data** — Field-level encryption for PII (NIK), KMS-managed keys, hashed identifiers in indexes.
4. **Transport** — TLS 1.3, certificate pinning on mobile.
5. **Device** — App Check (Play Integrity / DeviceCheck), root/jailbreak detection (best-effort), biometric unlock for sensitive roles.
6. **Audit** — Append-only event log with hash chaining; daily Merkle root anchored to BigQuery + signed snapshot.

### 8.2 RBAC + ABAC Matrix (excerpt)

| Resource | Super Admin | Regional Admin | SPPG Manager | Kitchen | Logistics | School | Parent | Auditor |
|---|---|---|---|---|---|---|---|---|
| orgUnits R | All | Subtree | Own | Own | Own | Own | — | All |
| orgUnits W | All | Subtree | — | — | — | — | — | — |
| menuPlans | RW All | RW Subtree | RW Own | R Own | — | R | — | R |
| cookingBatches | R All | R Subtree | RW Own | RW Own | R Own | — | — | R |
| distributions | R All | R Subtree | RW Own | R Own | RW Own | RW Inbound | — | R |
| consumptionRecords | R All | R Subtree | R Own | — | — | RW Own | R Child | R |
| feedback | R All | R Subtree | R Own | — | — | RW Own | RW Own | R |
| auditEvents | R All | R Subtree | R Own | — | — | — | — | R All |

### 8.3 Security Rule Patterns (conceptual)
- Every operational doc carries `orgPath`. Rules check `request.auth.token.orgPath` is a prefix.
- Write paths route through **Cloud Functions** when business invariants matter (PO state machine, batch sealing, audit emission). Direct client writes only for read-optimized denormalizations validated server-side.
- Idempotency via `clientId` enforced in transactions for offline writes.

### 8.4 Privacy & Compliance
- **UU PDP (Indonesia Personal Data Protection Law)** alignment.
- Data residency: `asia-southeast2` (Jakarta) primary; DR in `asia-southeast1`.
- Data minimization: NIK stored hashed where matching is enough; raw NIK only in `users` (encrypted field).
- Consent capture for parent + child profile.
- Right-to-erasure workflow with audit retention overrides per regulation.

### 8.5 Threat Model (selected)
| Threat | Mitigation |
|---|---|
| Fake meal logging | AI scanner + GPS + QR seal + photo + ratio anomaly detection |
| Replay of QR seals | Time-bound HMAC seal, single-use server-side mark |
| Account takeover | App Check, device binding, OTP rate limit, anomaly login alerts |
| Insider data leak | Field-level encryption, scoped rules, immutable audit |
| Network MITM | TLS 1.3 + cert pinning |
| Bulk scraping | Function quotas, BigQuery for analytics not Firestore |

---

## 9. Flutter Folder Structure

Feature-first + Clean Architecture. Each feature contains its own `data/`, `domain/`, `presentation/`.

```
mbgtrack/
├── android/  ios/  web/  windows/  macos/  linux/
├── pubspec.yaml
├── analysis_options.yaml
├── build.yaml
├── firebase.json
├── firestore.rules
├── firestore.indexes.json
├── storage.rules
├── functions/                              // Cloud Functions (TS) — separate package
├── tools/                                   // codegen, scripts
├── assets/
│   ├── images/  icons/  lottie/  fonts/
│   └── ml/                                 // tflite models, labels
├── l10n/                                   // arb files
└── lib/
    ├── main_dev.dart
    ├── main_staging.dart
    ├── main_prod.dart
    ├── bootstrap.dart                       // common DI/init
    ├── app/
    │   ├── app.dart
    │   ├── router/
    │   │   ├── app_router.dart
    │   │   ├── guards/
    │   │   └── routes.dart
    │   ├── theme/
    │   ├── localization/
    │   └── observers/
    ├── core/
    │   ├── config/                         // env, flavors, remote config
    │   ├── constants/
    │   ├── error/                          // Failure, AppException
    │   ├── network/                        // dio, interceptors, connectivity
    │   ├── storage/                        // hive/isar, secure storage
    │   ├── sync/                           // outbox, scheduler
    │   ├── crypto/                         // hashing, signing
    │   ├── logging/                        // logger, crashlytics adapter
    │   ├── utils/
    │   ├── widgets/                        // shared atoms/molecules
    │   ├── services/                       // location, camera, fcm, biometric
    │   └── ml/                             // tflite runner, preprocessing
    ├── shared/
    │   ├── domain/                         // shared entities (OrgUnit, AuditEvent)
    │   ├── data/                           // shared DTOs, mappers
    │   └── presentation/                   // shared providers, dialogs
    └── features/
        ├── auth/
        │   ├── data/
        │   │   ├── datasources/{auth_remote_ds.dart, auth_local_ds.dart}
        │   │   ├── dtos/
        │   │   ├── mappers/
        │   │   └── repositories/auth_repository_impl.dart
        │   ├── domain/
        │   │   ├── entities/
        │   │   ├── repositories/auth_repository.dart
        │   │   └── usecases/{sign_in_with_otp.dart, ...}
        │   └── presentation/
        │       ├── providers/              // Riverpod
        │       ├── controllers/            // AsyncNotifier
        │       ├── pages/
        │       └── widgets/
        ├── org/
        ├── menu_planning/
        ├── procurement/
        ├── cooking/
        │   └── presentation/pages/{batch_page.dart, scan_page.dart}
        ├── ai_scanner/
        │   ├── data/
        │   ├── domain/
        │   └── presentation/
        ├── distribution/
        ├── school_reception/
        ├── beneficiary/
        ├── parent_feed/
        ├── reporting/
        ├── notifications/
        ├── audit/
        └── settings/
```

### 9.1 Conventions
- **One bounded context per feature**; cross-feature reuse goes through `shared/` or `core/`.
- **Domain layer is pure Dart** (no Flutter, no Firebase imports).
- **Repositories** defined in `domain/`, implemented in `data/`.
- **Mappers** isolate Firestore/DTO models from entities.
- **Codegen:** `freezed`, `json_serializable`, `riverpod_generator`, `go_router_builder`.
- **Lints:** `very_good_analysis` + custom rules.

---

## 10. State Management Strategy

### 10.1 Riverpod Layering

```mermaid
graph TD
    UI[Widgets / Pages] --> CTRL[AsyncNotifier Controllers feature presentation]
    CTRL --> UC[Use Cases domain]
    UC --> REPO[Repository Interface domain]
    REPO --> REPOIMPL[Repository Impl data]
    REPOIMPL --> RDS[Remote DataSource Firestore Functions]
    REPOIMPL --> LDS[Local DataSource Isar Hive]
    REPOIMPL --> SYNC[Sync Engine Outbox]
    SYNC --> RDS
    LDS <-->|cache| REPOIMPL
```

### 10.2 Provider Taxonomy
| Type | Use |
|------|-----|
| `Provider` | Pure dependencies (config, mappers, services) |
| `FutureProvider` / `StreamProvider` | One-shot or stream reads |
| `AsyncNotifierProvider` | Screen / feature controllers with async state |
| `NotifierProvider` | Synchronous UI state (filters, toggles) |
| `family` | Parameterized fetches (e.g., per batchId) |
| `autoDispose` | Default for screen-scoped providers |
| `keepAlive` | Only for app-shell or critical streams |

### 10.3 Patterns
- **State = `AsyncValue<DomainState>`** to unify loading/error/data.
- **Optimistic updates** for offline writes; reconciler resolves on sync.
- **Selectors** via `select` to minimize rebuilds.
- **Side-effects** in controllers, not widgets; widgets call `ref.read(...).method()`.
- **Testing:** `ProviderContainer` with overrides; repository fakes in domain tests.

### 10.4 Cross-Cutting State
- **Auth/session** — global keepAlive provider.
- **Connectivity** — stream provider; UI banners + sync engine listen.
- **Sync status** — outbox provider exposes pending counts + last sync.
- **Feature flags** — Remote Config provider with hot reload.

---

## 11. API / Data Flow Diagram

### 11.1 Macro Data Flow

```mermaid
graph LR
    subgraph Client Flutter App
      UI[UI Widgets]
      CTRL[Riverpod Controllers]
      UC[Use Cases]
      REPO[Repositories]
      LDS[Local Isar/Hive]
      OUTBOX[Outbox Queue]
      MLE[On-device TFLite]
    end

    subgraph Firebase Edge
      AUTH[Firebase Auth + AppCheck]
      FS[Firestore]
      RTDB[Realtime DB live GPS]
      CS[Cloud Storage media]
      FCM[FCM]
      RC[Remote Config]
      CRA[Crashlytics + Perf]
    end

    subgraph Backend Cloud Functions Run
      GW[HTTPS Callable Gateways]
      WF[Workflow Orchestrators]
      AIV[AI Verification Service]
      AGG[Aggregator Jobs]
      AUDIT[Audit Signer]
    end

    subgraph Analytics
      BQ[BigQuery]
      LK[Looker Studio]
    end

    UI --> CTRL --> UC --> REPO
    REPO --> LDS
    REPO --> OUTBOX --> GW
    REPO -->|reads| FS
    UI --> MLE
    MLE --> REPO
    GW --> WF --> FS
    WF --> AIV
    AIV --> CS
    FS -->|trigger| AGG
    AGG --> BQ
    FS --> AUDIT --> FS
    FCM --> UI
    RC --> UI
    CS <--> UI
    RTDB <--> UI
    BQ --> LK
```

### 11.2 Write Path (offline-first, e.g., consumption record)
1. UI dispatches use case.
2. Repository writes to **local Isar** with `pending` flag and `clientId`.
3. **Outbox** enqueues mutation envelope (idempotent).
4. Sync engine, when online, calls **HTTPS Callable** (`recordConsumption`) with App Check token.
5. Cloud Function validates RBAC/ABAC, runs invariants, writes to Firestore in transaction, emits `auditEvent`.
6. Function returns canonical doc; client reconciles local row, clears `pending`.
7. Conflict resolution: server is authoritative; client surfaces diff if rejected.

### 11.3 Read Path
- **Hot data** (today's batches/distributions): `Stream` from Firestore with local cache fallback.
- **Cold data** (history, reports): paginated `Future` calls; stored in Isar with TTL.
- **Aggregates**: read from `/aggregates/...` (pre-computed) — never compute heavy joins on client.

### 11.4 Notification Flow
- Server-side: Cloud Function on doc change → FCM topic (`org_<orgPath>` / `user_<id>`).
- Client subscribes based on roles + opt-ins; SMS fallback for critical SLA misses.

---

## 12. AI Food Scanner Architecture

### 12.1 Goals
- Identify dishes (Indonesian + regional cuisine).
- Estimate **portion size** and **plate composition** (rice / protein / veg / fruit / dairy).
- Compute **nutrition** (kcal, macros, key micros) and **AKG compliance**.
- Detect anomalies (missing protein, undersized portion, swapped meal).

### 12.2 Two-Tier Inference

```mermaid
graph TD
    CAM[Camera Capture] --> PRE[Preprocess crop normalize]
    PRE --> ODM[On-device TFLite multi-head]
    ODM --> LBL[Top-k labels + confidence]
    ODM --> SEG[Plate segmentation mask]
    ODM --> POR[Portion regression]
    LBL --> DEC{Confidence threshold}
    DEC -->|High| LOCAL[Use on-device result]
    DEC -->|Low or quality flag| CLOUD[Queue cloud verification]
    LOCAL --> NUT[Nutrition lookup TKPI]
    CLOUD --> CFV[Cloud Function -> Vertex AI / custom model]
    CFV --> NUT
    NUT --> AKG[AKG compliance check]
    AKG --> RES[Scan Result persisted]
    RES --> AUDIT[Audit event]
```

### 12.3 On-Device Stack
- **Model:** quantized MobileNetV3 / EfficientNet-Lite multi-head (classification + segmentation + portion regression).
- **Runtime:** TFLite with NNAPI / GPU delegate; CPU fallback.
- **Size budget:** ≤ 25 MB packaged; downloaded variants via Firebase ML model hosting for low-end devices.
- **Privacy:** image stays local on high-confidence path; only metadata uploaded.

### 12.4 Cloud Verification
- **Trigger:** low confidence, anomaly suspicion, periodic spot-check (e.g., 5% sample), or auditor request.
- **Service:** Cloud Function calls Vertex AI custom endpoint or hosted model on Cloud Run with GPU.
- **Decoupled queue:** Pub/Sub for batched processing; backpressure-safe.

### 12.5 Nutrition & Compliance
- **TKPI (Tabel Komposisi Pangan Indonesia)** mapped in `foodCatalog`.
- **AKG rules** parameterized per beneficiary group (PAUD, SD, SMP, SMA, ibu hamil, balita).
- Compliance score = weighted match across kcal, protein, Fe, Ca, vitamin A, halal flag, allergen.

### 12.6 Quality & Drift
- **Telemetry:** capture quality (blur, lighting), confidence histograms, label distribution per region.
- **Active learning loop:** auditor-confirmed scans flow to a curated dataset → retraining cadence (monthly).
- **Versioning:** `modelVersion` stamped on every scan; rules engine recomputes if model upgrade is material.
- **Bias controls:** regional cuisine coverage tracked; minimum sample threshold per province before promoting a model.

### 12.7 Anti-Fraud Heuristics
- Cross-check `cookingBatch.producedPortions` vs scan-derived plate count.
- Geo + time fence: scan must occur at SPPG geofence within cooking window.
- Reuse detection: perceptual hash of plate image vs recent scans.
- Seal verification: batch QR HMAC must be valid and unused.

### 12.8 Fallbacks
- Camera unavailable / low-end device: manual selection from menu plan + photo upload (cloud-only inference).
- Air-gapped sites: store-and-forward; cloud verification deferred.

---

## 13. Scalability Considerations

### 13.1 Capacity Targets
| Dimension | Target |
|---|---|
| Beneficiaries | 80M |
| Active SPPGs | 50K |
| Daily meal events | 80M+ |
| Peak QPS (writes) | 25K (lunch window concurrency) |
| Concurrent app sessions | 1M |
| Media uploads/day | ~100M images (variants included) |

### 13.2 Strategies

**Data tier**
- **Hot/cold separation:** Firestore for last 90 days operational; archive to BigQuery + Cloud Storage Coldline.
- **Pre-aggregation:** all dashboards read `/aggregates/...`; never scan raw collections.
- **Sharded counters** for per-region totals (Firestore distributed counter pattern).
- **Document size discipline:** keep ≤ 100KB; subcollections for unbounded lists.

**Compute tier**
- **Cloud Functions Gen 2 + Cloud Run** for stateful/long workloads (AI verification, exports).
- **Pub/Sub** as the spine for fan-out (audit, aggregation, notifications).
- **Region pinning** to `asia-southeast2`; multi-region replication for disaster recovery.
- **Cold-start mitigation:** min instances on critical callables.

**Client tier**
- **Aggressive caching:** Isar with TTL, conditional fetch using ETags.
- **Bundle splitting:** deferred components for admin-only features on web.
- **Image budget:** capture at constrained resolution (e.g., 1280px long-edge), upload variants async.
- **Background work:** WorkManager (Android) / BGTaskScheduler (iOS) for sync, throttled by battery & network.
- **Low-end device tier:** feature-flagged "Lite mode" disables on-device ML, uses cloud-only path with reduced media quality.

**Offline-first**
- **Outbox** with exponential backoff, jitter, and per-feature priority lanes (consumption > feedback > telemetry).
- **Delta sync** for master data via `updatedAt` + checksum; full snapshot fallback weekly.
- **Conflict policy:** server-authoritative for state machines; LWW only for personal preferences.

**Cost & efficiency**
- **Storage tiering** for media (Standard 30d → Nearline → Coldline).
- **Function concurrency tuning** to avoid Firestore contention.
- **BigQuery slot reservations** for nightly heavy jobs; on-demand for ad-hoc.
- **Per-org quotas** to neutralize a single SPPG runaway client.

**Reliability**
- SLOs: 99.9% write success during lunch window; p95 callable latency ≤ 800ms; sync recovery ≤ 30 min after outage.
- Circuit breakers in client to degrade gracefully (queue + banner).
- Game-day exercises: simulate regional outage, AI endpoint failure, FCM degradation.

**Observability**
- Tracing (Cloud Trace), structured logging, RED metrics per callable.
- Synthetic probes from multiple regions.
- Dashboards per role (Ops, SRE, Product, Security).

**Governance**
- Multi-environment (dev / staging / prod) with separate Firebase projects.
- Infrastructure as Code (Terraform) for projects, IAM, indexes, rules.
- Release trains with feature flags; staged rollout per province.

### 13.3 Rollout Plan (logical phases, no time estimates)
1. **Pilot** — 1 province, ~50 SPPGs; validate offline + AI accuracy.
2. **Regional Expansion** — onboard provinces in waves; tune AKG rule sets per region.
3. **National** — full master data load, parent app general availability.
4. **Optimization** — model retraining cadence, cost tuning, archival policies.

---

## Appendix A — Cross-cutting Decisions Snapshot

| Concern | Decision |
|---|---|
| Routing | `go_router` with `StatefulShellRoute`, route guards by claims |
| DI | Riverpod providers (no separate DI container) |
| Local DB | **Isar** primary (typed, fast); Hive for simple KV; `flutter_secure_storage` for secrets |
| Models | `freezed` + `json_serializable` |
| Networking | Firebase SDKs + `dio` for non-Firebase HTTP (e.g., gov SSO) |
| Background | `workmanager` + Firebase Messaging background isolate |
| Maps/GPS | `geolocator` + `flutter_map` (or Google Maps SDK if licensing approved) |
| QR | `mobile_scanner` + HMAC-signed payloads |
| Crypto | `cryptography` package; KMS-managed keys server-side |
| Telemetry | Firebase Analytics + Crashlytics + Performance + custom events |
| Testing | `flutter_test`, `mocktail`, `integration_test`, golden tests for critical UI |
| CI/CD | GitHub Actions / GitLab CI → Firebase App Distribution → Play/App Store; Terraform for infra |

---

*End of v1.0 architecture blueprint. No implementation code included by design.*
