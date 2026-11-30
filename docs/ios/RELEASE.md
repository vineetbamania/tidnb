# iOS Release & App Store Deployment Guide

This guide details the procedure for signing, building, and deploying TIDNB to TestFlight and the iOS App Store.

---

## 1. Prerequisites

- macOS with Xcode 16+ installed.
- Active Apple Developer Account with Admin or App Manager role.
- Flutter Swift Package Manager enabled (default; no `Podfile` / CocoaPods workspace setup required).

---

## 2. Code Signing & Provisioning

1. Bundle Identifiers:
   - `com.tidnb.tidnb` (Main App — `Runner`)
   - `com.tidnb.tidnb.TidnbWidgets` (WidgetKit Extension — `TidnbWidgetsExtension`)
   - `com.tidnb.tidnb.TidnbShareExtension` (Share Sheet Extension — `TidnbShareExtension`)
2. App Group:
   - `group.com.tidnb.tidnb` enabled on all three App IDs and entitlements files.
3. All three targets automatically synchronize `MARKETING_VERSION` (`$(FLUTTER_BUILD_NAME)`) and `CURRENT_PROJECT_VERSION` (`$(FLUTTER_BUILD_NUMBER)`) and embed `PrivacyInfo.xcprivacy`.
4. Download and install distribution certificates and provisioning profiles in Xcode.

---

## 3. Pre-flight Verification

Run the full sanity suite:
```bash
./scripts/verify_sanity.sh
```

Verify headless iOS compilation cleanly:
```bash
flutter build ios --no-codesign
```

---

## 4. Building the iOS Archive & IPA

Generate the release IPA:
```bash
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
```

Or archive via Xcode:
1. Open `ios/Runner.xcodeproj` in Xcode.
2. Select target **Runner** and **Any iOS Device (arm64)**.
3. Select **Product > Archive**.
4. In the Organizer, validate and distribute to **App Store Connect / TestFlight**.

---

## 5. App Store Review Checklist

- [ ] **Privacy Nutrition Labels:** Select "Data Not Collected". Verify `PrivacyInfo.xcprivacy` is included in `Runner`, `TidnbWidgetsExtension`, and `TidnbShareExtension`.
- [ ] **App Tracking Transparency:** Not required (no third-party ad tracking).
- [ ] **In-App Purchases:** Configure the non-consumable `tidnb_pro_lifetime` product in App Store Connect.
- [ ] **Screenshots:** Editorial, high-contrast brutalist mockups highlighting:
  - Surface 1: Clean Home Screen with Freedom Days
  - Surface 3: 15-Second Logging & Verdict Stamp
  - Surface 2: Monthly Ghost Portfolio
