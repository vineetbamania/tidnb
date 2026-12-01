# TIDNB Android Architecture & Setup

This directory contains the Android platform documentation, engineering standards, and native integration specs for **Things I Did Not Buy (TIDNB)**.

---

## 1. Technical Environment

- **Application ID / Namespace:** `com.vineetbamania.tidnb`
- **Target / Compile / Min SDK:** Configured via Flutter Gradle defaults (`flutter.compileSdkVersion`, `flutter.targetSdkVersion`, `flutter.minSdkVersion`).
- **Build System:** Gradle with Kotlin DSL (`build.gradle.kts`) and R8/ProGuard shrinking (`android/app/proguard-rules.pro`).
- **Java / Kotlin Version:** Java 17 (`VERSION_17`), Kotlin JVM 17.

---

## 2. Directory Structure

```
android/
├── app/
│   ├── build.gradle.kts           # Application-level Gradle config (signing & R8 release)
│   ├── proguard-rules.pro         # R8 / ProGuard keep rules
│   └── src/
│       └── main/
│           ├── AndroidManifest.xml # Permissions, intents, widgets, backup exclusion
│           ├── kotlin/com/vineetbamania/tidnb/ # MainActivity, widgets, check-in alarms
│           └── res/                # Layouts, XML widget metadata, data extraction rules
├── key.properties.example         # Release keystore template (real key.properties is gitignored)
├── build.gradle.kts               # Project-level Gradle configuration
├── settings.gradle.kts            # Plugin management & repositories
└── gradle.properties              # JVM args, AndroidX flags
```

---

## 3. Platform Integrations

TIDNB uses native Android framework APIs for privacy and minimal overhead:
1. **OS-Level Share Sheet Target:** Users share product links directly from Amazon, Flipkart, Myntra, or Chrome into TIDNB. See [Android Share Sheet Guide](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/SHARE_SHEET.md).
2. **Local Notifications:** Daily 9:30 PM Restraint Check-In scheduled via native `AlarmManager` (`DailyCheckInScheduler` + `DailyCheckInReceiver` + `BootCompletedReceiver`).
3. **Home Screen Widgets:** Counter (`2x1`), Status (`4x1`), and interactive Urge Counters list (`TidnbUrgeCounterWidgetProvider` + `TidnbUrgeCounterService` + unexported `UrgeIncrementReceiver`).
4. **Local Database Storage:** SQLite database file managed strictly under the application private sandbox directory (`/data/data/com.vineetbamania.tidnb/databases/tidnb.db`), excluded from cloud backups and device transfers (`@xml/tidnb_data_extraction_rules`).
5. **Haptic Feedback:** Flutter `HapticFeedback` tactile feedback aligned with the brutalist interface.

---

## 4. Key Documentation Links

- [Android Standards](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/STANDARDS.md)
- [Share Sheet Specification](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/SHARE_SHEET.md)
- [Release & Build Instructions](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/RELEASE.md)
