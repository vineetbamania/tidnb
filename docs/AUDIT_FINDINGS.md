# TIDNB — 3rd-Party Technical & Security Audit Log

*Independent audit ledger tracking discovered issues, severity, affected files, and resolution status.*

---

## Summary Ledger

| ID | Severity | Area | Summary | Status |
| :--- | :--- | :--- | :--- | :--- |
| **AUD-001** | Medium | Core / PDF | `PdfSlipGenerator` uses single-page `pw.Page` (overflows past ~18 items) and non-Unicode `pw.Font.courier()` | **RESOLVED** |
| **AUD-002** | Medium | Data / Export | `TidnbRepository.exportCsvLedger` omits CSV formula-injection neutralization and leaves non-title text columns unquoted | **RESOLVED** |
| **AUD-003** | Medium | UI / Validation | UI forms (`OnboardingScreen`, `LogUrgeSheet`, `_RecalibrateBaselineSheet`), `parseJsonBackup`, and `CurrencyFormatter.formatCompact` allow `Infinity` / `freeHours > 168` | **RESOLVED** |
| **AUD-004** | Medium | State / Notifications | `TidnbController.setCheckInTime` ignores revoked OS notification permission instead of reverting switch and warning user | **RESOLVED** |
| **AUD-005** | Low | Licensing / IAP | `LocalProLicensingService._runWithPurchaseStream` stalls until 60s timeout when `purchased`/`restored` arrives with empty verification data | **RESOLVED** |
| **AUD-006** | Low | Security / Licensing | Pro unlock state relies on plaintext `SharedPreferences` boolean without requiring verified receipt token consistency or store re-validation hook | **RESOLVED** |
| **AUD-007** | Low / Release | Android Build | `android/app/build.gradle.kts` `release` build type hardcodes `signingConfigs.getByName("debug")` | **RESOLVED** |
| **AUD-008** | High | iOS / Privacy & Versioning | Missing `PrivacyInfo.xcprivacy` manifests across Runner & extensions; `TidnbWidgetsExtension` hardcodes version `1.0.0` / `1` | **RESOLVED** |
| **AUD-009** | Medium | Android / Release | `android/app/build.gradle.kts` `release` build type omits R8 code/resource shrinking and `proguard-rules.pro` | **RESOLVED** |
| **AUD-010** | Medium | Android / Native | `AndroidManifest.xml` uses `singleTop`, `MainActivity` strictly compares `text/plain`, `DailyCheckInReceiver` uses `IMPORTANCE_DEFAULT`, widget SQL lacks `status = 'active_vault'` | **RESOLVED** |
| **AUD-011** | Medium | Domain / State / UI | Non-finite (`NaN`/`Infinity`) and programmatic argument bounds missing in `TidnbEngine`, `UserBaseline`, `TidnbController`, and `HeroMetricHeader` | **RESOLVED** |
| **AUD-012** | Medium | Core / Security | `ShareUrlSanitizer` permits insecure `http://` URLs instead of enforcing `https://` only | **RESOLVED** |
| **AUD-013** | Medium | iOS / Share Extension | Missing native `TidnbShareExtension` target and App Group `tidnb://share` handoff specified by `docs/ios/SHARE_EXTENSION.md` | **RESOLVED** |
| **AUD-014** | Low | Platform / Permissions | Clarify iOS `NSPhotoLibraryUsageDescription` alongside `NSPhotoLibraryAddUsageDescription` for `gal` and Android `WRITE_EXTERNAL_STORAGE` `maxSdkVersion="29"` exception | **RESOLVED** |
| **AUD-015** | Low | CI & Docs | `.github/workflows/ci.yml` lacks `>= 80%` `lcov.info` threshold gate; documentation exhibits schema, palette, pricing, and channel-name drift | **RESOLVED** |

---

## Detailed Findings & Resolution Notes

