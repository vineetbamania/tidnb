# TIDNB — Things I Did Not Buy

> **Quiet surface, heavy engine.**  
> An anti-impulse, high-ticket restraint tool designed to stop aspirational spending without becoming a cluttered personal finance or expense-tracking app.

[![CI](https://github.com/tidnb/tidnb/actions/workflows/ci.yml/badge.svg)](https://github.com/tidnb/tidnb/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Coverage](https://img.shields.io/badge/Coverage-95.38%25-brightgreen)](scripts/coverage.sh)
[![License](https://img.shields.io/badge/License-Proprietary-black.svg)]()

---

## 1. Executive Summary & Philosophy

People rarely go broke from ₹500 everyday trinkets; they get trapped by ₹1.5L–₹3L aspirational purchases (cameras, upgraded bikes, flagship phones, gadgets on 0% EMI) that end up gathering dust because the buyer lacks the leisure hours to use them.

### What Makes TIDNB Different
- **No Daily Expense Logging:** TIDNB is **not** an expense tracker. Expense trackers induce guilt over past spending; TIDNB induces pride over restraint.
- **Freedom Days Over Budget Charts:** Every rupee saved from resisted urges is converted into **Freedom Days**—building an escape fund so users never tolerate toxic work out of EMI desperation.
- **100% Offline-First (\$0/month Server Cost):** No user database hosting, no remote servers, no authentication required for MVP, and zero recurring AI API costs.
- **The "95% Hidden Brains" Engine:** A deterministic, on-device rules engine evaluating urges in <1ms without latency or tokens.

---

## 2. Information Architecture (3 Clean Surfaces)

TIDNB adheres to a strict zero-clutter mandate, limiting the primary user loop to **Three Clean Surfaces**:

```mermaid
graph LR
    A["Surface 1: Home Screen<br/>(Hero Metric + Active Vaults)"]
    B["Surface 2: Vault & Trends Drawer<br/>(Ghost Portfolio & Insights)"]
    C["Surface 3: 15-Sec Logging Sheet<br/>(Item + 2 Taps -> Instant Verdict)"]

    A -->|"Taps Vault & Trends"| B
    A -->|"+ Log an Urge"| C
    C -->|"Locks in Vault"| A
```

1. **Surface 1: The Home Screen (Single Focus View)**
   - **Hero Metric:** One bold figure—either **Total Saved This Month** (e.g., `₹42,500`) or **Freedom Days Earned** (e.g., `+11 Days`), toggled with a single tap.
   - **Active Cooling-Off Vaults:** Vertical stack showing item name, remaining countdown timer, verdict stamp badge, and tactile craving resistance counter.
   - **Primary Action:** Single tactile `+ Log an Urge` button anchored in the bottom thumb zone.

2. **Surface 2: The "Vault & Trends" Drawer (On-Demand Only)**
   - **Monthly Ghost Portfolio:** Sleek brokerage-style wealth statement listing walked-away principal, avoided monthly EMI chains, alternate-reality investment growth (compounded at 12% p.a.), and A4 PDF slip export.
   - **Private Impulse Insights & Graveyard:** Silent pattern analysis (late-night distribution, category concentration) and shredded-receipt Graveyard trophies linking to 9:16 Brag Cards.

3. **Surface 3: The 15-Second Logging Sheet (Bottom Modal)**
   - Enter item name & price (or pre-filled strictly on-device via OS-level Share Sheet `https://` URL sanitization).
   - 2 rapid taps: Realistic Usage Frequency (`Daily` | `Weekends` | `Rarely`) & Payment Mode (`Cash/UPI` | `EMI`).
   - Instant verdict stamp with haptic confirmation (`EMI TRAP`, `DUST COLLECTOR`, `FANTASY SELF`, `LEGIT NEED`).

---

## 3. Visual Identity (Editorial Modern Brutalist)

- **Background (`TidnbColors.obsidian`):** Deep Matte Obsidian (`#0D0D0D`)
- **Card / Surface Dark (`TidnbColors.surface`):** Deep Grey (`#161616`)
- **Elevated Surface (`TidnbColors.surfaceElevated`):** Dark Grey (`#1F1F1F`)
- **Structural Border (`TidnbColors.border`):** `#2B2B2B`
- **Primary Text (`TidnbColors.offWhite`):** Crisp Off-White (`#F5F5F0`)
- **Muted Text (`TidnbColors.mutedText`):** `#9A9A92`
- **Saved Wealth / Freedom / Legit Need (`TidnbColors.electricLime`):** Electric Lime (`#CCFF00`)
- **Warning / EMI Trap / Fantasy Self (`TidnbColors.safetyVermilion`):** Safety Vermilion (`#FF4500`)
- **Hobby Mismatch / Craving Counter (`TidnbColors.amberWarning`):** Caution Amber (`#FFB000`)

---

## 4. Codebase Structure

```
tidnb/
├── docs/                      # Official documentation directory
│   ├── STANDARDS.md           # Engineering & architectural standards
│   ├── ARCHITECTURE.md        # Technical architecture & SQLite schema
│   ├── DETERMINISTIC_ENGINE.md# Mathematical formulas & verdict engine
│   ├── TESTING_STRATEGY.md    # Testing pyramid, coverage & QA
│   ├── MONETIZATION_AFFILIATES.md # India-first monetization & hooks
│   ├── AUDIT_FINDINGS.md      # 3rd-party technical & security audit log
│   ├── BUILD_TRACKER.md       # Feature delivery & verification log
│   ├── CONTRIBUTING.md        # Contributor guide & commit convention
│   ├── android/               # Android-specific docs (Standards, Share Sheet, Release)
│   └── ios/                   # iOS-specific docs (Standards, Share Extension, Release)
├── lib/
│   ├── main.dart              # Application entry point
│   ├── core/
│   │   ├── services/          # HomeWidget, Notifications, PdfSlipGenerator, ProLicensing
│   │   └── utils/             # CurrencyFormatter & HTTPS ShareUrlSanitizer
│   ├── app/                   # TidnbApp lifecycle, deep links/share routing & brutalist dark theme
│   ├── domain/                # Pure Dart business rules & entities (Zero Flutter imports)
│   │   ├── models/            # UserBaseline, UrgeItem, GhostPortfolio
│   │   └── engine/            # TidnbEngine (deterministic rules & dampeners)
│   ├── data/                  # SQLite database (TidnbDatabase) & repository implementation
│   ├── state/                 # TidnbController (ChangeNotifier state orchestrator)
│   └── presentation/          # Home, Vault Drawer, Log Sheet, Onboarding, Settings, Manifesto, Brag Card
├── test/
│   ├── app/                   # Deep link, share intent & TidnbApp widget tests
│   ├── core/                  # Core service & sanitizer unit tests
│   ├── domain/                # Unit tests for models and math engine (100% coverage)
│   ├── state/                 # Unit tests for TidnbController
│   ├── data/                  # SQLite repository tests via sqflite_common_ffi
│   ├── presentation/          # Widget tests across all screens & sheets
│   ├── helpers/               # Test fixtures (UserBaseline, UrgeItem pre-configured)
│   ├── mocks/                 # MockTidnbRepository for zero-IO testing
│   └── widget_test.dart       # End-to-end 3-surface widget integration tests
├── scripts/                   # Developer automation & verification scripts
│   ├── setup_hooks.sh         # Native git hooks installation (zero npm/Husky)
│   ├── coverage.sh            # Run tests with code coverage & threshold check
│   ├── verify_sanity.sh       # Comprehensive sanity runner (format, lint, tests)
│   └── run_tests.sh           # Test runner
├── skills/                    # Developer & AI agent workflow skills
│   ├── pr-ready/              # End-to-end PR preparation and report generator
│   ├── pr-summary/            # Layer-by-layer diff and changelog generator
│   ├── pre-push-review/       # Final pre-push quality gate & sanity auditor
│   ├── app-check/             # Rapid local development health check
│   ├── security-privacy-check/# Zero-telemetry & local sandbox privacy auditor
│   ├── e2e-flow/              # End-to-end user loop simulation runner
│   ├── release-check/         # Production deployment (.aab / .ipa) verification
│   ├── code-standards/        # Architectural layer boundary & design token linter
│   ├── tidnb-engine-sim/      # Math engine simulation skill
│   └── tidnb-audit/           # Codebase quality & standards audit skill
├── .githooks/                 # Zero-dependency native git hooks (pre-commit, commit-msg, pre-push)
├── .github/                   # CI workflow, PR template, issue templates
├── PROJECT_CONTEXT.md         # Context definition for AI agents & contributors
└── pubspec.yaml               # Flutter package configuration
```

---

## 5. Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.14+ / Dart 3.x)
- Android Studio / Xcode for native platform toolchains

### Setup & Run
```bash
# 1. Clone the repository
git clone <repo-url>
cd tidnb

# 2. Checkout develop branch
git checkout develop

# 3. Install dependencies
flutter pub get

# 4. Activate native git hooks (zero-dependency, no Node.js/Husky)
./scripts/setup_hooks.sh

# 5. Run the app
flutter run
```

---

## 6. Testing & Quality Verification

Run all unit and widget tests:
```bash
flutter test
```

Run test suite with code coverage:
```bash
./scripts/coverage.sh
```

Run complete pre-commit sanity checks:
```bash
./scripts/verify_sanity.sh
```

---

## 7. Official Documentation Links

- [Engineering Standards](docs/STANDARDS.md)
- [System Architecture](docs/ARCHITECTURE.md)
- [Deterministic Engine Formulas](docs/DETERMINISTIC_ENGINE.md)
- [Android Platform Guide](docs/android/README.md)
- [iOS Platform Guide](docs/ios/README.md)
- [Monetization & Affiliates](docs/MONETIZATION_AFFILIATES.md)
- [Contributing Guide](docs/CONTRIBUTING.md)
