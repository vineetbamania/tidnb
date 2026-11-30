---
name: pr-ready
description: Prepares a pull request for TIDNB. Runs formatting, static analysis, unit and widget tests with code coverage, validates adherence to the 3-surface zero-clutter mandate, and generates a production-ready PR title, description, and test verification report formatted according to TIDNB standards.
metadata:
  namespace: tidnb
---

# PR Ready — TIDNB Pull Request Preparation

This skill inspects your current working branch, validates code quality, executes the test suite with coverage, and formats a complete Pull Request description ready to submit.

---

## 1. When to Use
- Whenever you are finished implementing a feature, fix, or refactor and want to open a PR against `develop`.
- To generate a comprehensive, review-ready PR summary and verification report.
- To catch linting, formatting, test regression, or coverage drop issues before opening the PR.

---

## 2. PR Readiness Verification Protocol

Follow these 5 automated steps:

### Step 1: Verify Working Tree & Branch
Check that your branch is branched from `develop` and has a clean git status:
```bash
git status
git branch --show-current
```
Branch name convention:
- `feat/<feature-name>`
- `fix/<bug-name>`
- `refactor/<refactor-name>`
- `docs/<doc-name>`

### Step 2: Code Formatting
Ensure all Dart code complies with the project's formatting standard:
```bash
dart format --output=none --set-exit-if-changed .
```
If formatting changes are needed:
```bash
dart format .
```

### Step 3: Static Analysis
Ensure zero warnings, hints, or errors:
```bash
flutter analyze --fatal-infos --fatal-warnings
```

### Step 4: Unit & Widget Test Execution with Coverage
Run the full test suite and verify line coverage meets or exceeds the project threshold (>= 80%):
```bash
./scripts/coverage.sh
```

### Step 5: TIDNB Architectural Invariant Checklist
Confirm the changes satisfy TIDNB's core principles:
1. **Zero UI Clutter on Primary Surface:** Home screen retains only the Hero Metric, Active Cooling-Off Vaults, and `+ Log an Urge` button.
2. **Clean Layer Isolation:** No Flutter UI packages (`package:flutter/...`) imported into `lib/domain/`.
3. **Zero Network Leaks:** No remote logging of financial amounts, baseline figures, or urge titles.
4. **Deterministic Engine:** Math computations run on-device in <1ms.

---

## 3. PR Description Template Generator

When all steps pass, generate a PR description adhering to [`.github/pull_request_template.md`](file:///Users/garimabamania/Work/Apps/tidnb/.github/pull_request_template.md):

```markdown
## Title
feat(scope): concise imperative title (max 50 chars)

## Description
A clear and concise summary of the problem solved, architectural approach, and rationale.

## Layer Impact
- [ ] Presentation Layer (Surface 1: Home / Surface 2: Drawer / Surface 3: Log Sheet)
- [ ] Domain Layer (Models / Deterministic Engine)
- [ ] Data Layer (SQLite Database / Repositories)
- [ ] State Layer (TidnbController)
- [ ] Platform Native (Android / iOS)
- [ ] Documentation / Tooling

## Quality Verification
- [x] `dart format .` applied and verified.
- [x] `flutter analyze` passed with 0 issues.
- [x] Full test suite passed (XX/XX tests).
- [x] Code coverage maintained at >= 80% (Current: XX.X%).
- [x] Zero-server, offline-first privacy preserved (zero telemetry).

## How to Test
1. Run `./scripts/verify_sanity.sh`
2. Launch app and verify: [step-by-step user journey]
```