### AUD-001 — PDF Multi-Page Pagination & Unicode Sanitization
* **Files:** `lib/core/services/pdf_slip_generator.dart`, `pubspec.yaml`, `assets/fonts/RobotoMono-{Regular,Bold}.ttf`, `test/core/pdf_slip_generator_test.dart`
* **Issue:** `pw.Page` with `pw.Spacer()` fails with layout overflow when a monthly ledger exceeds one A4 page, and `pw.Font.courier()` lacks Unicode support for user-entered titles.
* **Resolution:** Replaced `pw.Page` with `pw.MultiPage` and an explicit `footer` callback rendering `PAGE X/Y`. Bundled Apache-2.0 `RobotoMono-Regular.ttf` and `RobotoMono-Bold.ttf` offline assets in `pubspec.yaml` (with safe headless Courier fallback), added `PdfSlipGenerator.sanitizePdfText(...)`, and guarded non-finite numbers.

### AUD-002 — CSV Formula Injection (CWE-1236) & Strict Column Quoting
* **Files:** `lib/data/repositories/tidnb_repository.dart`, `test/data/tidnb_repository_test.dart`
* **Issue:** `exportCsvLedger()` quotes only `title` and does not neutralize spreadsheet formula prefixes (`=`, `+`, `-`, `@`, `\t`, `\r`) or quote other text fields.
* **Resolution:** Added `TidnbRepository.sanitizeCsvCell(String raw)` to neutralize leading formula triggers, escape internal quotes (`""`), and wrap every text column in RFC 4180 double quotes inside `exportCsvLedger()`.

### AUD-003 — Finite Numeric Validation, Weekly Hour Cap & `formatCompact` Guard
* **Files:** `lib/core/utils/currency_formatter.dart`, `lib/presentation/onboarding/onboarding_screen.dart`, `lib/presentation/logging/log_urge_sheet.dart`, `lib/presentation/settings/settings_screen.dart`, `lib/data/repositories/tidnb_repository.dart`
* **Issue:** `1e309` / `Infinity` passes `double.tryParse` checks without `.isFinite`, `_RecalibrateBaselineSheet` and `parseJsonBackup` permit `freeHoursPerWeek > 168`, and `CurrencyFormatter.formatCompact` lacks `isNaN || isInfinite` guard.
* **Resolution:** Guarded `CurrencyFormatter.formatCompact` for `isNaN || isInfinite`, added `.isFinite` checks to all UI numeric validators, and enforced `freeHoursPerWeek <= 168` in both `_RecalibrateBaselineSheet` and `TidnbRepository.parseJsonBackup()`.

### AUD-004 — Notification Time Change Permission Denial Handling
* **Files:** `lib/state/tidnb_controller.dart`, `lib/presentation/settings/settings_screen.dart`, `test/state/tidnb_controller_test.dart`
* **Issue:** Changing check-in time ignored OS permission denial.
* **Resolution:** Updated `TidnbController.setCheckInTime(...)` to return `Future<bool>`, await `_notificationService.saveAndSyncSchedule(...)`, revert `_dailyCheckInEnabled = false` on denial, and display a permission warning `SnackBar` in `SettingsScreen`.

### AUD-005 — Fast-Fail Empty IAP Verification Payloads
* **Files:** `lib/core/services/pro_licensing_service.dart`, `test/core/pro_licensing_service_test.dart`
* **Issue:** `_runWithPurchaseStream` left `completer` pending until timeout if terminal `purchased`/`restored` events arrived with empty verification payloads.
* **Resolution:** Fast-failed terminal events lacking `_hasValidVerificationData(purchase)` while clearing `pendingCompletePurchase`.

### AUD-006 — Pro Entitlement Consistency & Tamper Hardening
* **Files:** `lib/core/services/pro_licensing_service.dart`, `test/core/pro_licensing_service_test.dart`
* **Issue:** `isProUnlocked()` checked only boolean `keyProUnlocked`.
* **Resolution:** Bound `keyProUnlocked` to non-empty `keyProReceipt` and deterministic `keyProReceiptTag` (`LocalProLicensingService.computeReceiptTag`).

### AUD-007 — Android Release Keystore Configuration
* **Files:** `android/app/build.gradle.kts`, `android/key.properties.example`
* **Issue:** `buildTypes.release` unconditionally assigned `signingConfigs.getByName("debug")`.
* **Resolution:** Wired `android/app/build.gradle.kts` to load `android/key.properties` for `signingConfigs.release`, falling back to `debug` only when local keystore properties are absent.

