# TIDNB System Architecture & Technical Specifications

**Things I Did Not Buy (TIDNB)**  
*Quiet surface, heavy engine.*

---

## 1. System Overview

TIDNB is structured around an offline-first, local-deterministic paradigm. The application rejects centralized server architectures and remote user databases in favor of local privacy, zero latency, and $0/month operational costs.

```mermaid
graph TD
    UI["Flutter Presentation Layer (3 Surfaces)"]
    Controller["TidnbController (State Layer)"]
    Engine["TidnbEngine (Domain Layer - Pure Dart)"]
    Repo["TidnbRepository (Data Layer)"]
    DB[("SQLite Database (sqflite)")]
    Prefs["SharedPreferences (Metadata)"]

    UI <-->|"Action calls & ListenableBuilder"| Controller
    Controller -->|"Evaluates urge"| Engine
    Engine -->|"EngineEvaluation (Verdict, Lock, Math)"| Controller
    Controller <-->|"CRUD, Queries, Decay"| Repo
    Repo <--> DB
    Repo <--> Prefs
```

---

## 2. Layer Responsibilities

### 2.1 Domain Layer (`lib/domain/`)
- Contains enterprise business rules, mathematical engine formulas, and pure immutable domain entities.
- **Zero Flutter dependencies:** Pure Dart code with `dart:math`. Fully testable via standalone Dart test runner.
- **Models:**
  - `UserBaseline`: Holds $I_{\text{net}}, E_{\text{fixed}}, H_{\text{free}}$, and calculates derived metrics ($C_{\text{free}}, R_{\text{hour}}, R_{\text{day}}$).
  - `UrgeItem`: Represents an item candidate or vault item with status, price, cooling-off countdowns, and verdict metadata.
  - `GhostPortfolio`: Monthly wealth statement aggregating unspent principal, avoided EMI commitments, and alternate reality investment compounding.
- **Engine:**
  - `TidnbEngine`: Pure deterministic rules evaluator producing an `EngineEvaluation`.

### 2.2 Data Layer (`lib/data/`)
- Handles persistent storage on device using SQLite (`sqflite`).
- Tables:
  - `user_baseline`: Stores the single row representing the user's financial profile.
  - `urges`: Stores all logged urges with verdict stamps, timestamps, countdown locks, check-in counts, and resolution statuses (`activeVault`, `killedUrge`, `survivedDecay`, `boughtAnyway`).
  - `clean_days`: Daily tracking records for Restraint Streaks.
- Handles migrations, automated table creation, and seed defaults.

### 2.3 State Management Layer (`lib/state/`)
- Implemented using Flutter's native `ChangeNotifier` (`TidnbController`).
- Lightweight, predictable, zero third-party state library dependencies (no BloC, no Riverpod, no MobX bloat).
- Exposes observable getters:
  - `baseline`
  - `activeVaults`
  - `allUrges`
  - `totalSavedThisMonth`
  - `freedomDaysThisMonth`
  - `restraintStreak`
  - `ghostPortfolio`

### 2.4 Presentation Layer (`lib/presentation/`)
- Strictly restrained to **Three Clean Surfaces**:
  1. `HomeScreen`: Single editorial cover view displaying Hero Metric and Active Vault list.
  2. `VaultTrendsScreen`: On-demand drawer housing the Monthly Ghost Portfolio and private impulse insights.
  3. `LogUrgeSheet`: Modal sheet completing urge logging and verdict generation in <=15 seconds.
  4. `OnboardingScreen`: One-time setup capturing the 3-Number Baseline.

---

## 3. Database Schema

```sql
CREATE TABLE user_baseline (
    id INTEGER PRIMARY KEY,
    monthly_take_home REAL NOT NULL,
    fixed_commitments REAL NOT NULL,
    free_hours_per_week REAL NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE urges (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    price REAL NOT NULL,
    category TEXT NOT NULL,
    usage_frequency TEXT NOT NULL,
    payment_mode TEXT NOT NULL,
    verdict TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at TEXT NOT NULL,
    unlock_at TEXT NOT NULL,
    resolved_at TEXT,
    cost_per_use REAL NOT NULL,
    monthly_emi REAL,
    rationale TEXT NOT NULL,
    ignored_checkins INTEGER NOT NULL DEFAULT 0,
    product_url TEXT
);

CREATE TABLE clean_days (
    day_key TEXT PRIMARY KEY,
    recorded_at TEXT NOT NULL
);
```

---

## 4. Performance & Resource Budgets

1. **Cold Start Time:** <= 120ms to first frame on standard devices.
2. **Deterministic Evaluation:** <= 1ms (pure in-memory CPU computation).
3. **Database Queries:** All database queries are indexed on `created_at` and `status` to ensure query execution under 5ms.
4. **Memory Footprint:** Resident memory <= 45MB during active usage.
