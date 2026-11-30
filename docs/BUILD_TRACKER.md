# TIDNB — Feature Build Tracker
*Step-by-step implementation tracker for TIDNB features & modules.*

---

## Build Pipeline & Status

| Module | Feature / Functionality | Layer(s) | Status | Tests Passed |
| :--- | :--- | :--- | :--- | :--- |
| **Module 1** | **Urge Craving Resistance Counter** (`cravingsResistedCount`) | Domain, DB, Repo, Controller, UI | ✅ **Completed & Verified** | 28 / 28 Passed (84.15% Cov) |
| **Module 2** | **Settings & Machine Config Screen** (No Profile) | Presentation, State | ✅ **Completed & Verified** | 33 / 33 Passed (86.98% Cov) |
| **Module 3** | **In-App Manifesto & Rules FAQ Screen** | Presentation | ✅ **Completed & Verified** | 37 / 37 Passed (88.40% Cov) |
| **Module 4** | **"Survived the Urge" Social Brag Card Generator** | Presentation, Core Utils | ✅ **Completed & Verified** | 42 / 42 Passed (91.18% Cov) |
| **Module 5** | **Data Portability (Export JSON Backup & CSV Ledger, Import Restore)** | Data, Repo, State, UI | ✅ **Completed & Verified** | 48 / 48 Passed (92.11% Cov) |
| **Module 6** | **Monthly Ghost Portfolio PDF Slip Export** | Data, Core, Presentation | ✅ **Completed & Verified** | 61 / 61 Passed (93.84% Cov) |
| **Module 7** | **OS Home & Lock Screen Widgets** (iOS / Android) | Platform Channel, Native, Core, State | ✅ **Completed & Verified** | 66 / 66 Passed (93.49% Cov) |
| **Module 8** | **TIDNB Pro Lifetime Unlock (StoreKit / Play)** | Data, State, Presentation | 📋 Queued | — |

---

## Completed Modules Summary

### Module 1: Urge Craving Resistance Counter
* **Domain:** Added `cravingsResistedCount` to `UrgeItem` with `copyWith`, `toMap`, and `fromMap`.
* **Database:** SQLite schema upgraded to `version: 2` with automatic additive migration:  
  `ALTER TABLE urges ADD COLUMN cravings_resisted_count INTEGER NOT NULL DEFAULT 0`.\n* **Repository:** Added `incrementCravingCount(id)` to `TidnbRepository` and `MockTidnbRepository`.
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

### Module 3: In-App Manifesto & Rules FAQ Screen (Surface 8)
* **Philosophy Documentation:** Created `lib/presentation/manifesto/manifesto_screen.dart` establishing the core non-negotiables: "Quiet Surface, Heavy Engine", "Dopamine Replacement over Financial Shame", and "High-Ticket Restraint vs Petty Penny-Pinching".
* **Math Formulas:** Full editorial breakdown of life-energy mathematics ($R_{\text{day}}$, $R_{\text{hour}}$, $C_{\text{free}}$, and Freedom Days).
* **Verdict Stamp Reference:** Rules and cooling-off rationale for `EMI TRAP` (45-day), `DUST COLLECTOR` (30-day), `FANTASY SELF` (21-day), and `LEGIT NEED` (48-hour).
* **21 Rules of Financial Self-Defense:** Complete interactive accordion covering all 21 tactical rules across urge cooling-off locks, financial defense, and data sovereignty.
* **Support & Diagnostics:** Sanitized diagnostics generator and one-tap clipboard copy for crew support (`support@tidnb.app`).
* **Settings Integration:** Linked from `SettingsScreen` under Section 4 via `[APP MANIFESTO & 21 RULES]`.
* **Testing:** Added 4 widget tests in `test/presentation/manifesto_screen_test.dart`. Total 37 / 37 tests passed with 88.40% code coverage.

