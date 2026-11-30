# TIDNB — Master Wireframe & Product Specification Document
*Things I Did Not Buy (TIDNB) • Quiet surface, heavy engine.*  
*Design System: Dark Neo-Brutalist + Memphis Hybrid*

---

## 1. Executive Summary & Design System Architecture

TIDNB strips out unnecessary fintech clutter—zero SMS scraping, zero daily coffee tracking, and no guilt-inducing budget charts. The app is architected around **Three Primary Clean Surfaces** plus focused secondary utility modules powered by a **Dark Neo-Brutalist + Memphis Hybrid** design system and deterministic on-device engine.

### Design System: Dark Neo-Brutalist + Memphis Hybrid
* **Physical Friction Against Impulses (Neo-Brutalism):** In a digital world of frictionless 1-click UPI and 0% EMI, TIDNB reintroduces physical consequence through:
  * **1–2px solid high-contrast borders** (`#2B2B2B` / `#000000`).
  * **4px zero-blur hard drop shadows** (`4px 4px 0px #000000`).
  * **Tactile click feedback** with platform haptics.
* **Quiet Obsidian Canvas:** `#0D0D0D` matte base (`TidnbColors.obsidian`) designed for calm, non-intrusive late-night viewing.
* **Memphis Semantic Accents:**
  * **Hazard Stripes (`/// EMI TRAP ///`):** Vermilion warning accents for high-risk debt traps.
  * **Serrated Torn Receipts:** The **Graveyard of Bad Decisions** frames resisted temptations as shredded, perforated invoice slips you walked away from.

---

## 2. Interactive Prototype Quickstart

The standalone interactive HTML wireframe prototype is located at:

