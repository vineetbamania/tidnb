# iOS Platform Engineering Standards

These standards govern native iOS code, Swift practices, App Store compliance, and iOS integrations for TIDNB.

---

## 1. Swift Coding Guidelines

- **Strict Concurrency & Safety:** Prefer Swift async/await over raw GCD completion handlers where native Swift code is added.
- **Memory Management:** Ensure weak references (`[weak self]`) in closures to prevent retain cycles.
- **Minimal Native Surface:** Keep native code focused purely on iOS system bridges: Share Extension, haptics, and custom URL schemes.

---

## 2. Privacy & Apple Nutrition Labels

- **Privacy Manifest (`PrivacyInfo.xcprivacy`):**
  - Apple mandates declaring API usage reasons (e.g., UserDefaults, system boot time, disk space).
  - Declare `NSPrivacyAccessedAPICategoryUserDefaults` with standard app functionality reasons.
  - Tracking Domains: TIDNB does not track across apps. Declare zero tracking domains.
- **Zero Third-Party Ad Networks:** TIDNB does not link IDFA (`ASIdentifierManager`) and does not present the App Tracking Transparency (ATT) dialog because zero cross-app tracking occurs.

---

## 3. Storage & App Group Sharing

- **App Group Identifier:** `group.com.tidnb.app`
- When the native Share Extension is active, write shared URLs to the App Group's shared container:
  ```swift
  let sharedDefaults = UserDefaults(suiteName: "group.com.tidnb.app")
  sharedDefaults?.set(sharedURLString, forKey: "pendingSharedUrgeUrl")
  ```
- The main Flutter application reads this key upon launch and clears it.

---

## 4. Tactile Haptics

- Respect the brutalist tactile interface philosophy:
  - Verdict Stamp: Heavy impact feedback.
  - Kill the Urge (Trophy): Double heavy vibration.
  - Toggle Hero Metric: Light selection feedback (`UISelectionFeedbackGenerator`).
