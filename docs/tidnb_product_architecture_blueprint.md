# Things I Did Not Buy (TIDNB) — Product & Technical Blueprint

## 1. Executive Summary & Core Vision

**App Name:** Things I Did Not Buy (TIDNB)  
**Tagline / Philosophy:** *Quiet surface, heavy engine.* An anti-impulse, high-ticket restraint tool designed to make users think before spending—without becoming a cluttered personal finance or expense-tracking app.

### Core Objectives
1. **Prevent Aspirational High-Ticket Regret:** Stop users from conflating *purchasing power* (available cash or 0% EMI credit limits) with *lifestyle capacity* (free time and real-world usage).
2. **Buy Freedom From Toxic Work:** Convert every rupee saved from resisted urges into tangible **Freedom Days**—building an escape fund so users never have to tolerate toxic jobs or gigs out of EMI desperation.
3. **Daily Habit Conditioning:** Transform the app from an occasional "big-purchase blocker" into a daily 10-second self-improvement ritual (tracking both small daily temptations and major bucket-list items).
4. **Sustainable Side-Income (India-First Monetization):** Avoid upfront recurring subscriptions that fail in price-sensitive markets; instead, prove value first via a 30-day savings statement and monetize via a one-time lifetime unlock and ethical "rent-first" affiliates.

---

## 2. Product Positioning & Market Gap

* **What Competitors Do:** Existing apps (e.g., CartPause, PsyFi) target micro-impulses (late-night small carts) or rely on manual expense logging.
* **The TIDNB Gap:** People rarely go broke from ₹500 trinkets; they get trapped by ₹1.5L–₹3L aspirational purchases (cameras, upgraded bikes, flagship phones, gadgets on EMI) that end up gathering dust because the buyer lacks the weekend hours to use them.
* **Why NO Expense Tracking:**
  * Daily expense logging causes high user drop-off within 14 days.
  * Competes directly in a crowded red ocean of budgeting apps.
  * Expense trackers induce *guilt over past spending*; TIDNB induces *pride over restraint*.

---

## 3. Information Architecture & UX Design (Zero-Clutter Mandate)

**Design Principle:** Keep 95% of the intelligence running silently under the hood. Strip all charts, social feeds, trends, and multi-tab clutter from the primary experience. Limit the entire application to **three clean surfaces**:

### Surface 1: The Home Screen (Single Focus View)
Acts like an editorial cover page—no graphs, no ads, no clutter. Displays only three elements:
1. **Hero Metric (Top):** One bold figure—either **Total Saved This Month** (e.g., `₹42,500`) or **Freedom Days Earned** (e.g., `+11 Days`), toggled with a single tap.
2. **Active Cooling-Off Vaults (Middle):** A clean vertical stack of active items showing only:
   * Item Name & Price
   * Countdown Timer (days remaining in vault)
   * Single Verdict Stamp (`EMI TRAP`, `FANTASY SELF`, `DUST COLLECTOR`, or `LEGIT NEED`)
3. **Primary Action Button (Bottom):** A single tactile **`+ Log an Urge`** button anchored in the bottom thumb zone.

### Surface 2: The Dedicated "Vault & Trends" Drawer (On-Demand Only)
All historical analytics, patterns, and monthly portfolios sit hidden inside a dedicated secondary view so they never clutter the home screen:
* **The Monthly Ghost Portfolio:** Auto-generated on the 1st of every month as a sleek, brokerage-style wealth statement listing every item the user walked away from, total unspent principal, avoided monthly EMI chains, and alternate-reality investment growth.
* **Private Impulse Insights:** Silent pattern analysis surfaced only here (e.g., *"70% of your urges occur after 10:00 PM"* or *"Electronics represent ₹1.8L of resisted urges"*).

### Surface 3: The 15-Second Logging Sheet (Bottom Modal)
Triggered by **`+ Log an Urge`** or via OS-level **Share Sheet** (`Share → TIDNB` directly from Amazon, Flipkart, or product sites):
1. **Item & Price:** Auto-scraped from shared URL or quick-typed.
2. **Two Quick Taps:**
   * *Realistic Usage Frequency:* `Daily` | `Weekends` | `Rarely`
   * *Payment Mode:* `Cash / UPI` | `EMI`
