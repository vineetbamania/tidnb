# Android Platform Engineering Standards

These standards govern native Android configuration, Kotlin code, Gradle build files, and platform channel interactions within TIDNB.

---

## 1. Gradle & Dependencies

- **Kotlin DSL:** All build scripts must use Kotlin DSL (`.gradle.kts`). Do not introduce Groovy syntax.
- **Dependency Strictness:** Avoid bloated Android dependencies. If a capability can be achieved via Flutter standard plugins or minimal Android framework APIs, do not add external third-party SDKs.
- **R8 / ProGuard:** Release builds must enable code shrinking (`isMinifyEnabled = true`), resource shrinking (`isShrinkResources = true`), and obfuscation. Keep rules must be explicitly declared in [`android/app/proguard-rules.pro`](file:///Users/garimabamania/Work/Apps/tidnb/android/app/proguard-rules.pro).

---

## 2. Intent & Share Handling

- **Intent Filters:** The `SEND` intent action must be filtered strictly for `text/plain` mime-types (`intent.type?.startsWith("text/plain") == true`).
- **Activity Launch Mode:** Set `android:launchMode="singleTask"` and handle `onNewIntent` gracefully so incoming shares do not spawn multiple instances of `FlutterActivity`/`FlutterEngine`.
- **Intent Parsing:** Sanitize shared strings strictly on-device (`https://` only, stripping tracking query params and extracting canonical URLs/slugs) via [`ShareUrlSanitizer`](file:///Users/garimabamania/Work/Apps/tidnb/lib/core/utils/share_url_sanitizer.dart) with zero network requests.

---

## 3. Background Processing & Alarms

- **Urge Check-In (9:30 PM default):** Scheduled via native `AlarmManager.setInexactRepeating(RTC_WAKEUP, ...)` in [`DailyCheckInScheduler.kt`](file:///Users/garimabamania/Work/Apps/tidnb/android/app/src/main/kotlin/com/tidnb/tidnb/DailyCheckInScheduler.kt) and restored across device reboots/upgrades via [`BootCompletedReceiver.kt`](file:///Users/garimabamania/Work/Apps/tidnb/android/app/src/main/kotlin/com/tidnb/tidnb/BootCompletedReceiver.kt). Using `setInexactRepeating` avoids requiring Android 12+ `SCHEDULE_EXACT_ALARM` special permission.
- **Battery Optimization:** Never keep wake locks or background services constantly active. All background receivers (`DailyCheckInReceiver`, `UrgeIncrementReceiver`, `BootCompletedReceiver`) must be ephemeral and event-driven.
- **Notification Channels:** Declare dedicated notification channels with appropriate importance:
  - Channel ID: `tidnb_daily_checkin`
  - Name: `Daily Restraint Check-In`
  - Importance: `IMPORTANCE_HIGH` (with vibration enabled via `enableVibration(true)`)

---

## 4. Privacy & Sandbox Security

- **Storage Location:** Do not write any user financial data, baseline numbers, or urge entries to external storage (`Environment.getExternalStorageDirectory()`). Note: `WRITE_EXTERNAL_STORAGE` (`android:maxSdkVersion="29"`) is declared solely for legacy Android API <= 29 gallery export of Trophy Brag Card PNGs via `gal`.
- **Backup Exclusion:** `android:allowBackup="false"`, `android:fullBackupContent="false"`, and `android:dataExtractionRules="@xml/tidnb_data_extraction_rules"` exclude `tidnb.db` and preferences from unencrypted cloud backups and device transfers.
- **Zero Telemetry Leakage:** Ensure no Crashlytics or Analytics plugins broadcast user-entered prices or item names.
