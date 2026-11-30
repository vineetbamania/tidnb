---
name: tidnb-engine-sim
description: Simulate and verify the TIDNB deterministic math engine. Use when testing edge-case financial baselines, validating verdict stamp triggers (EMI TRAP, DUST COLLECTOR, FANTASY SELF, LEGIT NEED), calculating Freedom Days, or checking late-night and repeat category cooling-off dampeners.
metadata:
  namespace: tidnb
---

# TIDNB Engine Simulator & Math Verification

This skill provides step-by-step guidance and verification scripts for the **TIDNB Deterministic Rules Engine**.

## 1. When to Use
- Validating changes to `lib/domain/engine/tidnb_engine.dart`.
- Simulating how an urge evaluates for different user financial profiles ($I_{\text{net}}, E_{\text{fixed}}, H_{\text{free}}$).
- Verifying the exact duration of Cooling-Off Vaults and dampeners.

## 2. Core Mathematical Formulas
- **Disposable Cash Flow:** $C_{\text{free}} = \max(0, I_{\text{net}} - E_{\text{fixed}})$
- **Hourly Life-Energy Rate:** $R_{\text{hour}} = I_{\text{net}} / 176$
- **Daily Walk-Away Rate:** $R_{\text{day}} = I_{\text{net}} / 22$
- **Freedom Days:** $\text{Saved Amount} / R_{\text{day}}$

## 3. Verdict Stamp Verification Rules
1. **`EMI TRAP` (45-day lock):**
   - Payment mode must be `PaymentMode.emi`.
   - Condition A: Total obligations $(E_{\text{fixed}} + \text{EMI}) > 0.45 \times I_{\text{net}}$.
   - Condition B: $\text{EMI} > 0.25 \times C_{\text{free}}$.
2. **`DUST COLLECTOR` (30-day lock):**
   - Category is hobby asset (`isHobbyAsset == true`).
   - $\text{Cost Per Use} > 0.15 \times \text{Price}$.
3. **`FANTASY SELF` (21-day lock):**
   - $\text{Price} > 80 \times R_{\text{hour}}$.
   - Frequency is `rarely` or `weekends`.
   - User logged $\ge 2$ prior aspirational items in last 60 days.
4. **`LEGIT NEED` (48-hour lock):**
   - Frequency is `daily`.
   - Does not breach EMI rules.
   - Category is `essentialTool` OR $\text{Price} < 0.15 \times C_{\text{free}}$.

## 4. Dampener Rules
- **Late-Night Dampener:** If logged hour $\in [22, 23, 0, 1, 2, 3, 4]$, add **+48 hours** to the lock.
- **Repeat Category Penalty:** If $\ge 3$ items in the same category within 30 days, **double** the base lock duration.

## 5. Quick Verification Command
```bash
flutter test test/domain/tidnb_engine_test.dart
```
