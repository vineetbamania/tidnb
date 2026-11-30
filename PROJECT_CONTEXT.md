# Project Context — Things I Did Not Buy (TIDNB)

This context document serves as the single source of truth for AI agents, developers, and automated tools working on the **TIDNB** codebase.

---

## 1. Core Vision & Philosophy
- **App Name:** Things I Did Not Buy (TIDNB)
- **Tagline:** *Quiet surface, heavy engine.*
- **Category:** Anti-impulse, high-ticket restraint tool.
- **NOT an expense tracker:** No daily grocery logs, no bank SMS scrapers, no guilt-inducing expense charts.
- **Zero-Server, Local-First:** 100% offline-first local SQLite storage (`sqflite`). Zero user data hosted on servers. Operational server cost is **$0/month**.
- **No LLM in the hot path:** The scoring and categorization engine is 100% deterministic, running pure Dart math in <1ms without latency or API tokens.

---

## 2. Information Architecture (3 Clean Surfaces)
1. **Surface 1: Home Screen (Single Focus View)**
   - Top: Hero Metric (Total Saved This Month or Freedom Days Earned, single-tap toggle).
   - Middle: Active Cooling-Off Vaults (Item name, countdown timer, verdict stamp badge).
   - Bottom: Primary tactile button (`+ Log an Urge`).
2. **Surface 2: Vault & Trends Drawer (On-Demand)**
   - Monthly Ghost Portfolio (brokerage-style statement of avoided principal and avoided EMI chains).
   - Private Impulse Insights (time-of-day distributions, category concentrations).
3. **Surface 3: 15-Second Logging Bottom Sheet**
   - Quick item name & price entry (or pre-filled via OS Share Sheet).
   - 2 fast taps: Realistic Usage Frequency (`Daily` | `Weekends` | `Rarely`) & Payment Mode (`Cash/UPI` | `EMI`).
   - Instant verdict stamp (`EMI TRAP`, `DUST COLLECTOR`, `FANTASY SELF`, `LEGIT NEED`) & automatic vault locking.

---

## 3. Technology Stack
- **Framework:** Flutter (Dart 3.x, Flutter 3.14+)
- **Architecture:** Clean Layered Architecture (`core/`, `domain/`, `data/`, `state/`, `presentation/`)
- **State Management:** Flutter `ChangeNotifier` (`TidnbController`)
- **Local Storage:** SQLite (`sqflite`), `sqflite_common_ffi` (for headless tests), `shared_preferences`
- **Design System:** Modern Brutalist Dark Theme (`#0D0D0D` Obsidian, `#CCFF00` Electric Lime, `#FF4500` Safety Vermilion, `#F5F5F0` Off-White)

---

## 4. Key Financial Formulas
- Disposable Cash Flow: $C_{\text{free}} = \max(0, I_{\text{net}} - E_{\text{fixed}})$
- Net Hourly Life-Energy Rate: $R_{\text{hour}} = I_{\text{net}} / 176$
- Daily Walk-Away Rate: $R_{\text{day}} = I_{\text{net}} / 22$
- Freedom Days: $\text{Saved Amount} / R_{\text{day}}$

---

## 5. Important Rules for Code Changes
1. **Never violate the 3-surface mandate:** Do not add complex navigation bars, social feeds, or multi-tab layouts to the home screen.
2. **Never import UI packages into `domain/`:** Keep domain models and the engine pure Dart.
3. **Always preserve 100% test pass rate:** Run `flutter test` and `flutter analyze` after every modification.
4. **Always provide test fixtures and mocks:** Do not perform live disk I/O in widget unit tests; use `MockTidnbRepository`.

---

## 6. Project Skills Reference (`skills/`)
- `skills/pr-ready/`: Prepares a pull request with full quality audits and formatted PR description.
- `skills/pr-summary/`: Extracts layer-by-layer diff and generates editorial release notes.
- `skills/pre-push-review/`: Pre-push safety check verifying zero debug leaks, zero telemetry, and passes sanity test.
- `skills/app-check/`: Fast local development health check (lint, deps, fast unit tests).
- `skills/security-privacy-check/`: Verifies zero user financial data leakage and local sandbox boundaries.
- `skills/e2e-flow/`: Simulates the 3-surface user journey and executes widget integration tests.
- `skills/release-check/`: Production deployment audit for Android AAB and iOS IPA builds.
- `skills/code-standards/`: Enforces layer boundaries, immutable models, and brutalist design tokens.
- `skills/tidnb-engine-sim/`: Mathematical simulator for the deterministic financial rules engine.
- `skills/tidnb-audit/`: High-level quality and architecture audit against TIDNB specifications.