### Module 4: "Survived the Urge" Social Brag Card Generator (Surface 4)
* **Trophy Generator Screen:** Created `lib/presentation/brag_card/brag_card_screen.dart` with high-contrast torn-receipt aesthetics:
  * *Focus Mode Toggles:* Freedom Days Earned (`+X.X DAYS`) vs Life Energy Saved (`+X HOURS`).
  * *Aspect Ratio Toggles:* 9:16 Vertical Story (Instagram / WhatsApp / TikTok) vs 1:1 Square (X / LinkedIn / Feeds).
  * *Receipt Anatomy:* "THINGS I DID NOT BUY" banner, defeated item headline, central impact badge, craving resistance pulses count, verdict stamp badge (`/// AVOIDED EMI TRAP ///`), and serrated local-first receipt footer.
  * *Privacy Guard:* Generates clean brag share text without exposing private bank balances, net incomes, or account identities.
* **Graveyard Integration:** Linked every resisted urge in `VaultTrendsScreen` Graveyard of Bad Decisions directly to its personalized `BragCardScreen`.
* **Testing:** Added 5 widget tests in `test/presentation/brag_card_screen_test.dart` covering rendering, metric toggling, format switches, clipboard share actions, and Graveyard navigation. Total 42 / 42 tests passed with 91.18% code coverage.

### Module 5: Data Portability (Export JSON Backup & CSV Ledger, Import Restore)
* **Vault Backup Export:** Added `exportJsonBackup()` across `TidnbRepository`, `MockTidnbRepository`, and `TidnbController` exporting complete JSON with versioning, 3-number baseline, all urges, and clean day records.
* **Spreadsheet CSV Export:** Added `exportCsvLedger()` formatting all decisions into standard RFC 4180 CSV with escaped quotes.
* **Offline Vault Restore:** Added `importJsonBackup(jsonStr)` supporting atomic restore of baseline, urge items, and check-in dates with reactive controller refresh.
* **Settings UI Integration:** Connected `SettingsScreen` buttons with clipboard feedback and created `_ImportBackupSheet` (`[IMPORT VAULT BACKUP]`) for pasting and restoring backups.
* **Testing:** Added unit tests in `test/data/tidnb_repository_test.dart` and widget tests in `test/presentation/settings_screen_test.dart`. Total 48 / 48 tests passed with 92.11% code coverage.

### Audit Remediation (Independent 3rd-Party Findings)
* **Clock Monotonicity & Anti-Bypass Guard (§10):**
  * `TidnbEngine`: Added `isClockTampered(now, lastRecordedTimestamp)` checking against backwards clock jumps beyond a 5-minute grace period.
  * `TidnbRepository` & `MockTidnbRepository`: Added `getLatestRecordedTimestamp()` querying the latest recorded urge or clean-day entry.
  * `TidnbController`: Evaluates clock monotonicity during `initialize()` and `_refreshData()`; throws `StateError` if a tampered clock attempts to force early release on `markBought()`.
  * `VaultItemCard`: Displays `⚠️ CLOCK TAMPERED` on card and disables `BOUGHT ANYWAY` action in bottom sheet with `⚠️ CLOCK DISCREPANCY (LOCKED)`.
* **Visual PNG Trophy Capture (Surface 4):**
  * Wrapped `_BragCardPreview` with a `RepaintBoundary`.
  * Added `[ SAVE PNG ]` button rendering off-screen PNG bytes with haptic feedback and user confirmation, positioned alongside `[ SHARE STORY ↗ ]`.
* **Daily Restraint Notification Schedule (Rule 14 & Research Tracker Item 4):**
  * Added `dailyCheckInEnabled`, `checkInHour: 21`, `checkInMinute: 30` to `TidnbController`.
  * Added `04 // NOTIFICATION SCHEDULE` section to `SettingsScreen` with toggle and interactive time picker.
* **VaultItemCard Test Suite & Coverage:**
  * Added dedicated widget test suite `test/presentation/vault_item_card_test.dart` exercising all action sheet buttons, unlocked clearing, clock tampering guard, and craving pulses.
  * Coverage for `vault_item_card.dart` lifted from 52.33% to **97.83%**.

