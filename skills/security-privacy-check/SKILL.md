---
name: security-privacy-check
description: Security, privacy, and sandboxing auditor for TIDNB. Audits the codebase to verify zero external telemetry of user financial data, ensures OS Share Sheet URL input sanitization, checks local SQLite database sandbox boundaries, and verifies Android/iOS privacy manifests.
metadata:
  namespace: tidnb
---

# Security & Privacy Auditor — TIDNB

TIDNB is built on a strict privacy promise: **zero user financial data ever leaves the local device**. This skill audits the codebase for security and privacy compliance.

---

## 1. When to Use
- Before any release or when adding new platform features (Share Sheet, URL scrapers, affiliate hooks).
- When integrating third-party packages or modifying `AndroidManifest.xml` / `Info.plist`.
- To audit outgoing network traffic and ensure local-first integrity.

---

## 2. Privacy & Security Audit Protocol

### Step 1: Audit Domain Layer for Network Leaks
Ensure the business logic has zero HTTP or socket calls:
```bash
git grep -in "http" lib/domain/ || echo "Domain is 100% offline."
git grep -in "socket" lib/domain/ || echo "No network sockets in domain."
```

### Step 2: Audit URL Sanitization in Share Sheet Inputs
When a user shares a product link from Amazon, Flipkart, or a browser:
- All tracking parameters (`utm_source`, `utm_medium`, `aff_id`, `tag`, `ref_`) must be stripped before processing.
- Only HTTPS protocols are permitted.

### Step 3: SQLite Sandbox Boundary Audit
Verify database files are written strictly to internal application sandboxes:
- Android: `/data/data/<package>/databases/tidnb.db` (never `Environment.getExternalStorageDirectory()`).
- iOS: `ApplicationSupportDirectory` or designated App Group container (`group.com.tidnb.app`).
- Confirm Android Auto Backup rules exclude unencrypted financial baselines if needed.

### Step 4: Platform Permission Audit
Review declared permissions:
- **Android (`android/app/src/main/AndroidManifest.xml`):**
  - No `READ_EXTERNAL_STORAGE` or `WRITE_EXTERNAL_STORAGE` permissions.
  - No `ACCESS_FINE_LOCATION` or contacts permissions.
- **iOS (`ios/Runner/Info.plist`):**
  - No `NSUserTrackingUsageDescription` (no IDFA tracking).
  - Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) must declare zero cross-app tracking domains.

### Step 5: Affiliate Hook Privacy Check
When displaying "Rent Before You Regret" links:
- Never append user income, baseline, or savings data to the affiliate URL.
- Outgoing URLs must contain only the generic product search or rental category link.