3. **Instant Verdict:** The hidden engine evaluates the inputs immediately, plays a subtle haptic stamp animation, and drops the item into a dynamic Cooling-Off Vault.

---

## 4. Visual Identity ("Bold Look")

* **Aesthetic:** Editorial, high-contrast, modern brutalist (avoiding soft pastel wellness/banking tropes).
* **Color Palette:**
  * **Background:** Deep Matte Obsidian (`#0D0D0D`)
  * **Primary Text:** Crisp Off-White (`#F5F5F0`)
  * **Warning / Trap Stamp:** Safety Vermilion / Orange (`#FF4500`)
  * **Saved Wealth / Killed Urge:** Electric Lime (`#CCFF00`)
* **Typography:** Heavy condensed grotesk headers for prices and stamps, paired with monospace numerals for countdowns, cost-per-use math, and Freedom Days.
* **Shareable "Survived the Urge" Cards:** Exportable social cards formatted cleanly for Instagram Stories/X (e.g., *"I did not buy a ₹2.5L Camera today. Cost per use would have been ₹25,000."*).

---

## 5. The "95% Hidden Brains" — On-Device Deterministic Engine

All scoring and categorization run locally on-device with zero server latency and zero LLM API costs.

### A. Onboarding: The "3-Number Baseline"
No bank linking, no OTPs, total privacy. Collected once during setup:
1. **Monthly Take-Home Income** ($I_{\text{net}}$)
2. **Fixed Monthly Commitments** ($E_{\text{fixed}}$ — rent, existing EMIs, non-negotiable bills)
3. **Free Leisure/Weekend Hours per Week** ($H_{\text{free}}$)

### B. Derived Background Variables
* **True Disposable Cash Flow ($C_{\text{free}}$):**
  $$C_{\text{free}} = I_{\text{net}} - E_{\text{fixed}}$$
* **Net Hourly Life-Energy Rate ($R_{\text{hour}}$):** (Assuming ~176 working hours/month)
  $$R_{\text{hour}} = \frac{I_{\text{net}}}{176}$$
* **Daily Walk-Away Rate ($R_{\text{day}}$):**
  $$R_{\text{day}} = \frac{I_{\text{net}}}{22}$$

### C. Smart Categorization Rules & Verdict Stamps

1. **`EMI TRAP` (Highest Financial Risk)**
   * **Trigger:** Payment mode is `EMI` AND estimated 12-month EMI pushes total monthly obligations above **45% of $I_{\text{net}}$**, OR the item's EMI consumes **>25% of $C_{\text{free}}$**.
   * **Action:** Automatically locks the item in a **45-day Cooling-Off Vault**.

2. **`DUST COLLECTOR` (Time-Capacity Mismatch)**
   * **Trigger:** Item is a hobby/recreational asset (camera, bike upgrade, console, musical instrument) AND estimated **Cost Per Realistic Use** over 12 months exceeds **15% of the purchase price** (calibrated against declared $H_{\text{free}}$ and selected usage frequency).
   * **Action:** Surfaces the Cost-Per-Use banner (e.g., *₹25,000 per outing*) and triggers a **30-day Vault** + optional "Rent First" prompt.

3. **`FANTASY SELF` (Identity vs. Reality Impulse)**
   * **Trigger:** Item price exceeds **80 hours of work** ($\text{Price} > 80 \times R_{\text{hour}}$), usage is marked `Rarely` or `Weekends`, and user already logged 2+ similar aspirational items in the past 60 days.
   * **Action:** Stamps `FANTASY SELF` and enforces a **21-day Vault**.

4. **`LEGIT NEED` (Cleared / Low Regret)**
   * **Trigger:** Item is marked `Daily` use, does not breach EMI safety thresholds, and costs under 15% of $C_{\text{free}}$ (or replaces an essential work/life tool).
   * **Action:** Short **48-hour sanity check** timer before clearing for purchase.

### D. Adaptive Behavioral Mechanics (Invisible to User)
* **Dynamic Cooling-Off Scaling:**
  * Cost < 2 days of income ($2 \times R_{\text{day}}$) $\rightarrow$ **72-hour lock**
  * Cost = 1–2 weeks of income $\rightarrow$ **14-day lock**
  * Cost > 1 month of income $\rightarrow$ **45-day lock**