### AUD-008 — iOS Privacy Manifests & Extension Versioning Sync
* **Files:** `ios/Runner/PrivacyInfo.xcprivacy`, `ios/TidnbWidgetsExtension/PrivacyInfo.xcprivacy`, `ios/TidnbShareExtension/PrivacyInfo.xcprivacy`, `ios/Runner.xcodeproj/project.pbxproj`
* **Issue:** No `PrivacyInfo.xcprivacy` existed for `Runner` or App Extensions despite accessing `UserDefaults` (`CA92.1` / `1C8F.1`), and `TidnbWidgetsExtension` hardcoded `MARKETING_VERSION = 1.0.0` / `CURRENT_PROJECT_VERSION = 1` without `Debug.xcconfig`/`Release.xcconfig`.
* **Resolution:** Added `PrivacyInfo.xcprivacy` (`NSPrivacyTracking = false`, empty tracking/collection arrays, `NSPrivacyAccessedAPICategoryUserDefaults`) to `Runner`, `TidnbWidgetsExtension`, and `TidnbShareExtension`, registered all three in Xcode `Resources` build phases, and bound extension build configurations to `Debug.xcconfig`/`Release.xcconfig` with `$(FLUTTER_BUILD_NAME)` and `$(FLUTTER_BUILD_NUMBER)`.

### AUD-009 — Android Release R8 Code & Resource Shrinking
* **Files:** `android/app/build.gradle.kts`, `android/app/proguard-rules.pro`
* **Issue:** `buildTypes.release` lacked `isMinifyEnabled = true`, `isShrinkResources = true`, and `proguardFiles(...)`, omitting `android/app/proguard-rules.pro`.
* **Resolution:** Created `android/app/proguard-rules.pro` preserving Flutter, `com.tidnb.tidnb.*` native widgets/receivers, `@Keep` members, and Google Play Billing classes; enabled `isMinifyEnabled = true` and `isShrinkResources = true` in `buildTypes.release`. Verified with clean `flutter build apk --release --target-platform android-arm64`.

### AUD-010 — Android Launch Mode, MIME Parsing, Notification Importance & Widget SQL Guard
* **Files:** `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/com/tidnb/tidnb/MainActivity.kt`, `android/app/src/main/kotlin/com/tidnb/tidnb/DailyCheckInReceiver.kt`, `android/app/src/main/kotlin/com/tidnb/tidnb/TidnbUrgeCounterWidgetProvider.kt`, `docs/android/STANDARDS.md`
* **Issue:** `MainActivity` used `launchMode="singleTop"` (risking duplicate task instances from external shares), checked `intent.type == "text/plain"` strictly (missing `"text/plain; charset=utf-8"`), `DailyCheckInReceiver` used `IMPORTANCE_DEFAULT` without vibration, and `TidnbUrgeCounterWidgetProvider` updated SQLite by `id` alone without filtering `status = 'active_vault'`.
* **Resolution:** Set `android:launchMode="singleTask"`, relaxed MIME check to `intent.type?.startsWith("text/plain") == true`, upgraded notification channel to `IMPORTANCE_HIGH` with `enableVibration(true)`, constrained SQLite increment to `WHERE id = ? AND status = 'active_vault'`, and aligned `docs/android/STANDARDS.md` to document `AlarmManager.setInexactRepeating`.

### AUD-011 — Non-Finite & Programmatic Bounds Validation (Domain, Controller, UI)
* **Files:** `lib/domain/models/user_baseline.dart`, `lib/domain/engine/tidnb_engine.dart`, `lib/state/tidnb_controller.dart`, `lib/presentation/home/widgets/hero_metric_header.dart`, `test/domain/{user_baseline_test,tidnb_engine_test}.dart`, `test/state/tidnb_controller_test.dart`, `test/app/app_test.dart`
* **Issue:** `TidnbEngine.evaluate` (`math.max(0.0, price)`), `UserBaseline` getters, `TidnbController.saveBaseline`/`logUrge`, and `HeroMetricHeader` lacked `.isFinite` and programmatic bounds guards.
* **Resolution:** Guarded `UserBaseline` getters and `TidnbEngine.evaluate` inputs (`safePrice`, `safeFreeHours`, `safeTakeHome`, `safeFixedCommitments`) with `.isFinite`, added `ArgumentError` validation in `TidnbController.saveBaseline` and `TidnbController.logUrge`, and guarded `HeroMetricHeader` against non-finite `freedomDays`. Added unit/widget tests maintaining 100% domain coverage.

