# iOS Platform Engineering Standards

These standards govern native iOS code, Swift practices, App Store compliance, and iOS integrations for TIDNB.

---

## 1. Swift Coding Guidelines

- **Safety & Determinism:** Avoid Swift force unwraps (`!`) and implicitly unwrapped optionals. Use `guard let` / optional chaining cleanly.
- **Memory Management:** Ensure weak references (`[weak self]`) in closures to prevent retain cycles.
- **Minimal Native Surface:** Keep native code focused purely on iOS system bridges: `TidnbShareExtension`, `TidnbWidgetsExtension` (WidgetKit), `UNUserNotificationCenter` scheduling, and `tidnb://` custom URL schemes. Plugin integration uses Flutter Swift Package Manager (`FlutterGeneratedPluginSwiftPackage`).

---

## 2. Privacy & Apple Nutrition Labels

- **Privacy Manifest (`PrivacyInfo.xcprivacy`):**
  - Declared on [`Runner/PrivacyInfo.xcprivacy`](file:///Users/garimabamania/Work/Apps/tidnb/ios/Runner/PrivacyInfo.xcprivacy), [`TidnbWidgetsExtension/PrivacyInfo.xcprivacy`](file:///Users/garimabamania/Work/Apps/tidnb/ios/TidnbWidgetsExtension/PrivacyInfo.xcprivacy), and [`TidnbShareExtension/PrivacyInfo.xcprivacy`](file:///Users/garimabamania/Work/Apps/tidnb/ios/TidnbShareExtension/PrivacyInfo.xcprivacy).
  - Declares `NSPrivacyTracking = false`, empty `NSPrivacyTrackingDomains`, empty `NSPrivacyCollectedDataTypes`, and `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1` + `1C8F.1`).
- **Photo Library Keys (`gal` PNG Export):**
  - [`Info.plist`](file:///Users/garimabamania/Work/Apps/tidnb/ios/Runner/Info.plist) declares both `NSPhotoLibraryAddUsageDescription` (used at runtime for add-only Brag Card PNG writes) and `NSPhotoLibraryUsageDescription` (required for static App Store Connect validation because the `gal` plugin binary references PhotoKit read/album symbols).
- **Zero Third-Party Ad Networks:** TIDNB does not link IDFA (`ASIdentifierManager`) and does not present the App Tracking Transparency (ATT) dialog because zero cross-app tracking occurs.

---

## 3. Storage & App Group Sharing

- **App Group Identifier:** `group.com.tidnb.tidnb`
- **Share Extension Handoff:** [`TidnbShareExtension/ShareViewController.swift`](file:///Users/garimabamania/Work/Apps/tidnb/ios/TidnbShareExtension/ShareViewController.swift) writes incoming shared URLs/text to the shared App Group container:
  ```swift
  let sharedDefaults = UserDefaults(suiteName: "group.com.tidnb.tidnb")
  sharedDefaults?.set(sharedString, forKey: "pendingSharedUrgeUrl")
  ```
- [`AppDelegate.swift`](file:///Users/garimabamania/Work/Apps/tidnb/ios/Runner/AppDelegate.swift) exposes `consumeInitialSharedText` over `com.tidnb.tidnb/share_intent`, returning and clearing `pendingSharedUrgeUrl` when `TidnbApp` launches or handles `tidnb://share`.
- **Versioning Parity:** Both `TidnbWidgetsExtension` and `TidnbShareExtension` inherit `Debug.xcconfig`/`Release.xcconfig` and bind `MARKETING_VERSION = $(FLUTTER_BUILD_NAME)` and `CURRENT_PROJECT_VERSION = $(FLUTTER_BUILD_NUMBER)`.

---

## 4. Tactile Haptics

- Respect the brutalist tactile interface philosophy via Flutter `HapticFeedback`:
  - Verdict Stamp: Medium/heavy impact feedback.
  - Kill the Urge / Craving Resisted: Impact haptic feedback.
  - Toggle Hero Metric: Light selection feedback.
