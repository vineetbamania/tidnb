# TIDNB — Dark Neo-Brutalist + Memphis Wireframe Documentation
*Things I Did Not Buy (TIDNB) • Quiet surface, heavy engine.*

---

## 1. Executive Summary & Design System Choice

TIDNB follows a **Dark Neo-Brutalist + Memphis Hybrid** design system. 

### Why this design system is the perfect fit:
1. **Physical Friction against Impulses (Neo-Brutalism):** Modern e-commerce makes spending frictionless. Our UI introduces physical consequence through **solid 2–3px black borders**, **flat 4px zero-blur drop shadows**, and **tactile click depression** (`translate(3px, 3px)`).
2. **Quiet Surface (Industrial Canvas):** A deep matte Obsidian base (`#0D0D0D`) with a subtle 16px technical dot-matrix grid keeps the app quiet and non-intrusive for late-night viewing.
3. **Memphis Functional Accents:** Borrowed selectively where they deliver semantic punch:
   * **Diagonal Hazard Stripes (`/// EMI TRAP ///`):** Alerts users to high-risk debt traps.
   * **Serrated Perforated Receipt Edges:** The **Graveyard of Bad Decisions** frames resisted urges as torn, shredded invoices you never paid.

---

## 2. Interactive Prototype Quickstart

The standalone interactive prototype featuring this hybrid system is live at:

