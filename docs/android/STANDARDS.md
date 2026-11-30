# Android Platform Engineering Standards

These standards govern native Android configuration, Kotlin code, Gradle build files, and platform channel interactions within TIDNB.

---

## 1. Gradle & Dependencies

- **Kotlin DSL:** All build scripts must use Kotlin DSL (`.gradle.kts`). Do not introduce Groovy syntax.
- **Dependency Strictness:** Avoid bloated Android dependencies. If a capability can be achieved via Flutter standard plugins or minimal Android framework APIs, do not add external third-party SDKs.
- **R8 / ProGuard:** Release builds must enable code shrinking, resource shrinking, and obfuscation. Keep rules must be explicitly declared in `android/app/proguard-rules.pro`.

---

## 2. Intent & Share Handling

- **Intent Filters:** The `SEND` intent action must be filtered strictly for text/plain mime-types (`text/plain`).
- **Activity Launch Mode:** Set `android:launchMode="singleTask"` or handle `onNewIntent` gracefully so incoming shares do not spawn multiple instances of FlutterEngine.
- **Intent Parsing:** Sanitize shared strings. Android share intents often include extra promotional strings (e.g., *"Take a look at this product: https://..."*). Extract the canonical URL using a strict regex before passing to Flutter.

---

## 3. Background Processing & Alarms

- **Urge Check-In (9:30 PM):** Use `flutter_local_notifications` backed by Android `AlarmManager` with `setExactAndAllowWhileIdle` or `WorkManager`.
- **Battery Optimization:** Never keep wake locks or background services constantly active. All background tasks must be ephemeral and event-driven.
- **Notification Channels:** Declare dedicated notification channels with appropriate importance:
  - Channel ID: `tidnb_daily_checkin`
  - Name: `Daily Restraint Check-In`
  - Importance: `IMPORTANCE_HIGH` (with vibration enabled)

---

## 4. Privacy & Sandbox Security

- **Storage Location:** Do not write any user financial data, baseline numbers, or urge entries to external storage (`Environment.getExternalStorageDirectory()`).
- **Backup Exclusion:** Sensitive SQLite files containing financial baselines should be backed up only if explicitly configured via Android Auto Backup rules (`android:fullBackupContent`).
- **Zero Telemetry Leakage:** Ensure no Crashlytics or Analytics plugins broadcast user-entered prices or item names.
