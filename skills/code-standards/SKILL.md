---
name: code-standards
description: Enforces TIDNB clean architecture layer boundaries, coding conventions, immutable domain models, zero-UI domain logic, brutalist dark theme design tokens, and deterministic offline engine requirements. Use whenever adding new code, refactoring modules, or performing a code review.
metadata:
  namespace: tidnb
---

# Code Standards & Architecture Linter — TIDNB

This skill enforces TIDNB's engineering principles and layered boundaries across the codebase.

---

## 1. When to Use
- When writing new features or refactoring existing files.
- During peer code review to verify layer isolation and design token usage.
- Before committing code to ensure standards compliance.

---

## 2. Layer Isolation Rules

```
lib/
├── core/             --> Cross-cutting local services (PDF, widgets, IAP, notifications) & pure utils
├── domain/           --> Pure Dart only! Zero Flutter imports allowed.
├── data/             --> SQLite (TidnbDatabase), repositories, persistence
├── state/            --> TidnbController (ChangeNotifier orchestrator)
└── presentation/     --> Declarative Flutter widgets (Home, Vault Drawer, Log Sheet, Onboarding, Settings, Manifesto, Brag Card)
```

### Invariants:
1. **Domain Layer Purity:**
   `lib/domain/` must NEVER import `package:flutter/...`.
   Verify with:
   ```bash
   git grep "package:flutter/" lib/domain/ || echo "Domain layer is pure Dart."
   ```
2. **Immutable Models:**
   All classes in `lib/domain/models/` must:
   - Use `final` for all fields.
   - Declare `const` constructors.
   - Provide `copyWith()` for partial updates.
3. **No Direct Database Queries from UI:**
   Presentation widgets must NEVER query `TidnbDatabase` or `TidnbRepository` directly; all queries and mutations must route through `TidnbController`.
4. **Deterministic Math:**
   Math formulas must be pure functions with zero network dependencies. Always protect against division-by-zero and non-finite inputs using `.isFinite` and `math.max(0.0, ...)`.

---

## 3. Design Tokens & Visual Standards

TIDNB follows an editorial, modern brutalist aesthetic defined in [`TidnbColors`](file:///Users/garimabamania/Work/Apps/tidnb/lib/app/theme/tidnb_theme.dart):
- **Obsidian Background:** `TidnbColors.obsidian` (`#0D0D0D`)
- **Card / Surface Dark:** `TidnbColors.surface` (`#161616`)
- **Elevated Surface:** `TidnbColors.surfaceElevated` (`#1F1F1F`)
- **Border:** `TidnbColors.border` (`#2B2B2B`)
- **Primary Text:** `TidnbColors.offWhite` (`#F5F5F0`)
- **Muted Secondary Text:** `TidnbColors.mutedText` (`#9A9A92`)
- **Electric Lime (Savings / Freedom / Legit Need):** `TidnbColors.electricLime` (`#CCFF00`)
- **Safety Vermilion (Warning / EMI Trap / Fantasy Self):** `TidnbColors.safetyVermilion` (`#FF4500`)
- **Amber Warning (Dust Collector / Cravings):** `TidnbColors.amberWarning` (`#FFB000`)

### Typography:
- Large numbers and prices: Heavy condensed grotesk (`ThemeData.textTheme`).
- Countdowns, cost-per-use, and math: Monospace numerals (`TidnbTheme.monoStyle` with `tabularFigures`).
- No decorative pastel gradients, floating badges, or rounded pill tabs.

---

## 4. Automated Standards Audit

Run the static analyzer:
```bash
flutter analyze --fatal-infos --fatal-warnings
```
All linter rules defined in [`analysis_options.yaml`](file:///Users/garimabamania/Work/Apps/tidnb/analysis_options.yaml) are enforced.