### AUD-012 — HTTPS-Only Enforcement in `ShareUrlSanitizer`
* **Files:** `lib/core/utils/share_url_sanitizer.dart`, `test/core/share_url_sanitizer_test.dart`
* **Issue:** `ShareUrlSanitizer` accepted insecure `http://` URLs via `https?://`.
* **Resolution:** Restricted `_urlRegex` and `parseSharedText` strictly to `https://` (`parsed.scheme.toLowerCase() == 'https'`), rejecting `http://`, `ftp://`, and script schemes. Verified with unit tests.

### AUD-013 — Native iOS Share Extension (`TidnbShareExtension`) & `tidnb://share` Handoff
* **Files:** `ios/TidnbShareExtension/{ShareViewController.swift,Info.plist,TidnbShareExtension.entitlements,PrivacyInfo.xcprivacy}`, `ios/Runner/AppDelegate.swift`, `ios/Runner.xcodeproj/project.pbxproj`, `lib/app/app.dart`, `test/app/app_test.dart`
* **Issue:** iOS Share Extension (`ShareViewController`) and `tidnb://share` App Group handoff specified by `docs/ios/SHARE_EXTENSION.md` were missing.
* **Resolution:** Created and registered the `TidnbShareExtension` target (`com.tidnb.tidnb.TidnbShareExtension`) with App Group `group.com.tidnb.tidnb`, safe optional unwrapping supporting `UTType.url` and `UTType.plainText`, and `tidnb://share` redirect. Added `com.tidnb.tidnb/share_intent` (`consumeInitialSharedText`) to `AppDelegate.swift` and wired `TidnbApp` to consume pending shared payloads on `tidnb://share` and app resume. Verified with widget tests and `flutter build ios --no-codesign`.

### AUD-014 — iOS Photo Library Keys (`gal`) & Android Legacy Storage Permission Scope
* **Files:** `ios/Runner/Info.plist`, `skills/security-privacy-check/SKILL.md`, `docs/ios/STANDARDS.md`, `docs/android/STANDARDS.md`
* **Issue:** Clarify why `NSPhotoLibraryUsageDescription` coexists with `NSPhotoLibraryAddUsageDescription` for `gal` and reconcile `WRITE_EXTERNAL_STORAGE` `maxSdkVersion="29"` with `skills/security-privacy-check/SKILL.md`.
* **Resolution:** Inspected `gal-3.0.1` `GalPlugin.swift`, confirming it compiles `PHAssetCollection.fetchAssetCollections` and `.readWrite` symbols alongside `.addOnly` runtime saves (`Gal.putImageBytes` without album uses `.addOnly` on iOS 14+); refined `NSPhotoLibraryUsageDescription` wording for App Store Review clarity and updated `skills/security-privacy-check/SKILL.md` to permit `WRITE_EXTERNAL_STORAGE` scoped strictly to `android:maxSdkVersion="29"`.

### AUD-015 — CI Coverage Enforcement & Documentation Synchronization
* **Files:** `.github/workflows/ci.yml`, `README.md`, `docs/{STANDARDS,ARCHITECTURE,MONETIZATION_AFFILIATES,WIREFRAMES}.md`, `docs/android/{README,STANDARDS,SHARE_SHEET}.md`, `docs/ios/{STANDARDS,SHARE_EXTENSION,RELEASE}.md`, `skills/code-standards/SKILL.md`, `docs/AUDIT_FINDINGS.md`, `docs/BUILD_TRACKER.md`
* **Issue:** CI workflow checked existence of `coverage/lcov.info` without enforcing the `>= 80%` threshold, and docs contained stale SQLite schema names, color tokens, channel/bundle IDs, pricing/vault limits, and duplicated wireframe lines.
* **Resolution:** Added strict `awk` `>= 80.0%` coverage gate to `.github/workflows/ci.yml` and synchronized all documentation, skills, architecture tables, and wireframes with the shipped codebase.
