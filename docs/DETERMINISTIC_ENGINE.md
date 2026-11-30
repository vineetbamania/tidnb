# TIDNB Deterministic Rules Engine Specification

## 1. Overview & Core Philosophy

The TIDNB Deterministic Engine ("95% Hidden Brains") operates completely on-device without server round-trips or external LLM APIs. It protects users from aspirational high-ticket regret by computing cold, hard economic reality in milliseconds.

---

## 2. Mathematical Baseline

Collected during onboarding:
- $I_{\text{net}}$: Monthly Take-Home Income
- $E_{\text{fixed}}$: Fixed Monthly Commitments (Rent, existing EMIs, essential bills)
- $H_{\text{free}}$: Free Leisure Hours per Week

### Derived Financial Variables:
1. **Disposable Cash Flow ($C_{\text{free}}$):**
   $$C_{\text{free}} = \max(0, I_{\text{net}} - E_{\text{fixed}})$$

2. **Net Hourly Life-Energy Rate ($R_{\text{hour}}$):**
   $$R_{\text{hour}} = \frac{I_{\text{net}}}{176} \quad (\text{assuming standard 176 work hours/month})$$

3. **Daily Walk-Away Rate ($R_{\text{day}}$):**
   $$R_{\text{day}} = \frac{I_{\text{net}}}{22} \quad (\text{assuming 22 working days/month})$$

4. **Freedom Days Earned ($D_{\text{freedom}}$):**
   $$D_{\text{freedom}} = \frac{\text{Saved Amount}}{R_{\text{day}}}$$

---

## 3. Verdict Stamp Formulas

### 3.1 `EMI TRAP` (Highest Financial Risk)
- **Triggers when:**
  - `PaymentMode == EMI` **AND**
  - $(E_{\text{fixed}} + \text{Monthly EMI}) > 0.45 \times I_{\text{net}}$ **OR**
  - $\text{Monthly EMI} > 0.25 \times C_{\text{free}}$
- **Base Cooling-Off Vault:** **45 Days**
- **Goal:** Break the debt spiral caused by 0% EMI illusions that tie up future cash flow.

### 3.2 `DUST COLLECTOR` (Time-Capacity Mismatch)
- **Triggers when:**
  - Item belongs to a hobby/recreational asset category (cameras, musical instruments, gaming consoles, cycling gear) **AND**
  - $\text{Cost Per Realistic Use} > 0.15 \times \text{Price}$
  - Annual realistic uses are derived from $H_{\text{free}}$ and declared frequency:
    - If $H_{\text{free}} \le 6 \text{ hrs/wk}$, annual outings $\approx 5$
    - If $H_{\text{free}} \le 10 \text{ hrs/wk}$, annual outings $\approx 12$
- **Base Cooling-Off Vault:** **30 Days**
- **Action:** Triggers the Cost-Per-Use breakdown banner and contextual "Rent First" option.

### 3.3 `FANTASY SELF` (Identity vs. Reality Impulse)
- **Triggers when:**
  - $\text{Price} > 80 \times R_{\text{hour}}$ **AND**
  - Usage frequency is `Rarely` or `Weekends` **AND**
  - User has logged $\ge 2$ aspirational items in the past 60 days.
- **Base Cooling-Off Vault:** **21 Days**
- **Goal:** Highlights purchases driven by an idealized version of oneself that doesn't match real calendar time.

### 3.4 `LEGIT NEED` (Cleared / Low Regret)
- **Triggers when:**
  - Usage frequency is `Daily` **AND**
  - Does not breach EMI safety thresholds **AND**
  - $(\text{Category} == \text{Essential Tool} \lor \text{Price} < 0.15 \times C_{\text{free}})$
- **Base Cooling-Off Vault:** **48 Hours**
- **Goal:** Quick sanity buffer without frustrating the user on genuine everyday productivity tools.

---

## 4. Adaptive Behavioral Mechanics

1. **Dynamic Income Scaling:**
   - $\text{Price} < 2 \times R_{\text{day}} \implies \text{minimum 72-hour lock}$
   - $\text{Price} \in [5.5 \times R_{\text{day}}, 22 \times R_{\text{day}}] \implies \text{minimum 14-day lock}$
   - $\text{Price} > 22 \times R_{\text{day}} \implies \text{minimum 45-day lock}$
2. **Late-Night Dampener:**
   - Any urge logged between **10:00 PM and 5:00 AM** silently receives **+48 hours** added to its cooling-off countdown.
3. **Repeat Category Penalty:**
   - Logging $\ge 3$ items in the same category within 30 days automatically **doubles** the vault countdown duration.
4. **Behavioral Decay & Auto-Archive:**
   - If an item's countdown expires and the user ignores $\ge 2$ daily check-ins, the engine recognizes the dopamine spike has vanished and moves the item to `survivedDecay`, crediting savings to the Ghost Portfolio.
