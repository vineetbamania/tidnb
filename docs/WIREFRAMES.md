# TIDNB — Master WireframeProductSpecification Document
*Things I Did Not Buy (TIDNB) • Quiet surface, heavy engine.*
*Design System: Dark Neo-Brutalist + Memphis Hybrid*

---

## 1. Executive Summary & DesignDesign System ChoiceArchitecture

TIDNB followsstripsoutallunnecessaryfintechclutterSMS scrapingdailycoffee, no guilt-inducing budget chartsTheappisarchitectedaroundPrimaryClean Surfaces plus focused secondary utility modulespowered an-Brutalist +deterministic financial Memphis Hybrid** design system. 

### Why this design system is the perfect fit:
1. **Physical Friction against Impulses (Neo-Brutalism):** Modern e-commerce makes spending frictionless. Our UI introduces physical consequence through **solid 2–3px black borders**, **flat 4px zero-blur drop shadows**, and **tactile click depression** (`translate(3px, 3px)`).
2. **Quiet Surface (Industrial Canvas):** A deep matte Obsidian base (`#0D0D0D`) with a subtle 16px technical dot-matrix grid keeps the app quiet and non-intrusive for late-night viewing.
3. **Memphis Functional Accents:** Borrowed selectively where they deliver semantic punch:
   * **Diagonal Hazard Stripes (`/// EMI TRAP ///`):** Alerts users to high-risk debt traps.
   * **Serrated Perforated Receipt Edges:** The **Graveyard of Bad Decisions** frames resisted urges as torn, shredded invoices you never paid.
### Design System: Dark Neo-Brutalist + Memphis Hybrid
* **Physical Weight & Consequence:** In a digital world of frictionless 1-click UPI and 0% EMI, TIDNB reintroduces physical consequence:
  * **2px–3px solid black borders** (`#000000`).
  * **4px zero-blur hard drop shadows** (`box-shadow: 4px 4px 0px #000000`).
  * **Tactile click depression:** Buttons physically depress into the page on tap (`transform: translate(3px, 3px)` with shadow collapse).
* **Quiet Obsidian Canvas:** `#0D0D0D` matte base with a subtle 16px technical dot-matrix grid (`#222222`), non-intrusive for late-night viewing.
* **Memphis Semantic Accents:**
  * **Hazard Stripes (`/// EMI TRAP ///`):** Diagonal black-and-vermilion caution stripes for toxic debt stamps.
  * **Serrated Torn Receipts:** The Graveyard of Bad Decisions frames resisted temptations as shredded, perforated invoice slips you walked away from.
