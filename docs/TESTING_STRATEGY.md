# TIDNB Testing & Quality Assurance Strategy

## 1. Testing Pyramid

```
        / \
       /   \     Integration / E2E Tests (Key user journeys)
      / ---- \
     / Widget \   Widget & Presentation Tests (Surfaces 1, 2, 3)
    / -------- \
   / Unit Tests \ Domain Engine (100%), Models (100%), State (>=90%)
  /--------------\
```

---

## 2. Unit Testing Strategy

### 2.1 Deterministic Engine (`test/domain/tidnb_engine_test.dart`)
- **Coverage Goal: 100%**
- Must test every branch in `TidnbEngine`:
  - `EMI TRAP` trigger via 45% total obligations rule.
  - `EMI TRAP` trigger via 25% free cash flow rule.
  - `DUST COLLECTOR` trigger via 15% price cost-per-use threshold.
  - `FANTASY SELF` trigger via 80 work-hours + repeat aspirational count.
  - `LEGIT NEED` trigger for daily tools.
  - Late-night dampener (+48 hours when hour in `[22, 23, 0, 1, 2, 3, 4]`).
  - Repeat category penalty (doubled lock time on 3+ occurrences).
  - Dynamic income scaling locks (72h, 14d, 45d).
  - Behavioral decay evaluation (`shouldAutoArchive`).

### 2.2 Domain Models (`test/domain/`)
- `UserBaseline`: Math calculations for $C_{\text{free}}, R_{\text{hour}}, R_{\text{day}}$, freedom days, serialization/deserialization.
- `UrgeItem`: Serialization, copyWith, countdown formatting, expiration checks.
- `GhostPortfolio`: Total unspent calculation, avoided EMIs sum, compound growth model.

### 2.3 Repository & Database (`test/data/tidnb_repository_test.dart`)
- Tests using `sqflite_common_ffi` with in-memory SQLite (`inMemoryDatabasePath`).
- Verify CRUD operations, status changes, decay updates, clean day recording, and streak calculations.

---

## 3. Widget & Integration Testing (`test/widget_test.dart`)

- Test complete end-to-end user loop:
  1. Complete Onboarding with 3-Number Baseline.
  2. Verify Home Screen loads with Hero Metric and zero active vaults.
  3. Toggle Hero Metric between Currency and Freedom Days.
  4. Tap `+ Log an Urge` to display modal.
  5. Fill item, trigger `EMI TRAP` verdict, verify haptic/card confirmation.
  6. Verify item appears in Active Cooling-Off Vaults.
  7. Open Surface 2 (Vault & Trends Drawer) and verify Ghost Portfolio and Impulse Insights.

---

## 4. Test Mocks & Fixtures

All shared test fixtures and mocks are organized in `test/helpers/` and `test/mocks/`:
- `test/helpers/test_fixtures.dart`: Standard test baselines, pre-configured items for all verdict types.
- `test/mocks/mock_tidnb_repository.dart`: In-memory implementation of `TidnbRepository` for instant UI tests without SQLite disk overhead.

---

## 5. Execution Commands & Thresholds

Run unit and widget tests:
```bash
flutter test
```

Run test suite with code coverage generation:
```bash
flutter test --coverage
```

Filter generated/external code and view coverage summary:
```bash
./scripts/coverage.sh
```

**Quality Gate Enforcement:**
- Zero test failures permitted.
- `flutter analyze` must produce zero warnings or linter errors.
- Domain engine test coverage must remain 100%.
