# iOS Release & App Store Deployment Guide

This guide details the procedure for signing, building, and deploying TIDNB to TestFlight and the iOS App Store.

---

## 1. Prerequisites

- macOS with Xcode 15+ installed.
- Active Apple Developer Account with Admin or App Manager role.
- CocoaPods (`pod --version`).
- Fastlane (recommended for automated CI deployment).

---

## 2. Code Signing & Provisioning

1. Ensure Bundle Identifier is configured (e.g., `com.tidnb.app`).
2. App IDs required in Apple Developer Portal:
   - `com.tidnb.app` (Main App)
   - `com.tidnb.app.ShareExtension` (Share Sheet Extension)
3. App Group:
   - `group.com.tidnb.app` enabled on both App IDs.
4. Download and install distribution certificates and provisioning profiles.

---

## 3. Pre-flight Verification

Run the test suite and static analysis:
```bash
flutter analyze
flutter test
```

Update CocoaPods dependencies:
```bash
cd ios
pod install --repo-update
cd ..
```

---

## 4. Building the iOS Archive & IPA

Generate the release IPA:
```bash
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
```

Or archive via Xcode:
1. Open `ios/Runner.xcworkspace` in Xcode.
2. Select target **Runner** and generic iOS device.
3. Select **Product > Archive**.
4. In the Organizer, validate and distribute to **App Store Connect / TestFlight**.

---

## 5. App Store Review Checklist

- [ ] **Privacy Nutrition Labels:** Select "Data Not Collected". All financial baselines and urges remain strictly on-device in local SQLite storage.
- [ ] **App Tracking Transparency:** Not required (no third-party ad tracking).
- [ ] **In-App Purchases:** Configure the one-time "TIDNB Pro Lifetime Unlock" non-consumable product in App Store Connect.
- [ ] **Screenshots:** Editorial, high-contrast brutalist mockups highlighting:
  - Surface 1: Clean Home Screen with Freedom Days
  - Surface 3: 15-Second Logging & Verdict Stamp
  - Surface 2: Monthly Ghost Portfolio
