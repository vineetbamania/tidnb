# TIDNB Engineering & Architectural Standards

**Things I Did Not Buy (TIDNB)**  
*Quiet surface, heavy engine.*

This document establishes the official engineering, code quality, architectural, and security standards for the TIDNB codebase. Every contributor, maintainer, and automated agent must adhere to these standards.

---

## 1. Architectural Philosophy: "Quiet Surface, Heavy Engine"

TIDNB is an anti-impulse, high-ticket restraint tool. It is **not** an expense tracker, a personal finance budgeting app, or a social feed.

### 1.1 The 95/5 Rule
- **95% of intelligence runs silently under the hood:** The deterministic rules engine, cost-per-use projections, life-energy calculations, and behavioral dampeners operate quietly on-device.
- **5% is surfaced:** The primary loop is centered around three clean surfaces plus focused utility views:
  1. **Surface 1: Home Screen (Single Focus View):** Hero Metric (Total Saved / Freedom Days), Active Cooling-Off Vaults, and a single tactile `+ Log an Urge` button.
  2. **Surface 2: Vault & Trends Drawer (On-Demand):** Monthly Ghost Portfolio, PDF Slip export, private impulse insights, and Graveyard trophy receipts.
  3. **Surface 3: 15-Second Logging Modal:** Quick item entry (manual or pre-filled from OS Share Sheet), 2 rapid taps (usage frequency & payment mode), immediate verdict stamp.
  4. **Secondary Utility Screens:** Baseline Onboarding (`OnboardingScreen`), Machine Config (`SettingsScreen`), App Manifesto & 21 Rules (`ManifestoScreen`), and Trophy Brag Card Generator (`BragCardScreen`).

### 1.2 Zero-Server, 100% Offline-First Mandate
- **No Remote User Database:** User financial baselines and urges remain strictly on the local device.
- **\$0 Server Cost:** Zero mandatory backend infrastructure, zero telemetry databases, zero authentication servers.
- **Deterministic Local Computation:** Scoring runs locally via pure Dart functions. Never invoke remote LLMs or external microservices to evaluate an urge.
- **Zero Third-Party Trackers:** No analytics SDKs (Mixpanel, AppsFlyer, Firebase Analytics, Meta SDK) that leak financial amounts, browsing habits, or urge logs.

---

## 2. Code Organization & Layered Architecture

The application strictly follows Clean Layered Architecture with unidirectional data flow:

```
lib/
├── main.dart                  # Application entrypoint
├── core/                      # Cross-cutting primitives, local services, formatters
│   ├── services/              # HomeWidgetService, NotificationScheduleService, PdfSlipGenerator, ProLicensingService
│   └── utils/                 # Pure utility functions (CurrencyFormatter, ShareUrlSanitizer)
├── app/                       # App lifecycle, deep-link/share routing, theme
│   ├── app.dart               # TidnbApp lifecycle, HomeWidget & Share intent coordination
│   └── theme/                 # TidnbColors & TidnbTheme modern brutalist dark tokens
├── domain/                    # Enterprise & business logic (Zero Flutter dependencies)
│   ├── models/                # Immutable domain entities (UrgeItem, UserBaseline, GhostPortfolio)
│   └── engine/                # Pure deterministic categorization & adaptive math engine (TidnbEngine)
├── data/                      # Data access & persistence implementations
│   ├── database/              # SQLite schema, migrations, connection provider (TidnbDatabase)
│   └── repositories/          # Concrete repository implementations (CRUD, decay, JSON/CSV portability)
├── state/                     # State management layer (ChangeNotifier)
│   └── tidnb_controller.dart  # Unified application state controller
└── presentation/              # Declarative UI layer (Flutter widgets)
    ├── onboarding/            # 3-Number Baseline capture screen
    ├── home/                  # Surface 1: Hero header, active vault list, verdict badges
    ├── vault_drawer/          # Surface 2: Ghost Portfolio, insights, Graveyard receipts
    ├── logging/               # Surface 3: 15-Second logging bottom sheet
    ├── settings/              # Machine Config (baseline, IAP licensing, notifications, backups)
    ├── manifesto/             # Philosophy, formulas, 21 Rules, sanitized diagnostics
    └── brag_card/             # "Survived the Urge" Trophy PNG generator & Instagram/Gallery share
```

### 2.1 Layer Dependency Rules
1. **Domain Layer:** Pure Dart only. **Never** import `package:flutter/material.dart` or any storage packages into `lib/domain/`. Domain models and the engine must be testable without the Flutter test harness.
2. **Data Layer:** Implements persistence over SQLite (`sqflite`) and local backups.
3. **State Layer:** Orchestrates data flow between repositories, local services, and the domain engine. Exposes high-level commands and state getters to UI.
4. **Presentation Layer:** Strictly declarative. UI widgets never directly access the SQLite database or execute financial formulas directly; all interactions route through `TidnbController`.

---

## 3. Dart & Flutter Coding Standards