👉 **[`docs/wireframes/index.html`](file:///Users/garimabamania/Work/Apps/tidnb/docs/wireframes/index.html)**

### Interactive features implemented:
* **Tactile Button Press:** Buttons depress flat on click (`transform: translate(3px, 3px)` with hard shadow collapse).
* **Live Mathematical Engine:** Dynamic recalculation of verdict stamps in Surface 3 as price and payment modes change.
* **Torn-Receipt Graveyard:** Perforated Memphis zigzag trophy card in Surface 2.
* **Active Vault Lifecycle:** Seal urges into the vault, flip the hero counter, and tap any card to test **"Kill the Urge • Claim Savings"**.

---

## 3. Global Information Architecture & State Flow

```mermaid
flowchart TD
    Setup["Screen 0: Baseline Setup<br/>(3-Number Baseline)"]
    Home["Surface 1: Home Screen<br/>(Hero Metric + Active Vaults)"]
    LogModal["Surface 3: 15-Sec Logging Modal<br/>(Item + Price + 2 Taps)"]
    Verdict["Instant Deterministic Verdict<br/>(EMI TRAP / DUST COLLECTOR / etc.)"]
    VaultDrawer["Surface 2: Vault & Trends<br/>(Ghost Portfolio + Graveyard)"]

    Setup -->|"Save Baseline"| Home
    Home -->|"+ Log an Urge"| LogModal
    LogModal -->|"Run Engine & Lock"| Verdict
    Verdict -->|"Seal in Vault"| Home
    Home -->|"Top-right Terminal Icon"| VaultDrawer
    VaultDrawer -->|"Back"| Home
    Home -->|"Tap Vault Card → Kill Urge"| Home
    Home -->|"Auto-Decay / Archive"| VaultDrawer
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
│ │ [ ₹1,20,000                            ] │ │ ░░ (3px Hard Shadow)
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ 2. FIXED COMMITMENTS (RENT, BILLS, EMIS) │ │
│ │ [ ₹50,000                              ] │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ 3. FREE LEISURE / WEEKEND HOURS / WEEK   │ │
│ │ [ 8 hrs/wk                             ] │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ [  SEAL BASELINE & ENTER ➔             ] │ │ ░░ (Electric Lime 4px Shadow)
│ └──────────────────────────────────────────┘ │ ░░
└──────────────────────────────────────────────┘
```

### Derived Core Metrics
* **Disposable Free Cash Flow:** $C_{\text{free}} = I_{\text{net}} - E_{\text{fixed}} = ₹70,000$
* **Hourly Life-Energy Rate:** $R_{\text{hour}} = I_{\text{net}} / 176 = ₹681.82/\text{hour}$
* **Daily Walk-Away Rate:** $R_{\text{day}} = I_{\text{net}} / 22 = ₹5,454.55/\text{day}$

---

## 5. Surface 1: The Home Screen (Single Focus View)

### Purpose
Editorial cover page—no graphs, no ads, no guilt. Strictly displays:
1. **Hero Metric (Top)**
2. **Active Cooling-Off Vaults (Middle)**
3. **Primary Action Button (Bottom)**

```
┌──────────────────────────────────────────────┐
│ ■ TIDNB                            [VAULT ➔] │ ░░ (2px hard shadow)
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ TOTAL SAVED THIS MONTH       [TAP ⇄ FLIP]│ │
│ │                                          │ │
│ │ ₹42,500                                  │ │ ░░ (5px Hard Drop Shadow)
│ │ = +7.8 Freedom Days Earned               │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ACTIVE COOLING-OFF VAULTS (2)     ● LIVE VAULT
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ Sony A7 IV Camera   [/// EMI TRAP ///]   │ │ ░░ (Hazard Stripes Stamp)
│ │ ₹2,49,990                                │ │ ░░ (4px Hard Drop Shadow)
│ │ - - - - - - - - - - - - - - - - - - - -  │ │ ░░
│ │ ⏱ 28D 14H LEFT                   MANAGE ▾│ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ Trek Road Bike       [◆ DUST COLLECTOR]  │ │ ░░ (Memphis Diamond Stamp)
│ │ ₹1,15,000                                │ │ ░░
│ │ - - - - - - - - - - - - - - - - - - - -  │ │ ░░
│ │ ⏱ 14D 06H LEFT                   MANAGE ▾│ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ [            + LOG AN URGE             ] │ │ ░░ (Electric Lime 4px Shadow)
│ └──────────────────────────────────────────┘ │ ░░ (Depresses flat on tap)
└──────────────────────────────────────────────┘
```

---

## 6. Surface 3: 15-Second Logging Bottom Sheet

### Purpose
Frictionless impulse capture with instant deterministic evaluation.

```
┌──────────────────────────────────────────────┐
│ 15-SEC LOGGING                       ✕ CLOSE │
│                                              │
│ ITEM OR TEMPTATION                           │
│ [ Leica Q3 Camera                          ] │ ░░
│                                              │
│ PRICE (₹)                                    │
│ [ ₹5,40,000                                ] │ ░░
│                                              │
│ REALISTIC USAGE FREQUENCY                    │
│ [ DAILY ]  [★ WEEKENDS ]  [ RARELY ]         │ ░░ (Active Lime Shadow)
│                                              │
│ PAYMENT MODE                                 │
│ [ CASH / UPI ]  [★ EMI (12-24 MO) ]          │ ░░ (Active Vermilion Shadow)
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ DETERMINISTIC EVALUATION                 │ │
│ │                                          │ │
│ │   ///////////////////////////////////    │ │
│ │   ///        EMI TRAP             ///    │ │ ░░ (Memphis Hazard Stamp)
│ │   ///////////////////////////////////    │ │ ░░
│ │                                          │ │
│ │ 45-DAY COOLING-OFF VAULT                 │ │
│ │ 12-mo EMI consumes >25% of free cash flow│ │
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ [ SEAL IN VAULT ➔                          ] │ ░░
└──────────────────────────────────────────────┘
```

---

## 7. Surface 2: Vault & Trends Drawer (On-Demand Intelligence)

### Purpose
Brokerage-style Ghost Portfolio statement and Memphis-styled Graveyard trophy wall.

```
┌──────────────────────────────────────────────┐
│ ■ VAULT & TRENDS                    [BACK ➔] │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ GHOST PORTFOLIO • NOV 2026               │ │
│ │ UNSPENT PRINCIPAL THIS MONTH             │ │
│ │                                          │ │
│ │ ₹42,500                                  │ │ ░░ (5px Hard Drop Shadow)
│ │ - - - - - - - - - - - - - - - - - - - -  │ │ ░░
│ │ Avoided Monthly EMI:          ₹12,400/mo │ │ ░░
│ │ Freedom Days Won:             +7.8 Days  │ │ ░░
│ │ 5-Yr Alt Reality (12% p.a.):  ₹74,892    │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ PRIVATE IMPULSE INSIGHTS         LOCAL-ONLY  │
│ ┌──────────────────────────────────────────┐ │
│ │ ⚠️ 72% of logged urges occur past 10 PM. │ │ ░░
│ │ Electronics make up 84% of urges.        │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ GRAVEYARD OF BAD DECISIONS  SHREDDED INVOICES│
│ ┌──────────────────────────────────────────┐ │
│ │ iPad Pro 13" M4              [SURVIVED]  │ │ ░░ (Memphis Torn Receipt)
│ │ ₹1,29,900 SAVED                          │ │ ░░
│ │ Walked away Nov 18 • Bought 23.8 Days    │ │ ░░
│ └▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲▼▲┘ │ ░░ (Perforated Serrated Tear)
└──────────────────────────────────────────────┘
```

---

## 8. Design Tokens Reference

| Category | Token | Value | Applied To |
| :--- | :--- | :--- | :--- |
| **Canvas** | Obsidian Dot Grid | `#0D0D0D` + 16px `#222` dots | Main background |
| **Containers** | Surface | `#161616` + `2px solid #000` | Cards, hero box, modals |
| **Hard Shadow** | Card Shadow | `4px 4px 0px #000000` | Vault cards, hero metric |
| **Button Shadow** | CTA Shadow | `4px 4px 0px #000000` | `+ LOG AN URGE`, popovers |
| **Press Physics** | Active State | `translate(3px, 3px)` + `1px shadow` | All interactive buttons |
| **Danger Accent** | Safety Vermilion | `#FF4500` | `/// EMI TRAP ///` stamp |
| **Savings Accent**| Electric Lime | `#CCFF00` | Unspent metrics, primary CTA |
| **Warning Accent**| Amber Warning | `#FFB000` | `◆ DUST COLLECTOR` stamp |
| **Receipt Mask**  | Perforation | `clip-path: polygon(...)` zigzag | Graveyard trophy cards |