### Module 6: Monthly Ghost Portfolio PDF Slip Export
* **PDF Slip Generator Engine:** Created `lib/core/services/pdf_slip_generator.dart` generating a high-contrast Neo-Brutalist A4 transaction statement:
  * *Top Banner:* "THINGS I DID NOT BUY (TIDNB)", statement month label, and exact generation timestamp.
  * *Unspent Principal Hero Box:* Bold unspent total, Freedom Days Won, avoided monthly EMI, and 5-Year alt-reality compounded projection (12%).
  * *Defeated Impulses Ledger:* Table with date, temptation title, category, verdict stamp, and saved amount; handles empty months gracefully.
  * *Zero-Server Verification Footer:* "100% ON-DEVICE SQLITE | DETERMINISTIC ENGINE V1 | ZERO SERVER DATA".
* **State Controller Integration:** Added `generateMonthlyPdfSlip({PdfSlipGenerator? generator, DateTime? month})` to `TidnbController`.
* **UI Integration:** Added `[EXPORT PDF SLIP ➔]` button (`export_pdf_slip_button`) to `VaultTrendsScreen` in the Ghost Portfolio section, using `Printing.sharePdf(...)` to trigger native platform print/share/save sheets with haptic feedback and snackbar confirmation.
* **Testing & Verification:**
  * Added unit test suite `test/core/pdf_slip_generator_test.dart` verifying PDF document generation and `%PDF-` structure.
  * Added controller test in `test/state/tidnb_controller_test.dart`.
  * Added widget test suite `test/presentation/vault_trends_screen_test.dart` verifying button presence, interaction, and share feedback.

### Module 7: OS Home & Lock Screen Widgets (iOS / Android)
* **Data Payload & Sync Service:** Created `lib/core/services/home_widget_service.dart` with `WidgetSnapshot` and `HomeWidgetService`:
  * *Small Widget (2x2) Snapshot:* Freedom Days (`+X.XD`), Total Saved (`₹X SAVED`), and Restraint Streak (`🔥 X-DAY STREAK`).
  * *Medium Widget (4x2) Snapshot:* Nearest active cooling vault title, verdict stamp badge (`[/// EMI TRAP ///]`), formatted price, live countdown string (`XD XH LEFT` or `UNLOCKED`), and cravings resisted counter.
  * *Lock Screen Complication Snapshot:* Compact single-line summary (`+X.X Freedom Days Won • Next unlock in XD`).
  * *Deep Link Wiring:* Maps `tidnb://log_urge` directly into the 15-second urge logger bottom sheet.
* **State Controller Integration:** Added `buildWidgetSnapshot({DateTime? now})`, `syncHomeWidget({DateTime? now})`, and reactive non-blocking background sync during `_refreshData()` in `TidnbController`.
* **Android Native Implementations:**
  * Created `res/layout/tidnb_small_widget.xml` and `res/layout/tidnb_medium_widget.xml` adhering strictly to high-contrast Neo-Brutalist design tokens.
  * Created `res/xml/tidnb_small_widget_info.xml` and `res/xml/tidnb_medium_widget_info.xml`.
  * Created `TidnbSmallWidgetProvider.kt` and `TidnbMediumWidgetProvider.kt` with click intents routing to `tidnb://home` and `tidnb://log_urge`.
  * Registered receivers and `tidnb://` deep-link filter in `android/app/src/main/AndroidManifest.xml`.
* **iOS Native Implementations:**
  * Created `ios/Runner/TidnbWidgets.swift` featuring SwiftUI WidgetKit implementations for Small, Medium, and Accessory (Circular / Inline Complications) reading from App Group `group.com.tidnb.tidnb`.
  * Registered `CFBundleURLTypes` for `tidnb://` scheme in `ios/Runner/Info.plist`.
* **Testing & Verification:**
  * Added unit test suite `test/core/home_widget_service_test.dart` verifying data serialization, countdown formatting, and platform channel synchronization.
  * Added controller tests in `test/state/tidnb_controller_test.dart`.
  * Total suite now stands at **66 / 66 tests passing with 93.49% overall coverage** (threshold $\ge 80\%$).
  * Built debug APK (`flutter build apk --debug`) cleanly with 0 native errors.
