# TIDNB Android Architecture & Setup

This directory contains the Android platform documentation, engineering standards, and native integration specs for **Things I Did Not Buy (TIDNB)**.

---

## 1. Technical Environment

- **Target SDK:** API 34 (Android 14) / API 35 (Android 15 ready)
- **Minimum SDK:** API 26 (Android 8.0 Oreo) — ensures modern notification channels, secure hardware-backed keystore, and SQLite support.
- **Build System:** Gradle with Kotlin DSL (`build.gradle.kts`)
- **Android Gradle Plugin (AGP):** Compatible with modern Flutter 3.x toolchains.
- **Java / Kotlin Version:** Java 17, Kotlin 1.9+.

---

## 2. Directory Structure

```
android/
├── app/
│   ├── build.gradle.kts       # Application-level Gradle configuration
│   └── src/
│       ├── main/
│       │   ├── AndroidManifest.xml # Permissions, intents, share targets
│       │   ├── kotlin/             # Custom platform channel implementations
│       │   └── res/                # Drawers, launcher icons, splash assets
├── build.gradle.kts           # Project-level Gradle configuration
├── settings.gradle.kts        # Plugin management & repositories
└── gradle.properties          # JVM args, AndroidX flags
```

---

## 3. Platform Integrations

TIDNB requires several key platform-level integrations on Android:
1. **OS-Level Share Sheet Target:** Users share product links directly from Amazon, Flipkart, Myntra, or Chrome into TIDNB. See [Android Share Sheet Guide](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/SHARE_SHEET.md).
2. **Local Notifications:** Daily 9:30 PM Urge Check-In notification scheduled via native AlarmManager / WorkManager.
3. **Local Database Storage:** SQLite database file managed securely under the application private sandbox directory (`/data/data/com.example.tidnb/databases/tidnb.db`).
4. **Haptic Feedback:** Native vibration motor calls (`VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK)`) matching the brutalist tactile interface.

---

## 4. Key Documentation Links

- [Android Standards](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/STANDARDS.md)
- [Share Sheet Specification](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/SHARE_SHEET.md)
- [Release & Build Instructions](file:///Users/garimabamania/Work/Apps/tidnb/docs/android/RELEASE.md)