* **Late-Night Dampener:** Any urge logged between **10:00 PM and 5:00 AM** silently receives an extra **+48-hour buffer** so sleep clears emotional dopamine spikes.
* **Repeat Category Penalty:** Logging 3+ items in the same category within 30 days silently doubles the cooling-off timer to break shopping loops.
* **Behavioral Decay & Auto-Archive:** If an item sits past its lock period and the user ignores two gentle check-ins, the engine recognizes the urge died naturally, moves the item to **"Survived Without Action,"** and credits the savings to the user's portfolio automatically.

---

## 6. Daily Habit & Retention Loop

To prevent occasional-use drop-off, TIDNB combines **daily micro-restraint** with **macro bucket-list tracking**:
1. **Daily Temptation Log:** Users can quick-log skipped daily impulses (₹400 food delivery, ₹1,200 impulse sale item) in 5 seconds alongside big-ticket items.
2. **The Freedom Clock:** Every resisted purchase immediately updates the user's **Walk-Away Freedom** counter ($\text{Saved Amount} \div R_{\text{day}}$), showing exact days of toxic-job independence earned.
3. **9:30 PM Urge Check-In:** One single daily notification at peak late-night browsing time: *"Did you survive any urges today?"* One tap on **"Clean Day"** or **"Log an Urge"** keeps their Restraint Streak alive.
4. **The Graveyard of Bad Decisions:** When a user taps **"Kill the Urge"** after a cooling-off period, play a tactile stamp/shredder animation and permanently archive the avoided purchase as a trophy.

---

## 7. Monetization & Technical Architecture (Low Overhead, High Margin)

### Technical Stack Recommendations (Local-First)
* **Architecture:** 100% offline-first local storage (SQLite / WatermelonDB / Realm) with optional user-owned encrypted cloud backup (Google Drive / iCloud).
* **Server Cost:** **$0/month** at scale—no user database hosting, no authentication servers required for MVP, and no recurring AI API costs.
* **Link Scraping:** Lightweight on-device OpenGraph / meta-tag parser when users share product URLs into TIDNB.

### India-Optimized Monetization Strategy
1. **"Pay-Out-Of-Savings" Lifetime Unlock (Primary Revenue):**
   * Core app is **100% free and ad-free** for the first 30 days.
   * When the first **Monthly Ghost Portfolio** generates (e.g., proving the user saved ₹18,500), present a one-time **TIDNB Pro Lifetime Unlock (₹499 – ₹799)**: *"You just saved ₹18,500. Invest 3% of your savings once to unlock unlimited vaults, deep impulse insights, and custom Freedom Clocks forever."*
2. **"Rent Before You Regret" Affiliate Integration:**
   * On high-ticket `DUST COLLECTOR` items (cameras, lenses, consoles, bikes), display a subtle **"Rent for ₹1,500 this weekend first"** link routed via affiliate partnerships with Indian rental platforms (e.g., SharePal, Rentomojo).
3. **High-Intent Wealth Lock-In Referrals:**
   * Only *after* a user kills a major urge (e.g., ₹1,00,000 saved), offer an optional prompt to move that unspent cash into a liquid mutual fund, FD, or digital gold via regulated partner referral links.

---

## 8. Suggested MVP Build Roadmap for Antigravity

* **Phase 1 (Core Engine & 3-Surface UI):** Onboarding (3-number baseline), Home Screen (Hero Metric + Active Vaults), 15-Second Logging Modal, and the deterministic categorization rules engine.
* **Phase 2 (Retention & Habit Loop):** Freedom Clock toggle, 9:30 PM daily check-in notification, "Kill the Urge" graveyard animation, and Restraint Streaks.
* **Phase 3 (Ghost Portfolio & Share Sheet):** Automated 1st-of-month Ghost Portfolio statement generator, OS Share-Sheet URL parser, and exportable "Survived the Urge" social cards.
* **Phase 4 (Monetization):** In-app purchase integration for the one-time TIDNB Pro lifetime unlock and contextual "Rent First" affiliate triggers.