---
name: e2e-flow
description: End-to-end user journey simulation and widget integration test runner for TIDNB. Simulates the complete anti-impulse lifecycle: 3-Number Baseline Onboarding -> Surface 1 Home Screen & Hero Metric -> Surface 3 15-Second Logging & Verdict Stamp -> Surface 2 Vault & Trends Drawer (Ghost Portfolio & Insights).
metadata:
  namespace: tidnb
---

# End-to-End User Flow Simulation — TIDNB

This skill executes and verifies the complete end-to-end user journey across the **Three Clean Surfaces** in TIDNB.

---

## 1. When to Use
- Validating major UI refactors or controller state changes.
- Verifying the end-to-end user loop from initial app install to cooling-off vault unlocking and Ghost Portfolio generation.
- Running integration and widget test flows before releasing.

---

## 2. Core User Journey Invariant

TIDNB is structured into 4 sequential touchpoints:

```mermaid
journey
    title The TIDNB User Experience
    section Onboarding
      Input 3-Number Baseline (Income, Fixed, Free Hours): 5: User
    section Surface 1: Home
      View Total Saved / Toggle Freedom Days: 5: User
      View Active Cooling-Off Vault Countdowns: 5: User
    section Surface 3: Log Urge
      Tap '+ Log an Urge' (or OS Share Sheet): 5: User
      Input Name, Price, 2 Quick Taps: 5: User
      Receive Instant Verdict Stamp (Haptic confirmation): 5: Engine
    section Surface 2: Drawer
      Open Vault & Trends Drawer: 4: User
      Review Monthly Ghost Portfolio statement: 5: User
      Review Private Impulse Insights: 4: User
```

---

## 3. Running the E2E Test Suite

Execute the integration widget test:
```bash
flutter test test/widget_test.dart
```

### What `widget_test.dart` Verifies:
1. **Onboarding Screen:**
   - Displays editorial slogan: *"QUIET SURFACE. HEAVY ENGINE."*
   - Validates entering Monthly Income, Fixed Commitments, and Free Leisure Hours.
   - Transitions to Home Screen upon submission.
2. **Surface 1 (Home Screen):**
   - Renders Hero Metric header initialized with zero savings.
   - Taps `hero_metric_toggle` and verifies switch to "FREEDOM DAYS EARNED".
   - Verifies `+ Log an Urge` button presence in the bottom thumb zone.
3. **Surface 3 (15-Second Logging Sheet):**
   - Opens modal sheet via `log_urge_button`.
   - Enters item title and price.
   - Selects payment mode (`EMI`).
   - Submits urge and receives instant `EMI TRAP` verdict stamp badge.
   - Confirms verdict and verifies item appears in the Active Cooling-Off Vault stack.
4. **Surface 2 (Vault & Trends Drawer):**
   - Opens drawer via `open_vault_drawer_button`.
   - Verifies rendering of Monthly Ghost Portfolio and Private Impulse Insights.

---

## 4. Writing New E2E Tests
When adding new user journey tests:
- Use [`test/mocks/mock_tidnb_repository.dart`](file:///Users/garimabamania/Work/Apps/tidnb/test/mocks/mock_tidnb_repository.dart) to bypass live SQLite database I/O.
- Test both touch interactions and keyboard input with `tester.pumpAndSettle()`.
- Use widget keys defined in `lib/presentation/` (e.g. `log_urge_button`, `hero_metric_toggle`).