### Standalone Interactive Prototype
*(Openany:*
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
CompleteScreen
```mermaid
flowchart TD
    Setup["Screen 0: Baseline Setup<br/>(3-Number Baseline)"]
    Home["Surface 1: Home Screen<br/>(Hero Metric + Active Vaults)"]
    LogModal["Surface 3: 15-Sec Logging Modal<br/>(Item + Price + 2 Taps)"]
    Verdict["Instant Deterministic Verdict<br/>(EMI TRAP / DUST COLLECTOR / etc.)"]
    VaultDrawer["Surface 2: Vault & Trends<br/>(Ghost Portfolio + Graveyard)"]
    Settings["Screen 4: Settings & Config<br/>(Baseline, IAP, Backups, Legal)"]
    BragCard["Screen 6: Social Brag Card<br/>(9:16 Instagram/X Story)"]
    Manifesto["Screen 5: Manifesto & FAQ<br/>(Philosophy & Math Rules)"]
    Widgets["Screen 7: OS Home Widgets<br/>(Small / Medium / Lockscreen)"]

    Setup -->|"Seal Baseline"| Home
    Home -->|"+ Log an Urge"| LogModal
    LogModal -->|"Run Engine & Lock"| Verdict
    Verdict -->|"Seal in Vault"| Home
    Home -->|"Top-right ⚙"| Settings
    Home -->|"Top-right VAULT ➔"| VaultDrawer
    VaultDrawer -->|"Back ➔"| Home
    Settings -->|"Back ➔"| Home
    Home -->|"Tap Card → Kill Urge"| BragCard
    BragCard -->|"Done / Shared"| Home
    Settings -->|"Manifesto & FAQ"| Manifesto
    Home -.->|"Glanceable Sync"| Widgets
```

---

## 4. Screen 0: Baseline Setup (Onboarding)

### Purpose
Capture the user's financial reality **once** without bank linking, SMS permissions, or OTPs.

```
┌──────────────────────────────────────────────┐
│ ■ TIDNB                                                                            │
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
│ │ [  SEAL BASELINE & ENTER ➔             ] │ │ ░░  ░░ (Electric Lime 4px Shadow4px Shadow)
│ └──────────────────────────────────────────┘ │ ░░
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
Acts as an editorial dashboard. No graphs, no ads, no distraction. Displays strictly 3 elements:
1. **Hero Metric (Top)**
2. **Active Cooling-Off Vaults (Middle)**
3. **Primary Action Button (Bottom)**

```
┌──────────────────────────────────────────────┐
│ ■ TIDNB                            [                          [⚙] [VAULT ➔] ]│ ░░ (2px hard shadow)
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ TOTAL SAVED THIS MONTH       [TAP ⇄⇄ FLIP]]│ │
│ │                                          │ │
│ │ ₹42,500                                  │ │ ░░  ░░ (5px5px HardHard Drop ShadowDrop Shadow)
│ │ = +7.8 Freedom Days Earned               │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ACTIVE COOLING-OFF VAULTS (2)     ● LIVE VAULT
│ ACTIVE COOLING-OFF VAULTS (2)     ● LIVE VAULT
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ SonySony A7A7 IV Camera   IV Camera   [////// EMI TRAP ///EMI TRAP ///]      │ │ ░░  ░░ (HazardHazard StripesStripes Stamp)
│ │ ₹22,4949,990990                                │ │ ░░ (4px Hard Drop Shadow)
│ │ -- - - - - - - - - - - - - - - - - - - -  │ │ ░░
│ │ ⏱ 28D28D 14H14H LEFT                        [⚡RESISTED4x +]    │ │ ░░ (Craving Resistance Counter)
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
│ │ Trek Road Bike       [◆ DUST COLLECTOR]  │ │ ░░ (Memphis Diamond Stamp)
│ │ ₹1,15,000                                │ │ ░░
│ │ - - - - - - - - - - - - - - - - - - - -  │ │ ░░
│ │ ⏱ 14D 06H LEFT     [⚡ RESISTED 2x +]    │ │ ░░
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ [            + LOG AN URGE             ] │ │ ░░ (Electric Lime 4px Shadow)
│ └──────────────────────────────────────────┘ │ ░░ (Depresses flat on tap)
└──────────────────────────────────────────────┘
```

### Key Interactions & Behavioral Additions
* **Single-Tap Hero Toggle:** Flips between `₹42,500` (Total Saved This Month) and `+7.8 DAYS` (Freedom Days Earned).
* **Urge Craving Resistance Counter (`[⚡ RESISTED 4x +]`):**
  * Tapping this button acknowledges a craving spike without buying the item.
  * Plays heavy haptic vibration, increments counter, and rewards the user.
* **Vault Card Tap → Action Sheet:**
  * `KILL THE URGE • CLAIM SAVINGS`: Permanently archives urge to Graveyard, credits savings to Ghost Portfolio, and triggers the **"Survived" Social Brag Card** flow.
  * `BOUGHT ANYWAY`: Releases lock if the user still insists after cooling-off period expires.
---

## 6. Surface 3: 15-Second Logging Bottom Sheet

### Purpose
Rapid friction-free impulse capture with instant deterministicbottom evaluationbutton(`Share → TIDNB` , , or Safari.

```
┌──────────────────────────────────────────────┐
│ 15-SECSEC LOGGING                       LOGGING                       ✕ CLOSE │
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
│ │   ///////////////////////////////////    ///////////////////////////////////    │ │
│ │   ///                EMI TRAP                          ///        │ │ ░░  ░░ (MemphisMemphis HazardHazard Stamp)
│ │   ///////////////////////////////////    ///////////////////////////////////    │ │ ░░
│ │                                          │ │
│ │ 45-DAY COOLING-OFF VAULT                 │ │
│ │ 12-mo EMI consumes >25% of free cash flow│ │
│ └──────────────────────────────────────────┘ │ ░░
│                                              │
│ [ SEAL IN VAULT ➔                          ] │ ░░
└──────────────────────────────────────────────┘
```

ScoringLogicAction| **`/// EMI TRAP ///`** | Payment is EMI AND (12-mo EMI > 25% of $C_{\text{free}}$ OR EMI > 45% of $I_{\text{net}}$) | **45 Days** | Prevents entering toxic debt traps |
| **`◆ DUST COLLECTOR`** | Hobby/recreational asset AND estimated Cost-Per-Use over 12 months > 15% of price | **30 Days** | Displays per-outing cost shocker + "Rent first" prompt |
| **`FANTASY SELF`** | Price > 80 hours of life-energy ($80 \times R_{\text{hour}}$) AND usage is `Rarely`/`Weekends` with 2+ prior aspirational urges | **21 Days** | Breaks aspirational identity projection |
| **`LEGIT NEED`** | Usage is `Daily`, safe cash flow (< 15% $C_{\text{free}}$), and affordable | **48 Hours** | Short sanity check before clearing |

#### Adaptive Mechanics (Silent Background Modifiers):
* **Late-Night Dampener:** Any urge logged between **10:00 PM and 5:00 AM** silently receives **+48 hours** to clear emotional dopamine spikes.
* **Shopping Loop Penalty:** Logging 3+ items in the same category within 30 days doubles the lock time.
* **Behavioral Decay Auto-Archive:** If an item sits past its lock date and 2 check-ins are ignored, the engine moves the item to "Survived" and credits the principal.
---

## 7. Surface 2: Vault & Trends Drawer (On-Demand IntelligenceIntelligence)

### Purpose
Contains historical wealth statement statements, Graveyard pattern trophy wallandtrophyarchives.

```
┌──────────────────────────────────────────────┐
│ ■ VAULT & TRENDS                    [                    [BACK ➔] │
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
│ │ 🔥 14 DAYS           [ + LOG CLEAN DAY ✓ ]│ │ ░░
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

## 7. Screen 4: Settings & Machine Config (No Profile Needed)

### Purpose
Replaces the traditional fintech "profile" with a zero-server machine config screen.

```
┌──────────────────────────────────────────────┐
│ ■ SETTINGS & CONFIG                 [BACK ➔] │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ ZERO-SERVER ARCHITECTURE     100% PRIVATE│ │
│ │ No user accounts or passwords exist. All │ │
│ │ data is stored locally in device SQLite. │ │
MONETIZATION&PURCHASES     STOREKIT/ PLAY │ │ TIDNB Pro Lifetime            [LIFETIME] │ │
│ │ ₹499 ONE-TIME                            │ │
│ │ Bound to your Apple ID / Google Account. │ │
│ │ [ UNLOCK PRO ]      [ RESTORE PURCHASES ]│ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ 3-NUMBER FINANCIAL BASELINE         [EDIT ✎] │
│ ┌──────────────────────────────────────────┐ │
│ │ Monthly Take-Home:              ₹1,20,000│ │
│ │ Fixed Commitments:                ₹50,000│ │
│ │ Weekend Leisure Hours:           8 hrs/wk│ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ DATA PORTABILITY                             │
│ ┌──────────────────────┐┌──────────────────┐ │
│ │ [  EXPORT JSON ]     ││ [  EXPORT CSV ]  │ │
│ └──────────────────────┘└──────────────────┘ │
│                                              │
│ LEGAL & SUPPORT                              │
│ ┌──────────────────────────────────────────┐ │
│ │ • Disclaimer: Non-advisory behavioral tool│ │
│ │ • Privacy: India DPDP 2023 & GDPR clean  │ │
│ │ • Manifesto & FAQ Guide                  │ │
│ │ • Version: v1.0.0+1 (Build 2026.11)      │ │
└──────────────────────────────────────────────┘
```

---

## 88.Screen 6: Tokens"Survived Referencethe Urge" Social Brag Card Generator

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
### Purpose
High-leverage organic viral distribution ($0 CAC). Exported as 9:16 vertical PNG for Instagram Stories, WhatsApp Status, and X.

```
┌──────────────────────────────────────────────┐
│ TROPHY BRAG CARD                    [BACK ➔] │
├──────────────────────────────────────────────┤
│ [★ FREEDOM FOCUS ]    [ COST-PER-USE ]       │
│                                              │
│ ┌──────────────────────────────────────────┐ │
│ │ ▌ THINGS I DID NOT BUY                   │ │
│ │                                          │ │
│ │ I WALKED AWAY FROM A                     │ │
│ │ ₹2,49,990 SONY A7 IV CAMERA              │ │
│ │ TODAY.                                   │ │
│ │                                          │ │
│ │ ┌──────────────────────────────────────┐ │ │
│ │ │ FREEDOM WON                          │ │ │
│ │ │ +45.8 DAYS                           │ │ │
│ │ │ Independence from toxic work or      │ │ │
│ │ │ client desperation.                  │ │ │
│ │ └──────────────────────────────────────┘ │ │
│ │                                          │ │
│ │ [/// AVOIDED EMI TRAP ///]               │ │
│ │ ──────────────────────────────────────── │ │
│ │ TIDNB • LOCAL-FIRST RESTRAINT   tidnb.app│ │
│ └──────────────────────────────────────────┘ │
│                                              │
│ ┌────────────────────────┐┌────────────────┐ │
│ │ [   SHARE STORY ↗   ]  ││ [ SAVE PNG ]   │ │
│ └────────────────────────┘└────────────────┘ │
└──────────────────────────────────────────────┘
```

---

## 9. Screen 7: iOS & Android Home/Lock Screen Widgets

### Small Widget (2x2) — Hero Freedom Counter
```
┌────────────────────┐
│ TIDNB      ● LIVE  │
│                    │
│ +7.8D              │
│ ₹42,500 SAVED      │
│                    │
│ 🔥 14-DAY STREAK   │
└────────────────────┘
```

### Medium Widget (4x2) — Active Vault Countdown
```
┌────────────────────────────────────────┐
│ ACTIVE COOLING VAULT       28D 14H LEFT│
│ Sony A7 IV Camera   [/// EMI TRAP ///] │
│ ₹2,49,990                              │
│ - - - - - - - - - - - - - - - - - - - -│
│ ⚡ 4 cravings resisted     [+ LOG URGE]│
└────────────────────────────────────────┘
```

### Lock Screen Complication (Circular Gauge)
```
  ╭──────╮
  │ +7.8 │  "+7.8 Freedom Days Won • Next unlock in 14D"
  ╰──────╯
```

---

## 10. Edge Cases & Error Handling Specs

| Scenario | Handled Condition | User Feedback |
| :--- | :--- | :--- |
| **Zero Income Declared** | User enters ₹0 or leaves income blank | Prevents division by zero; defaults $R_{\text{hour}}$ and $R_{\text{day}}$ to ₹0.0 without crash. Prompts user to set baseline. |
| **Negative Cash Flow** | Fixed expenses exceed monthly income ($E_{\text{fixed}} > I_{\text{net}}$) | Clamps disposable cash $C_{\text{free}} = \max(0, I_{\text{net}} - E_{\text{fixed}})$. Forces all purchases to `EMI TRAP` or maximum lock. |
| **Offline Restore Purchases** | User taps "Restore" without active internet connection | Reads local cryptographic App Store / Google Play receipt cache. If missing, displays graceful *"No cached purchase found. Connect to internet to refresh."* |
| **Corrupted Backup JSON** | User attempts to import malformed JSON | Schema validator rejects corrupted file before touching SQLite; displays error dialog without dropping existing database tables. |
| **Clock Tampering** | User adjusts device clock forward to bypass cooling-off timer | Checks SQLite timestamp monotonicity against monotonic system uptime. If tampered, pauses countdown until true time syncs. |
