---
name: app-check
description: Fast local development health check for TIDNB. Audits Flutter dependencies, checks for obsolete packages, verifies zero compilation errors or lint warnings, and runs the fast unit test suite without full coverage instrumentation. Use for quick feedback during active development.
metadata:
  namespace: tidnb
---

# App Check — Rapid Local Health Check

This skill provides a fast, lightweight diagnostic check for developers while writing code in TIDNB.

---

## 1. When to Use
- After pulling the latest changes from `develop`.
- During active coding to quickly verify that recent edits compile and pass all tests without waiting for full coverage instrumentation.
- When troubleshooting dependency conflicts or Dart analyzer issues.

---

## 2. Fast Diagnostic Workflow

Run these 3 rapid checks:

### 1. Dependency Integrity Check
```bash
flutter pub get
```
Verify all packages in `pubspec.yaml` resolve cleanly without version pinning errors.

### 2. Rapid Lint & Type Analysis
```bash
flutter analyze
```
Zero warnings or info-level issues allowed.

### 3. Fast Unit Test Runner
Run unit and domain tests quickly:
```bash
flutter test test/domain/ test/state/
```
These tests validate the mathematical engine and state controller in under 2 seconds.

---

## 3. Quick Remediation Commands

- **Formatting issues:** `dart format .`
- **Stale build cache:** `flutter clean && flutter pub get`
- **Lint auto-fixes:** Check suggestions in `analysis_options.yaml`
