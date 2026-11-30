# TIDNB — Feature Build Tracker
*Step-by-step implementation tracker for TIDNB features & modules.*

---

## Build Pipeline & Status

| Module | Feature / Functionality | Layer(s) | Status | Tests Passed |
| :--- | :--- | :--- | :--- | :--- |
| **Module 1** | **Urge Craving Resistance Counter** (`cravingsResistedCount`) | Domain, DB, Repo, Controller, UI | ✅ **Completed & Verified** | 28 / 28 Passed (84.15% Cov) |
| **Module 2** | **Settings & Machine Config Screen** (No Profile) | Presentation, State | ✅ **Completed & Verified** | 33 / 33 Passed (86.98% Cov) |
| **Module 3** | **In-App Manifesto & Rules FAQ Screen** | Presentation | ⏳ **Ready to Build** | — |
| **Module 4** | **"Survived the Urge" Social Brag Card Generator** | Presentation, Core Utils | 📋 Queued | — |
| **Module 5** | **Data Portability (Export JSON Backup & CSV)** | Data, Core Utils, State | 📋 Queued | — |
| **Module 6** | **Monthly Ghost Portfolio PDF Slip Export** | Data, Core, Presentation | 📋 Queued | — |
| **Module 7** | **OS Home & Lock Screen Widgets** (iOS / Android) | Platform Channel, Native | 📋 Queued | — |
| **Module 8** | **TIDNB Pro Lifetime Unlock (StoreKit / Play)** | Data, State, Presentation | 📋 Queued | — |

---

## Completed Modules Summary

### Module 1: Urge Craving Resistance Counter
* **Domain:** Added `cravingsResistedCount` to `UrgeItem` with `copyWith`, `toMap`, and `fromMap`.
* **Database:** SQLite schema upgraded to `version: 2` with automatic additive migration:  
  `ALTER TABLE urges ADD COLUMN cravings_resisted_count INTEGER NOT NULL DEFAULT 0`.
* **Repository:** Added `incrementCravingCount(id)` to `TidnbRepository` and `MockTidnbRepository`.
* **Controller:** Added `incrementCraving(id)` to `TidnbController` with reactive `_refreshData()` & `notifyListeners()`.
* **UI:** Added tactile `[⚡ RESISTED x +]` button with `HapticFeedback.lightImpact()` to `VaultItemCard`. Also surfaced resisted count in the vault action bottom sheet.
* **Testing:** All 28 unit, domain, repository, controller, and widget integration tests passed.

### Module 2: Settings & Machine Config Screen (Replacing Profile)
* **Architecture:** Formally established that no profile page is required in an offline-first app; Settings acts as the device's "Machine Configuration".
* **UI Surface:** Created `lib/presentation/settings/settings_screen.dart` with 5 Neo-Brutalist sections:
  1. *Financial Engine Baseline:* Real-time live inspection of the 3-Number baseline ($I_{net}$, $E_{fixed}$, $H_{free}$) and derived life-energy metrics ($C_{free}$, $R_{hour}$, $R_{day}$). Includes interactive modal sheet to recalibrate baseline numbers with reactive updates.
  2. *Membership & Licensing:* Free pilot status badge, Lifetime Pro unlock trigger, and StoreKit / Google Play receipt restore.
  3. *Data Sovereignty:* Offline vault JSON and CSV backup triggers.
  4. *Philosophy & Privacy:* Zero-cloud privacy promise dialog detailing offline SQLite guarantee.
  5. *System Specifications:* Versioning (1.0.0 Build 1), deterministic engine v1, and SQLite schema v2.
* **Navigation:** Added Settings gear icon (`⚙`) to `HomeScreen` AppBar.
* **Testing:** Added 5 comprehensive widget tests in `test/presentation/settings_screen_test.dart` covering UI rendering, baseline recalibration, privacy dialogs, licensing triggers, and navigation flow. 33 / 33 tests passed with 86.98% coverage.