👉 **[`docs/wireframes/index.html`](file:///Users/garimabamania/Work/Apps/tidnb/docs/wireframes/index.html)**

### Interactive features modeled:
* **Tactile Button Press:** High-contrast hard-shadow CTA buttons.
* **Live Mathematical Engine:** Dynamic recalculation of verdict stamps in Surface 3 as price and payment modes change.
* **Torn-Receipt Graveyard:** Perforated Memphis zigzag trophy card in Surface 2.
* **Active Vault Lifecycle:** Seal urges into the vault, flip the hero counter, increment resistance counters, and tap any card to **Kill the Urge • Claim Savings**.

---

## 3. Global Information Architecture & State Flow

```mermaid
flowchart TD
    Setup["Screen 0: Baseline Setup<br/>(3-Number Baseline)"]
    Home["Surface 1: Home Screen<br/>(Hero Metric + Active Vaults)"]
    LogModal["Surface 3: 15-Sec Logging Modal<br/>(Item + Price + 2 Taps)"]
    Verdict["Instant Deterministic Verdict<br/>(EMI TRAP / DUST COLLECTOR / etc.)"]
    VaultDrawer["Surface 2: Vault & Trends<br/>(Ghost Portfolio + Graveyard)"]
    Settings["Screen 4: Settings & Config<br/>(Baseline, IAP, Backups, Legal)"]
    BragCard["Screen 6: Social Brag Card<br/>(9:16 Story / 1:1 Square PNG)"]
    Manifesto["Screen 5: Manifesto & FAQ<br/>(Philosophy & 21 Rules)"]
    Widgets["Screen 7: OS Home & Lock Widgets<br/>(Counters / Status / Craving List)"]

    Setup -->|"Seal Baseline"| Home
    Home -->|"+ Log an Urge"| LogModal
    LogModal -->|"Run Engine & Lock"| Verdict
    Verdict -->|"Seal in Vault"| Home
    Home -->|"Top-right ⚙"| Settings
    Home -->|"Top-right VAULT ➔"| VaultDrawer
    VaultDrawer -->|"Back ➔"| Home
    Settings -->|"Back ➔"| Home
    VaultDrawer -->|"Graveyard Card → Brag"| BragCard
    BragCard -->|"Back / Shared"| VaultDrawer
    Settings -->|"Manifesto & 21 Rules"| Manifesto
    Home -.->|"Glanceable Sync"| Widgets
```

---

## 4. Screen 0: Baseline Setup (Onboarding)

### Purpose
Capture the user's financial reality **once** without bank linking, SMS permissions, or OTPs.

```
┌──────────────────────────────────────────────┐
│ ■ TIDNB                                      │
│                                              │
│ QUIET SURFACE.                               │
│ HEAVY ENGINE.                                │
│                                              │
│ Zero bank links. Zero OTPs. Local SQLite     │
│ storage only.                                │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ 1. MONTHLY TAKE-HOME INCOME (₹)          │ │
│ │ [ ₹1,20,000                            ] │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ 2. FIXED COMMITMENTS (RENT, BILLS, EMIS) │ │
│ │ [ ₹50,000                              ] │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ 3. FREE LEISURE / WEEKEND HOURS / WEEK   │ │
│ │ [ 8 hrs/wk                             ] │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ [  SEAL BASELINE & ENTER ➔             ] │ │
│ └──────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
```

### Derived Financial Variables
* **Disposable Free Cash Flow:** $C_{\text{free}} = \max(0, I_{\text{net}} - E_{\text{fixed}})$
* **Net Hourly Life-Energy Rate:** $R_{\text{hour}} = I_{\text{net}} / 176$
* **Daily Walk-Away Rate:** $R_{\text{day}} = I_{\text{net}} / 22$
* **Freedom Days Calculation:** $\text{Saved Amount} / R_{\text{day}}$

---

## 5. Surface 1: Home Screen (Single Focus View)

### Purpose
Acts as an editorial dashboard. No graphs, no ads, no distraction. Displays strictly 3 primary elements:
1. **Hero Metric (Top)**
2. **Active Cooling-Off Vaults (Middle)**
3. **Primary Action Button (Bottom)**

```
┌──────────────────────────────────────────────┐
│ ■ TIDNB                        [⚙] [VAULT ➔] │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ TOTAL SAVED THIS MONTH    [TAP TO FLIP ⇄]│ │
│ │                                          │ │
│ │ ₹42,500                                  │ │
│ │ +7.8 Freedom Days Earned                 │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ACTIVE COOLING-OFF VAULTS (2)     ● LIVE     │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ Sony A7 IV Camera       [/// EMI TRAP ///]│ │
│ │ ₹2,49,990                                │ │
│ │ - - - - - - - - - - - - - - - - - - - -  │ │
│ │ ⏱ 28D 14H LEFT       [⚡ RESISTED 4x +]  │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ Trek Road Bike         [◆ DUST COLLECTOR]│ │
│ │ ₹1,15,000                                │ │
│ │ - - - - - - - - - - - - - - - - - - - -  │ │
│ │ ⏱ 14D 06H LEFT       [⚡ RESISTED 2x +]  │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ [            + LOG AN URGE             ] │ │
│ └──────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
```

### Key Interactions & Behavioral Additions
* **Single-Tap Hero Toggle:** Flips between `₹42,500` (Total Saved This Month) and `+7.8 Days` (Freedom Days Earned).
* **Urge Craving Resistance Counter (`[⚡ RESISTED 4x +]`):**
  * Tapping acknowledges a craving spike without buying the item.
  * Triggers light haptic feedback, increments SQLite counter, and syncs Home Screen widgets.
* **Vault Card Tap → Action Sheet:**
  * `KILL THE URGE • CLAIM SAVINGS`: Permanently archives urge to Graveyard (`killed`) and credits savings to Ghost Portfolio.
  * `BOUGHT ANYWAY`: Releases lock if cooling-off period has expired (`bought`) and clock integrity check passes.

---

## 6. Surface 3: 15-Second Logging Bottom Sheet

### Purpose
Rapid friction-free impulse capture with instant deterministic verdict evaluation, either manually via `+ Log an Urge` or pre-filled from OS Share Sheet (`Share → TIDNB`).

```
┌──────────────────────────────────────────────┐
│ 15-SECOND URGE LOG                   ✕ CLOSE │
│                                              │
│ ITEM OR TEMPTATION                           │
│ [ Leica Q3 Camera                          ] │
│                                              │
│ PRICE (₹)                                    │
│ [ ₹5,40,000                                ] │
│                                              │
│ REALISTIC USAGE FREQUENCY                    │
│ [ DAILY ]  [★ WEEKENDS ]  [ RARELY ]         │
│                                              │
│ PAYMENT MODE                                 │
│ [ CASH / UPI ]  [★ EMI (12-24 MO) ]          │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ DETERMINISTIC EVALUATION                 │ │
│ │                                          │ │
│ │   /// EMI TRAP ///                       │ │
│ │                                          │ │
│ │ 45-DAY COOLING-OFF VAULT                 │ │
│ │ 12-mo EMI exceeds safe cash-flow limits. │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ [ SEAL IN VAULT ➔                          ] │
└──────────────────────────────────────────────┘
```

| Verdict Stamp | Scoring Logic | Base Lock | Purpose |
| :--- | :--- | :--- | :--- |
| **`/// EMI TRAP ///`** | Payment is EMI AND (12-mo EMI > 25% of $C_{\text{free}}$ OR total commitments + EMI > 45% of $I_{\text{net}}$ OR $C_{\text{free}} \le 0$) | **45 Days** | Prevents entering toxic debt traps |
| **`◆ DUST COLLECTOR`** | Hobby/recreational asset AND estimated Cost-Per-Use over 12 months > 15% of price | **30 Days** | Surfaces true per-outing cost |
| **`FANTASY SELF`** | Price > 80 hours of life-energy ($80 \times R_{\text{hour}}$) AND usage is `Rarely`/`Weekends` with 2+ prior aspirational urges | **21 Days** | Breaks aspirational identity projection |
| **`LEGIT NEED`** | Usage is `Daily`, `!isEmiTrap`, and essential tool or `< 15%` $C_{\text{free}}$ | **48 Hours** | Short sanity check before clearing |

#### Adaptive Mechanics (Silent Background Modifiers):
* **Late-Night Dampener:** Any urge logged between **10:00 PM and 5:00 AM** silently receives **+48 hours** to clear emotional dopamine spikes.
* **Shopping Loop Penalty:** Logging 3+ items in the same category within 30 days doubles the lock time.
* **Behavioral Decay Auto-Archive:** If an item sits past its lock date and 2 check-ins are ignored, the engine moves the item to `auto_archived` ("Survived") and credits the principal.

---

## 7. Surface 2: Vault & Trends Drawer (On-Demand Intelligence)

### Purpose
Contains the Monthly Ghost Portfolio statement, A4 PDF slip export, private impulse pattern insights, restraint streak check-in, and Graveyard torn receipts linking to Brag Card PNG exports.

```
┌──────────────────────────────────────────────┐
│ ■ VAULT & TRENDS                    [BACK ➔] │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ GHOST PORTFOLIO • NOV 2026               │ │
│ │ UNSPENT PRINCIPAL THIS MONTH             │ │
│ │                                          │ │
│ │ ₹42,500                                  │ │
│ │ - - - - - - - - - - - - - - - - - - - -  │ │
│ │ Avoided Monthly EMI:          ₹12,400/mo │ │
│ │ Freedom Days Won:             +7.8 Days  │ │
│ │ 5-Yr Alt Reality (12% p.a.):  ₹74,892    │ │
│ │                     [EXPORT PDF SLIP ➔]  │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ PRIVATE IMPULSE INSIGHTS         LOCAL-ONLY  │
│ ┌──────────────────────────────────────────┐ │
│ │ ⚠ 72% of logged urges occur past 10 PM.  │ │
│ │ Electronics make up 84% of urges.        │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ 🔥 14 DAYS             [+ LOG CLEAN DAY ✓]   │
│                                              │
│ GRAVEYARD OF BAD DECISIONS  SHREDDED RECEIPTS│
│ ┌──────────────────────────────────────────┐ │
│ │ iPad Pro 13" M4              [SURVIVED]  │ │
│ │ ₹1,29,900 SAVED                          │ │
│ │ Walked away Nov 18 • Bought 23.8 Days    │ │
│ └▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲┘ │
└──────────────────────────────────────────────┘
```

---

## 8. Screen 4: Settings & Machine Config (No Profile Needed)

### Purpose
Replaces the traditional fintech "profile" with a zero-server machine config screen ([`SettingsScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/settings/settings_screen.dart)).

```
┌──────────────────────────────────────────────┐
│ ■ SETTINGS & CONFIG                 [BACK ➔] │
├──────────────────────────────────────────────┤
│ ZERO-SERVER ARCHITECTURE        100% PRIVATE │
│ ┌──────────────────────────────────────────┐ │
│ │ TIDNB Pro Lifetime          [FREE PILOT] │ │
│ │ ₹1,999 ONE-TIME (or local store price)   │ │
│ │ Free Pilot: up to 5 concurrent vaults.   │ │
│ │ Pro: Unlimited concurrent vaults.        │ │
│ │ [ UNLOCK PRO ]     [ RESTORE PURCHASES ] │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ 3-NUMBER FINANCIAL BASELINE         [EDIT ✎] │
│ ┌──────────────────────────────────────────┐ │
│ │ Monthly Take-Home:              ₹1,20,000│ │
│ │ Fixed Commitments:                ₹50,000│ │
│ │ Weekend Leisure Hours:           8 hrs/wk│ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ DAILY CHECK-IN REMINDER & DATA PORTABILITY   │
│ ┌──────────────────────┐┌──────────────────┐ │
│ │ [  EXPORT JSON ]     ││ [  EXPORT CSV ]  │ │
│ └──────────────────────┘└──────────────────┘ │
│ ┌──────────────────────────────────────────┐ │
│ │ [  IMPORT VAULT BACKUP                 ] │ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ PHILOSOPHY & SYSTEM SPECS                    │
│ • App Manifesto & 21 Rules                   │
│ • Zero-Server Privacy Guarantee              │
│ • Version v1.0.0+1 • Engine v1 • SQLite v2   │
└──────────────────────────────────────────────┘
```

---

## 9. Screen 6: "Survived the Urge" Social Brag Card & Tokens

### Design Tokens Reference ([`TidnbColors`](file:///Users/garimabamania/Work/Apps/tidnb/lib/app/theme/tidnb_theme.dart))

| Category | Token | Value | Applied To |
| :--- | :--- | :--- | :--- |
| **Canvas** | `TidnbColors.obsidian` | `#0D0D0D` | Main background |
| **Containers** | `TidnbColors.surface` | `#161616` | Cards, hero box, modals |
| **Elevated** | `TidnbColors.surfaceElevated` | `#1F1F1F` | Nested surfaces, snackbars |
| **Borders** | `TidnbColors.border` | `#2B2B2B` | Structural outlines |
| **Primary Text** | `TidnbColors.offWhite` | `#F5F5F0` | Headings, values |
| **Secondary Text** | `TidnbColors.mutedText` | `#9A9A92` | Captions, metadata |
| **Danger Accent** | `TidnbColors.safetyVermilion` | `#FF4500` | `/// EMI TRAP ///` & `FANTASY SELF` |
| **Savings Accent** | `TidnbColors.electricLime` | `#CCFF00` | Unspent metrics, primary CTA |
| **Warning Accent** | `TidnbColors.amberWarning` | `#FFB000` | `◆ DUST COLLECTOR` & cravings |

### Brag Card Generator ([`BragCardScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/brag_card/brag_card_screen.dart))
Exports privacy-safe 9:16 Vertical Story or 1:1 Square PNGs (`pixelRatio: 3.0`) without exposing salary or bank balances, via OS Share Sheet or Photos/Gallery save.

---

## 10. Screen 7: iOS & Android Home/Lock Screen Widgets

### Counter Widget (`2x1` Android / `systemSmall` iOS)
Displays Freedom Days (`+7.8D`), Saved This Month (`₹42,500 SAVED`), and Restraint Streak (`🔥 14D`).

### Status Strip Widget (`4x1` Android / `systemMedium` iOS)
Displays nearest active cooling-off vault title, verdict stamp, price, countdown (`28D 14H`), and `[+ LOG]` deep link (`tidnb://log_urge`).

### Interactive Urge Counters Widget & Lock Screen Complications
Lists active vaults with per-item `+` resistance increments persisted straight to local SQLite/App Group storage and synced on app resume/cold-start.

---

## 11. Edge Cases & Error Handling Specs

| Scenario | Handled Condition | User Feedback |
| :--- | :--- | :--- |
| **Zero / Non-Finite Income Declared** | User enters ₹0 or non-finite value | Prevents division by zero / `NaN` propagation; defaults $R_{\text{hour}}$ and $R_{\text{day}}$ to `0.0` cleanly. |
| **Negative Cash Flow** | Fixed expenses exceed monthly income ($E_{\text{fixed}} > I_{\text{net}}$) | Clamps disposable cash $C_{\text{free}} = \max(0, I_{\text{net}} - E_{\text{fixed}})$. Flags EMI attempts as `EMI TRAP`. |
| **Offline Restore Purchases** | User taps "Restore" without active internet connection | Reads verified local receipt cache (`keyProReceipt` + `keyProReceiptTag`). Displays clear offline fallback if none cached. |
| **Corrupted Backup JSON** | User attempts to import malformed or out-of-bounds JSON | Schema validator validates finite values, IDs, and bounds (`freeHours <= 168`, `unlockAt >= createdAt`) before starting SQLite transaction. |
| **Clock Tampering** | User rolls device clock backward by > 5 minutes past latest recorded timestamp | Checks current time against SQLite timestamp monotonicity (`TidnbEngine.isClockTampered`); surfaces alert banner and blocks `BOUGHT ANYWAY` release while tripped. |