### 3.1 Immutability & Safety
- **Every Domain Model must be immutable:** Use `final` fields, `const` constructors, and provide `copyWith()` methods for updates.
- **No Shared Mutable State:** Collections returned from repositories must be unmodifiable or defensively copied (`List.unmodifiable(...)` or `List.from(...)`).
- **Null-Safety:** Zero postfix `!` operators in `lib/`. Always prefer pattern matching, explicit null checks (`if (val != null)`), or default fallbacks (`??`).

### 3.2 UI & Theme Guidelines
- **Modern Brutalist Palette (`TidnbColors`):**
  - `TidnbColors.obsidian`: `#0D0D0D` (Primary background)
  - `TidnbColors.surface`: `#161616` (Card / surface dark)
  - `TidnbColors.surfaceElevated`: `#1F1F1F` (Elevated panels / snackbars)
  - `TidnbColors.border`: `#2B2B2B` (Hard structural borders)
  - `TidnbColors.offWhite`: `#F5F5F0` (Primary text)
  - `TidnbColors.mutedText`: `#9A9A92` (Muted secondary text)
  - `TidnbColors.electricLime`: `#CCFF00` (Savings / Freedom / Legit Need)
  - `TidnbColors.safetyVermilion`: `#FF4500` (Warning / EMI Trap / Fantasy Self)
  - `TidnbColors.amberWarning`: `#FFB000` (Dust Collector / Craving resistance)
- **Zero Clutter:** No decorative gradients, pastel illustrations, floating decorative badges, or unnecessary animations.
- **Haptics:** Provide subtle tactile feedback on key milestones: tapping `+ Log an Urge`, stamping a verdict, resisting cravings, or killing an urge in the graveyard.

### 3.3 Numeric & Currency Formatting
- **Standard Currency:** Default formatting follows Indian Rupee conventions (`₹1,50,000` via `NumberFormat.currency(locale: 'en_IN', symbol: '₹')`).
- **Precision:** Prices and incomes are treated as `double`. Always validate `.isFinite` and clamp negative inputs using `math.max(0.0, value)`.
- **Division-by-Zero Protection:** All rate calculations ($R_{\text{hour}}, R_{\text{day}}$, cost-per-use) must safeguard against zero, negative, or non-finite values by defaulting gracefully to `0.0`.

---

## 4. Testing & Quality Assurance Standards

### 4.1 Coverage Expectations
- **Domain Engine (`lib/domain/engine/`):** **100% test coverage.** Every rule (`EMI TRAP`, `DUST COLLECTOR`, `FANTASY SELF`, `LEGIT NEED`), late-night dampening, repeat category penalties, non-finite guards, and behavioral decay must have deterministic unit tests.
- **Domain Models (`lib/domain/models/`):** **100% test coverage.** Serialization, math calculations, and state predicates must be verified.
- **Repository & State:** **>= 90% test coverage.** SQLite repository behavior, mock repository behavior, and controller notify listeners must be thoroughly tested.
- **Global Coverage:** **>= 80% line coverage** enforced by `./scripts/verify_sanity.sh` and CI.

### 4.2 Deterministic Testing Rules
- Always inject `DateTime now` into time-sensitive methods (`TidnbEngine.evaluate`, `processBehavioralDecay`, `getRestraintStreak`). Never call un-mocked `DateTime.now()` in core business logic without an override parameter.
- Use `FakeAsync` or fixed timestamps to test vault expirations and late-night hour dampeners (10 PM – 5 AM).

---

## 5. Security, Privacy & Compliance

1. **No Network Telemetry for Financial Data:** Under no circumstance should user financial figures ($I_{\text{net}}, E_{\text{fixed}}$, urge prices) be transmitted across the network.
2. **Link Ingestion Privacy:** When parsing product URLs from the OS Share Sheet, accept `https://` links only, extract titles strictly on-device from URL slugs/text prefixes, and strip tracking parameters (`utm_*`, `pf_rd_*`, `pd_rd_*`, `aff_id`, `fbclid`, `gclid`, etc.) with zero network requests.
3. **Local Encryption (Roadmap):** For future encrypted exports and iCloud/Google Drive backups, encrypt user database exports with user-derived keys.

---

## 6. Git & Contribution Workflow

- **Branching Strategy:**
  - `main`: Production-ready, tagged releases.
  - `develop`: Primary integration branch for active development.
  - `feat/<feature-name>`: Feature branches created off `develop`.
  - `fix/<fix-name>`: Bugfix branches created off `develop`.
- **Commit Messages:** Follow the Conventional Commits specification:
  - `feat: add OS share sheet URL extraction`
  - `fix: correct cost-per-use calculation for rare hobby assets`
  - `test: add unit tests for late night dampener`
  - `docs: update platform-specific share extension standards`
- **Pull Request Gates:**
  1. `flutter analyze --fatal-infos --fatal-warnings` passes with zero issues.
  2. `./scripts/verify_sanity.sh` passes 100% with >= 80% line coverage.
  3. No business logic in presentation widgets.
