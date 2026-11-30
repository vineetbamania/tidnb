# TIDNB Engineering & Architectural Standards

**Things I Did Not Buy (TIDNB)**  
*Quiet surface, heavy engine.*

This document establishes the official engineering, code quality, architectural, and security standards for the TIDNB codebase. Every contributor, maintainer, and automated agent must adhere to these standards.

---

## 1. Architectural Philosophy: "Quiet Surface, Heavy Engine"

TIDNB is an anti-impulse, high-ticket restraint tool. It is **not** an expense tracker, a personal finance budgeting app, or a social feed. 

### 1.1 The 95/5 Rule
- **95% of intelligence runs silently under the hood:** The deterministic rules engine, cost-per-use projections, life-energy calculations, and behavioral dampeners operate quietly on-device.
- **5% is surfaced:** The UI is strictly restrained to three clean surfaces:
  1. **Surface 1: Home Screen (Single Focus View):** Hero Metric (Total Saved / Freedom Days), Active Cooling-Off Vaults, and a single tactile `+ Log an Urge` button.
  2. **Surface 2: Vault & Trends Drawer (On-Demand):** Monthly Ghost Portfolio, private impulse insights, and avoided EMI totals.
  3. **Surface 3: 15-Second Logging Modal:** Quick item entry, 2 rapid taps (usage frequency & payment mode), immediate verdict stamp.

### 1.2 Zero-Server, 100% Offline-First Mandate
- **No Remote User Database:** User financial baselines and urges remain strictly on the local device.
- **$0 Server Cost:** Zero mandatory backend infrastructure, zero telemetry databases, zero authentication servers.
- **Deterministic Local Computation:** Scoring runs locally via pure Dart functions. Never invoke remote LLMs or external microservices to evaluate an urge.
- **Zero Third-Party Trackers:** No analytics SDKs (Mixpanel, AppsFlyer, Firebase Analytics, Meta SDK) that leak financial amounts, browsing habits, or urge logs.

---

## 2. Code Organization & Layered Architecture

The application strictly follows Clean Layered Architecture with unidirectional data flow:

```
lib/
├── core/                  # Cross-cutting primitives, formatters, constants
│   └── utils/             # Pure utility functions (currency, formatting, dates)
├── app/                   # App lifecycle, routing, theme, entrypoint
│   └── theme/             # Modern brutalist dark tokens & styles
├── domain/                # Enterprise & business logic (Zero external dependencies)
│   ├── models/            # Immutable domain entities (UrgeItem, UserBaseline, GhostPortfolio)
│   └── engine/            # Pure deterministic categorization & adaptive math engine
├── data/                  # Data access & persistence implementations
│   ├── database/          # SQLite schema, migrations, connection provider
│   └── repositories/      # Concrete repository implementations (CRUD, decay, stats)
├── state/                 # State management layer (ChangeNotifier / Controllers)
│   └── tidnb_controller.dart # Unified application state controller
└── presentation/          # Declarative UI layer (Flutter widgets)
    ├── home/              # Surface 1: Hero header, active vault list, action buttons
    ├── vault_drawer/      # Surface 2: Ghost Portfolio, trends, insights
    ├── logging/           # Surface 3: 15-Second logging bottom sheet
    └── onboarding/        # 3-Number Baseline capture screen
```

### 2.1 Layer Dependency Rules
1. **Domain Layer:** Pure Dart only. **Never** import `package:flutter/material.dart` or any storage packages into `lib/domain/`. Domain models and the engine must be testable without the Flutter test harness.
2. **Data Layer:** Implements repository contracts defined in domain. Depends on SQLite (`sqflite`), shared preferences, and filesystem.
3. **State Layer:** Orchestrates data flow between repositories and domain engine. Exposes high-level commands and streams/values to UI.
4. **Presentation Layer:** Strictly declarative. UI widgets never directly access the SQLite database or execute financial formulas directly; all interactions route through `TidnbController`.

---

## 3. Dart & Flutter Coding Standards

### 3.1 Immutability & Safety
- **Every Domain Model must be immutable:** Use `final` fields, `const` constructors, and provide `copyWith()` methods for updates.
- **No Shared Mutable State:** Collections returned from repositories must be unmodifiable or defensively copied (`List.unmodifiable(...)` or `List.from(...)`).
- **Null-Safety:** Avoid using the bang operator (`!`). Always prefer pattern matching, explicit null checks (`if (val != null)`), or default fallbacks (`??`).

### 3.2 UI & Theme Guidelines
- **Modern Brutalist Palette:**
  - Obsidian Dark Background: `#0D0D0D`
  - Card / Surface Dark: `#161616`
  - Off-White Primary Text: `#F5F5F0`
  - Muted Grey Secondary Text: `#8E8E93`
  - Electric Lime (Savings / Freedom): `#CCFF00`
  - Safety Vermilion (Warning / EMI Trap): `#FF4500`
  - Steel Blue (Legit Need): `#4A90E2`
  - Caution Amber (Dust Collector): `#FFB800`
- **Zero Clutter:** No decorative gradients, pastel illustrations, floating decorative badges, or unnecessary animations.
- **Haptics:** Provide subtle tactile feedback on key milestones: tapping `+ Log an Urge`, stamping a verdict, or killing an urge in the graveyard.

### 3.3 Numeric & Currency Formatting
- **Standard Currency:** Default formatting follows Indian Rupee conventions (`₹1,50,000` via `NumberFormat.currency(locale: 'en_IN', symbol: '₹')`).
- **Precision:** Prices and incomes are treated as `double`. Always clamp negative inputs using `math.max(0.0, value)`.
- **Division-by-Zero Protection:** All rate calculations ($R_{\text{hour}}, R_{\text{day}}$, cost-per-use) must safeguard against zero or negative denominators by defaulting gracefully to `0.0`.

---

## 4. Testing & Quality Assurance Standards

### 4.1 Coverage Expectations
- **Domain Engine (`lib/domain/engine/`):** **100% test coverage.** Every rule (`EMI TRAP`, `DUST COLLECTOR`, `FANTASY SELF`, `LEGIT NEED`), late-night dampening, repeat category penalties, and behavioral decay must have deterministic unit tests.
- **Domain Models (`lib/domain/models/`):** **100% test coverage.** JSON serialization, math calculations, and state predicates must be verified.
- **Repository & State:** **>= 90% test coverage.** SQLite repository behavior, mock repository behavior, and controller notify listeners must be thoroughly tested.
- **Widget Flows:** Integration / widget tests for the 3 primary surfaces.

### 4.2 Deterministic Testing Rules
- Always inject `DateTime now` into time-sensitive methods (`TidnbEngine.evaluate`, `processBehavioralDecay`, `getRestraintStreak`). Never call un-mocked `DateTime.now()` in core business logic without an override parameter.
- Use `FakeAsync` or fixed timestamps to test vault expirations and late-night hour dampeners (10 PM – 5 AM).

---

## 5. Security, Privacy & Compliance

1. **No Network Telemetry for Financial Data:** Under no circumstance should user financial figures ($I_{\text{net}}, E_{\text{fixed}}$, urge prices) be transmitted across the network.
2. **Link Scraping Privacy:** When parsing product URLs from the Share Sheet, sanitize URL parameters (strip `utm_source`, `aff_id`, tracking tokens) before scraping OpenGraph tags.
3. **Local Encryption (Roadmap):** For encrypted exports and iCloud/Google Drive backups, encrypt user database exports with user-derived keys.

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
  1. `flutter analyze` passes with zero issues.
  2. `flutter test` passes 100%.
  3. No business logic in presentation widgets.
