# TIDNB — Feature Build Tracker
*Step-by-step implementation tracker for TIDNB features & modules.*

---

## Build Pipeline & Status

| Module | Feature / Functionality | Layer(s) | Status | Tests Passed |
| :--- | :--- | :--- | :--- | :--- |
| **Module 1** | **Urge Craving Resistance Counter** (`cravingsResistedCount`) | Domain, DB, Repo, Controller, UI | ✅ **Completed & Verified** | 28 / 28 Passed (84.15% Cov) |
| **Module 2** | **Settings & Machine Config Screen** (No Profile) | Presentation, State | ✅ **Completed & Verified** | 33 / 33 Passed (86.98% Cov) |
| **Module 3** | **In-App Manifesto & Rules FAQ Screen** | Presentation | ✅ **Completed & Verified** | 37 / 37 Passed (88.40% Cov) |
| **Module 4** | **\"Survived the Urge\" Social Brag Card Generator** | Presentation, Core Utils | ✅ **Completed & Verified** | 42 / 42 Passed (91.18% Cov) |
| **Module 5** | **Data Portability (Export JSON Backup & CSV Ledger, Import Restore)** | Data, Repo, State, UI | ✅ **Completed & Verified** | 48 / 48 Passed (92.11% Cov) |
| **Module 6** | **Monthly Ghost Portfolio PDF Slip Export** | Data, Core, Presentation | ✅ **Completed & Verified** | 61 / 61 Passed (93.84% Cov) |
| **Module 7** | **OS Home & Lock Screen Widgets** (iOS / Android) | Platform Channel, Native, Core, State | ✅ **Completed & Verified** | 66 / 66 Passed (93.49% Cov) |
| **Module 8** | **TIDNB Pro Lifetime Unlock (StoreKit / Play)** | Data, State, Presentation | ✅ **Completed & Verified** | 82 / 82 Passed (93.17% Cov) |
| **Hardening 1** | **Full 3rd-Party Re-Audit & Doc Compliance (`AUD-001`–`AUD-015`)** | Domain, Core, State, UI, Android, iOS, CI, Docs | ✅ **Completed & Verified** | 124 / 124 Passed (95.38% Cov) |
| **Hardening 2** | **Re-Audit `AUD-016`–`AUD-022` & Play Store Package Migration (`com.vineetbamania.tidnb`)** | Core, Data, State, UI, Android, iOS, Scripts, Docs | ✅ **Completed & Verified** | 130 / 130 Passed (95.63% Cov) |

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
* **Settings UI Integration:** Connected `SettingsScreen` buttons with OS share-sheet file exports and created `_ImportBackupSheet` (`[IMPORT VAULT BACKUP]`) for pasting and restoring backups.
* **Testing:** Added unit tests in `test/data/tidnb_repository_test.dart` and widget tests in `test/presentation/settings_screen_test.dart`. Total 48 / 48 tests passed with 92.11% code coverage.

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
  * *Small Widget (2x1) Snapshot:* Freedom Days (`+X.XD`), Total Saved (`₹X SAVED`), and Restraint Streak (`🔥 X-DAY STREAK`).
  * *Medium Widget (4x1) Snapshot:* Nearest active cooling vault title, verdict stamp badge (`[/// EMI TRAP ///]`), formatted price, live countdown string (`XD XH LEFT` or `UNLOCKED`), and cravings resisted counter.
  * *Lock Screen Complication Snapshot:* Compact single-line summary (`+X.X Freedom Days Won • Next unlock in XD`).
  * *Deep Link Wiring:* Maps `tidnb://log_urge` directly into the 15-second urge logger bottom sheet.
* **State Controller Integration:** Added `buildWidgetSnapshot({DateTime? now})`, `syncHomeWidget({DateTime? now})`, and reactive non-blocking background sync during `_refreshData()` in `TidnbController`.
* **Android Native Implementations:**
  * Created `res/layout/tidnb_small_widget.xml` and `res/layout/tidnb_medium_widget.xml` adhering strictly to high-contrast Neo-Brutalist design tokens.
  * Created `res/xml/tidnb_small_widget_info.xml` and `res/xml/tidnb_medium_widget_info.xml`.
  * Created `TidnbSmallWidgetProvider.kt` and `TidnbMediumWidgetProvider.kt` with click intents routing to `tidnb://home` and `tidnb://log_urge`.
  * Registered receivers and `tidnb://` deep-link filter in `android/app/src/main/AndroidManifest.xml`.
* **iOS Native Implementations:**
  * Created `ios/TidnbWidgetsExtension/TidnbWidgets.swift` featuring SwiftUI WidgetKit implementations for Small, Medium, and Accessory (Circular / Inline Complications) reading from App Group `group.com.tidnb.tidnb`.
  * Registered `CFBundleURLTypes` for `tidnb://` scheme in `ios/Runner/Info.plist`.
* **Testing & Verification:**
  * Added unit test suite `test/core/home_widget_service_test.dart` verifying data serialization, countdown formatting, and platform channel synchronization.
  * Added controller tests in `test/state/tidnb_controller_test.dart`.

