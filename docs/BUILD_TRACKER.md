# TIDNB — Feature Build Tracker
*Step-by-step implementation tracker for TIDNB features & modules.*

---

## Build Pipeline & Status

| Module | Feature / Functionality | Layer(s) | Status | Tests Passed |
| :--- | :--- | :--- | :--- | :--- |
| **Module 1** | **Urge Craving Resistance Counter** (`cravingsResistedCount`) | Domain, DB, Repo, Controller, UI | ✅ **Completed & Verified** | 28 / 28 Passed (84.15% Cov) |
| **Module 2** | **Settings & Machine Config Screen** (No Profile) | Presentation, State | ⏳ **Ready to Build** | — |
| **Module 3** | **In-App Manifesto & Rules FAQ Screen** | Presentation | 📋 Queued | — |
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
