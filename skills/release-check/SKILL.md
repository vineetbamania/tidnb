---
name: release-check
description: Production release and deployment readiness auditor for TIDNB. Audits version numbering, ProGuard / R8 code shrinking rules, Android Keystore configuration, iOS App Group identifiers, CocoaPods integrity, and Google Play / Apple App Store privacy declarations before building .aab and .ipa binaries.
metadata:
  namespace: tidnb
---

# Release Check — TIDNB Production Deployment Audit

This skill validates build readiness before compiling production Android App Bundles (`.aab`) and iOS IPAs (`.ipa`).

---

## 1. When to Use
- Preparing a production release or beta distribution build for TestFlight / Google Play Internal Testing.
- Ensuring release signing configurations and ProGuard rules are intact.
- Verifying version increments and privacy declarations.

---

## 2. Release Readiness Checklist

### Step 1: Version Number Verification
Check `pubspec.yaml`:
- `version: X.Y.Z+BUILD_NUMBER`
- Ensure build number is strictly greater than the previous store release.

### Step 2: Quality Gates
Ensure sanity runner passes with 100% test pass rate and clean linter:
```bash
./scripts/verify_sanity.sh
```

### Step 3: Android Release Audit
Check the following items in `android/`:
1. `android/key.properties` exists (or environment variables are configured for CI/CD signing).
2. `isMinifyEnabled = true` and `isShrinkResources = true` in `android/app/build.gradle.kts`.
3. ProGuard rules preserve SQLite reflection and Flutter runtime classes.
4. Test compile release bundle:
   ```bash
   flutter build appbundle --release --dry-run
   ```

### Step 4: iOS Release Audit
Check the following items in `ios/`:
1. CocoaPods dependencies are updated:
   ```bash
   cd ios && pod install --repo-update && cd ..
   ```
2. App Group identifier `group.com.tidnb.app` is enabled for both Runner and ShareExtension targets.
3. Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) is present.
4. Test compile release archive:
   ```bash
   flutter build ipa --release --no-codesign
   ```

### Step 5: Store Listing & Privacy Declaration
- **Data Safety (Google Play & Apple Nutrition):** Confirm "No Data Collected" is checked.
- **Financial Category:** Declared as self-improvement / utility, not a regulated banking or lending app.
- **Pay-Out-Of-Savings IAP:** In-App Purchase product ID for "TIDNB Pro Lifetime Unlock" is active in store consoles.
