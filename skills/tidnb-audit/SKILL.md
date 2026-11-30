---
name: tidnb-audit
description: Audit the TIDNB codebase against core architectural standards, the 3-surface UX mandate, zero-server privacy, brutalist design tokens, and deterministic offline engine integrity.
metadata:
  namespace: tidnb
---

# TIDNB Architectural & Quality Audit

Use this skill to audit the TIDNB codebase before any major release or PR merge.

## 1. The Audit Checklist

### 1.1 "Quiet Surface, Heavy Engine" (Zero-Clutter Mandate)
- [ ] Primary screen (Surface 1) contains **only 3 core elements**:
  1. Top Hero Metric (Total Saved or Freedom Days).
  2. Active Cooling-Off Vault vertical stack.
  3. Bottom Primary Tactile Button (`+ Log an Urge`).
- [ ] No social feeds, expense trackers, banner ads, or multi-tab clutter on the primary surface.
- [ ] Surface 2 (Vault & Trends Drawer) is accessible on-demand only.
- [ ] Surface 3 (15-Second Logging Modal) is dismissible and fast.

### 1.2 Zero-Server Offline-First Privacy
- [ ] No remote user databases. All tables exist exclusively in local SQLite.
- [ ] Zero third-party ad networks or tracking SDKs.
- [ ] Product URLs extracted via Share Sheet are sanitized of all UTM / tracking tokens.

### 1.3 Clean Layer Boundaries
- [ ] `lib/domain/` has **zero** Flutter UI imports (`package:flutter/...`).
- [ ] Presentation widgets do not query SQLite directly. All state queries go through `TidnbController`.
- [ ] Models in `lib/domain/models/` are immutable (`final` fields, `const` constructors).

### 1.4 Code Coverage & Quality
- [ ] `flutter analyze` reports 0 issues.
- [ ] `flutter test` passes 100%.
- [ ] `./scripts/coverage.sh` confirms overall coverage $\ge 80\%$.

## 2. Running the Audit

```bash
# Run the automated verification script
./scripts/verify_sanity.sh
```