### Module 8: TIDNB Pro Lifetime Unlock (StoreKit / Play)
* **Core Licensing Service:** Created `lib/core/services/pro_licensing_service.dart` with `ProLicensingService`, `ProRestoreResult`, `LocalProLicensingService` (`SharedPreferences` receipt cache with timeout safeguard + `in_app_purchase` non-consumable `tidnb_pro_lifetime` flow and offline restore message fallback), and deterministic `MockProLicensingService`.
* **State Integration:** Updated `TidnbController` to expose `isPro`, `proReceiptToken`, `activeVaultLimit` (5 for Free Pilot, 999999 for Pro Lifetime), `isVaultLimitReached`, `unlockProLifetime()`, and `restoreProPurchases()`, enforcing the 5-vault Free Pilot cap inside `logUrge()` with non-blocking widget snapshot sync.
* **Presentation Integration:**
  * `SettingsScreen`: Updated `_LicensingCard` and `_showProDialog` to reactively reflect `FREE PILOT` vs `PRO LIFETIME [ACTIVE]`, support one-tap unlock (`confirm_unlock_pro_button`), display cached receipt tokens, and restore cached/store purchases (`restore_purchases_button`).
  * `LogUrgeSheet`: Wrapped sheet content in `ListenableBuilder`, guarded `_lockIntoVault()` against `isVaultLimitReached`, and added `_buildVaultLimitView(context)` displaying `⚠️ ACTIVE VAULT LIMIT (5/5)` with inline Pro unlock (`limit_unlock_pro_button`) and deck dismiss (`limit_view_vaults_button`).

---

## Audit Hardening & Media Export Updates

* **Brag Card PNG Capture & Native Instagram/Gallery Share:**
  * Updated `lib/presentation/brag_card/brag_card_screen.dart` with real `RepaintBoundary` PNG rasterization (`pixelRatio: 3.0`), Photos/Gallery export via `Gal.putImageBytes` (`NSPhotoLibraryAddUsageDescription` / `WRITE_EXTERNAL_STORAGE` maxSdk 29), and OS Share Sheet sharing (`SharePlus.instance.share` with `XFile` image/png + copied caption).
* **OS Widgets Redesign & Deep-Link / SQLite Concurrency Fixes:**
  * Redesigned Android & iOS widgets (`2×1` Counters, `4×1` Status strip, interactive Urge Counters widget with live `+` craving counter via `TidnbWidgetsExtension.appex` AppIntents / `TidnbUrgeCounterWidgetProvider`).
  * Updated `ios/TidnbWidgetsExtension/TidnbWidgets.swift` deep links to `tidnb://log_urge?homeWidget` so `home_widget` triggers cleanly, and added `PRAGMA busy_timeout = 3000` in `TidnbUrgeCounterWidgetProvider.kt`.
* **3rd-Party Audit Log (`AUD-001`–`AUD-015` — `124 / 124` Tests, `95.38%` Global Coverage):**
  * **AUD-001–AUD-007:** Hardened multi-page Unicode PDF generation, CWE-1236 CSV sanitization, finite numeric bounds (`<= 168` hours), notification permission revocation feedback, IAP empty-receipt fast-fail & tamper-tag verification, and optional release keystore wiring.
  * **AUD-008–AUD-010:** Added iOS `PrivacyInfo.xcprivacy` across all 3 targets, synced extension `FLUTTER_BUILD_NAME`/`FLUTTER_BUILD_NUMBER`, enabled Android R8 shrinking + `proguard-rules.pro`, set `launchMode="singleTask"`, relaxed MIME prefix handling, upgraded notification importance to `IMPORTANCE_HIGH` with vibration, and guarded widget SQL increments to `status = 'active_vault'`.
  * **AUD-011–AUD-015:** Added `.isFinite` & programmatic `ArgumentError` guards in `UserBaseline`, `TidnbEngine`, `TidnbController`, and `HeroMetricHeader`; enforced `https://`-only in `ShareUrlSanitizer`; added native `TidnbShareExtension` + App Group `tidnb://share` handoff in `AppDelegate.swift` and `TidnbApp`; clarified `gal` iOS/Android permissions; enforced `>= 80%` CI coverage gate and synchronized all project docs & skills.
* **Google Play Package Migration & Follow-Up Audit (`AUD-016`–`AUD-022` — `130 / 130` Tests, `95.63%` Global Coverage, `100.00%` Domain Coverage):**
  * **Play Store Android Package Alignment (`com.vineetbamania.tidnb`):** Migrated Android Gradle `namespace` and `applicationId`, ProGuard keep rules (`com.vineetbamania.tidnb.**`), all 9 Kotlin source files, widget increment action string (`com.vineetbamania.tidnb.ACTION_INCREMENT_URGE`), and Android docs/skills to `com.vineetbamania.tidnb`, while preserving iOS bundle IDs (`com.tidnb.tidnb` / `group.com.tidnb.tidnb`) and cross-platform MethodChannels (`com.tidnb.tidnb/share_intent`, `com.tidnb.tidnb/notifications`). Hardened `android/app/build.gradle.kts` `storeFile` resolution with `rootProject.file(...)` fallback.
  * **AUD-016–AUD-022:** Added passive cold-start notification sync (`requestPermission: false`), onboarding-deferred prompting, and toggle/time rollback; modernized `ShareViewController.swift` & `AppDelegate.swift` (`extractString`, responder-chain `openURL:options:completionHandler:`, removed `synchronize()`); surfaced honest error `SnackBar`s and `_saving` recovery across `HomeScreen`, `LogUrgeSheet`, and `SettingsScreen`; tightened `parseJsonBackup` schema/timestamp/metric validation; centralized `AppMetadata`; guarded `BragCardScreen._safePrice` and aligned `TidnbMediumWidgetProvider` `#FFB000`; and hardened `verify_sanity.sh` & `coverage.sh` with `--fatal-infos`, pure-Dart/zero-`!` checks, and strict `>= 80%` failure gates.
