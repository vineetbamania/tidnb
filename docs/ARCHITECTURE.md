# TIDNB System Architecture & Technical Specifications

**Things I Did Not Buy (TIDNB)**  
*Quiet surface, heavy engine.*

---

## 1. System Overview

TIDNB is structured around an offline-first, local-deterministic paradigm. The application rejects centralized server architectures and remote user databases in favor of local privacy, zero latency, and \$0/month operational costs.

```mermaid
graph TD
    UI["Flutter Presentation Layer (3 Core Surfaces + Utility Views)"]
    Controller["TidnbController (State Layer)"]
    Engine["TidnbEngine (Domain Layer - Pure Dart)"]
    Repo["TidnbRepository (Data Layer)"]
    Services["Local Services (Widgets, Notifications, PDF, StoreKit/Play IAP)"]
    DB[("SQLite Database (sqflite)")]
    Prefs["SharedPreferences / App Group Container"]

    UI <-->|"Action calls & ListenableBuilder"| Controller
    Controller -->|"Evaluates urge"| Engine
    Engine -->|"EngineEvaluation (Verdict, Lock, Math)"| Controller
    Controller <-->|"CRUD, Queries, Decay, Backups"| Repo
    Controller <-->|"Widgets, Schedule, Receipt Cache"| Services
    Repo <--> DB
    Services <--> Prefs
```

---

## 2. Layer Responsibilities

### 2.1 Domain Layer (`lib/domain/`)
- Contains enterprise business rules, mathematical engine formulas, and pure immutable domain entities.
- **Zero Flutter dependencies:** Pure Dart code with `dart:math`. Fully testable via standalone Dart test runner.
- **Models:**
  - [`UserBaseline`](file:///Users/garimabamania/Work/Apps/tidnb/lib/domain/models/user_baseline.dart): Holds $I_{\text{net}}, E_{\text{fixed}}, H_{\text{free}}$, and calculates derived metrics ($C_{\text{free}}, R_{\text{hour}}, R_{\text{day}}$).
  - [`UrgeItem`](file:///Users/garimabamania/Work/Apps/tidnb/lib/domain/models/urge_item.dart): Represents an item candidate or vault item with status (`activeVault`, `killed`, `autoArchived`, `bought`), price, cooling-off countdowns, craving resistance count, and verdict metadata.
  - [`GhostPortfolio`](file:///Users/garimabamania/Work/Apps/tidnb/lib/domain/models/ghost_portfolio.dart): Monthly wealth statement aggregating unspent principal, avoided EMI commitments, and alternate-reality investment compounding.
- **Engine:**
  - [`TidnbEngine`](file:///Users/garimabamania/Work/Apps/tidnb/lib/domain/engine/tidnb_engine.dart): Pure deterministic rules evaluator producing an `EngineEvaluation`.

### 2.2 Data Layer (`lib/data/`)
- Handles persistent storage on device using SQLite (`sqflite`) via [`TidnbDatabase`](file:///Users/garimabamania/Work/Apps/tidnb/lib/data/database/tidnb_database.dart) (schema v2) and [`TidnbRepository`](file:///Users/garimabamania/Work/Apps/tidnb/lib/data/repositories/tidnb_repository.dart).
- Tables:
  - `baseline`: Stores the single `id = 1` row representing the user's financial baseline.
  - `urges`: Stores all logged urges with verdict stamps, timestamps, countdown locks, ignored check-in counts, craving resistance counts, and resolution statuses (`active_vault`, `killed`, `auto_archived`, `bought`).
  - `daily_checkins`: Daily tracking records for Restraint Streaks (`date_key`, `outcome`, `created_at`).
- Handles migrations (`v1 -> v2`), automated table creation, behavioral decay processing, and atomic JSON/CSV portability.

### 2.3 State Management Layer (`lib/state/`)
- Implemented using Flutter's native `ChangeNotifier` ([`TidnbController`](file:///Users/garimabamania/Work/Apps/tidnb/lib/state/tidnb_controller.dart)).
- Lightweight, predictable, zero third-party state library dependencies (no BloC, no Riverpod, no MobX bloat).
- Exposes observable getters:
  - `baseline`
  - `activeVaults`
  - `allUrges`
  - `savedThisMonth`
  - `freedomDaysThisMonth`
  - `ghostPortfolio`
  - `insights`
  - `isClockTampered`
  - `isPro` / `activeVaultLimit` / `isVaultLimitReached` / `proPriceLabel`
  - `dailyCheckInEnabled` / `checkInHour` / `checkInMinute`
  - `lastWidgetSnapshot`

### 2.4 Presentation Layer (`lib/presentation/`)
- Built around **Three Core Surfaces** plus focused local utility views:
  1. [`HomeScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/home/home_screen.dart): Single editorial cover view displaying Hero Metric and Active Vault list with craving resistance counters.
  2. [`VaultTrendsScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/vault_drawer/vault_trends_screen.dart): On-demand drawer housing the Monthly Ghost Portfolio, PDF slip export, private impulse insights, and Graveyard torn receipts.
  3. [`LogUrgeSheet`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/logging/log_urge_sheet.dart): Modal sheet completing urge logging and verdict generation in <=15 seconds (including OS Share Sheet pre-fill).
  4. [`OnboardingScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/onboarding/onboarding_screen.dart): One-time setup capturing the 3-Number Baseline.
  5. [`SettingsScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/settings/settings_screen.dart): Machine Config (recalibrate baseline, daily check-in time, Pro Lifetime IAP, JSON/CSV file exports & restore).
  6. [`ManifestoScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/manifesto/manifesto_screen.dart): App philosophy, formulas, and 21 Rules FAQ.
  7. [`BragCardScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/brag_card/brag_card_screen.dart): "Survived the Urge" Trophy PNG generator & native share/gallery save.

---

## 3. Database Schema

```sql
CREATE TABLE baseline (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    monthly_take_home REAL NOT NULL,
    fixed_commitments REAL NOT NULL,
    free_hours_per_week REAL NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE urges (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    price REAL NOT NULL,
    usage_frequency TEXT NOT NULL,
    payment_mode TEXT NOT NULL,
    category TEXT NOT NULL,
    verdict TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at TEXT NOT NULL,
    unlock_at TEXT NOT NULL,
    resolved_at TEXT,
    source_url TEXT,
    estimated_cost_per_use REAL,
    estimated_monthly_emi REAL,
    late_night_dampened INTEGER NOT NULL DEFAULT 0,
    repeat_penalty_applied INTEGER NOT NULL DEFAULT 0,
    ignored_checkins INTEGER NOT NULL DEFAULT 0,
    cravings_resisted_count INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX idx_urges_status ON urges(status);
CREATE INDEX idx_urges_created_at ON urges(created_at);

CREATE TABLE daily_checkins (
    date_key TEXT PRIMARY KEY,
    outcome TEXT NOT NULL,
    created_at TEXT NOT NULL
);
```

---

## 4. Performance & Resource Budgets

1. **Cold Start Time:** <= 120ms to first frame on standard devices.
2. **Deterministic Evaluation:** <= 1ms (pure in-memory CPU computation).
3. **Database Queries:** All database queries are indexed on `created_at` and `status` to ensure query execution under 5ms.
4. **Memory Footprint:** Resident memory <= 45MB during active usage.
