# TIDNB — Strategic & Technical Research Tracker
*Things I Did Not Buy (TIDNB) • Product Architecture, Monetization, Legal & OS Platform Exploration*

---

## 1. Executive Summary & Status Matrix

This tracker documents the exploration, architecture, and implementation roadmap for the 9 core strategic questions regarding TIDNB's lifecycle, platform expansion, and monetization.

| # | Topic | Category | Status | Target Phase |
| :- | :--- | :--- | :--- | :--- |
| **1** | **No Profile / IAP Subscriptions** | Monetization & Architecture | ✅ **Researched & Decided** | Phase 4 (v1.1) |
| **2** | **Export / Reports & Backups** | Data Portability | 📋 **Architected** | Phase 3 (v1.0) |
| **3** | **Viral Brag Cards & Sharing** | Growth & Acquisition | 📋 **Architected** | Phase 2 (v1.0) |
| **4** | **Settings vs Profile Section** | Information Architecture | ✅ **Researched & Decided** | Phase 1 (v1.0) |
| **5** | **iOS & Android OS Widgets** | Platform & Habit Loop | 🔍 **Researched** | Phase 3 (v1.1) |
| **6** | **Urge Craving Resistance Counter** | Behavioral UX | 💡 **Ready for Dev** | Phase 2 (v1.0) |
| **7** | **Legal, Privacy & Disclaimers** | Compliance (DPDP / GDPR) | 📋 **Drafted** | Phase 1 (v1.0) |
| **8** | **App Support, FAQs & Manifesto** | Customer Experience | 📋 **Drafted** | Phase 1 (v1.0) |
| **9** | **Versioning & Schema Migrations** | DevOps & Maintenance | ✅ **Standardized** | Continuous |

---

## 2. Deep Dives & Architectural Specifications

### Item 1 & 4: Profile Page vs. Settings & Zero-Server IAP Subscriptions
* **Question:** Do we need a profile page? How do we monitor paid subscriptions without a user account?
* **Architecture Decision:** **NO Profile Page. Dedicated Settings & Config View Only.**
* **Why:**
  * TIDNB is an **offline-first, zero-server** app. Requiring email/password or phone OTP creates high onboarding drop-off and violates our $0/month server cost principle.
  * **How IAP Works Without Accounts:** Subscriptions and one-time unlocks are tied directly to the user's **Apple ID** (via StoreKit 2) and **Google Account** (via Google Play Billing).
  * **Implementation:** Use `in_app_purchase` or `purchases_flutter` (RevenueCat client-only mode). The entitlement token is stored in device encrypted preferences (`flutter_secure_storage`).
  * A simple **"Restore Purchases"** button in Settings re-queries the OS app store receipt cache with zero server dependency.
* **Settings Surface Contents:**
  1. `3-Number Baseline Editor` (Update monthly income, fixed commitments, free hours).
  2. `Notification Schedule` (9:30 PM Urge Check-in toggle, reminder time picker).
  3. `TIDNB Pro Unlock & Restore Purchases` (One-time ₹499/₹799 lifetime unlock).
  4. `Data Management` (Export JSON backup, export CSV, wipe data).
  5. `Legal & About` (Privacy Policy, Financial Disclaimer, Version).

---

### Item 2: Export & Reports
* **Requirements:**
  1. **Brokerage-Style Ghost Portfolio Slip:** Export the monthly Ghost Portfolio as a clean, high-contrast brutalist PDF or PNG image on the 1st of every month.
  2. **Offline JSON Database Backup:** Export `tidnb_backup_<timestamp>.json` and restore from file, enabling device switching without cloud accounts.
  3. **CSV Data Dump:** Simple CSV export of all resisted and active urges for spreadsheet enthusiasts.
* **Tech Stack:**
  * `pdf` & `printing` for brutalist document generation.
  * `share_plus` for OS-level file dispatching (AirDrop, WhatsApp, Files, Drive).

---

### Item 3: Social Sharing & "Survived the Urge" Brag Cards
* **Strategy:** High-leverage organic viral loop ($0 CAC).
* **Concept:** When a user walks away from a purchase and taps **"Kill the Urge"**, offer a 1-tap **"Share Trophy"** generating an Instagram Story / X card (9:16 aspect ratio).
* **Design:** High-contrast Obsidian `#0D0D0D` card with Electric Lime typography:
  > *"I did not buy a ₹2,49,990 Sony A7 IV Camera today.*  
  > *Cost per use would have been ₹25,000/outing.*  
  > *Bought +45 Days of Freedom from toxic work instead.*  
  > *— Things I Did Not Buy (TIDNB)"*
* **Privacy Guardrail:** The card *never* reveals user salary or total bank balances—only the resisted item price and freedom days earned.

---

### Item 5: iOS & Android Home/Lock Screen Widgets
* **Importance:** Prevents app abandonment by placing the cooling-off ticker directly in the user's daily gaze.
* **Widget Flavors:**
  1. **Hero Freedom Counter (Small):** Shows `₹42,500` or `+7.8 DAYS` saved this month.
  2. **Active Vault Ticker (Medium):** Shows the topmost active vault item with countdown timer (`Sony A7 IV • 28D 14H LEFT`) + verdict stamp.
  3. **Quick-Urge Action (Lock Screen / Action):** 1-tap deep link directly opening Surface 3 (`+ Log an Urge`).
* **Tech Implementation:**
  * Flutter package: `home_widget`.
  * iOS: Swift WidgetKit with SwiftUI.
  * Android: Kotlin Glance / RemoteViews.

---

### Item 6: The "Urge Resistance Counter" (Push-Button Ticker)
* **The Psychology:** An impulse does not happen once; over a 30-day vault lock, a user might open Amazon and crave the item 15 different times.
* **Feature Spec:**
  * Inside each Active Vault card, add a tactile push-button: **`+ I CRAVED THIS AGAIN`** (or *"Resisted Temptation"*).
  * Tapping this button plays a heavy haptic vibration, flashes an increment animation, and updates the item's `cravings_resisted_count`.
  * **Reward:** When the user finally taps `KILL THE URGE`, the celebratory dialog announces:  
    *“You resisted this urge 14 separate times over 30 days. You won.”*
* **Schema Impact:** Add `cravings_resisted_count INTEGER DEFAULT 0` to `urge_items` table.

---

### Item 7: Legal, Privacy & Compliance
* **India DPDP Act (2023) & GDPR Compliance:**
  * TIDNB has the cleanest possible privacy profile because **zero user data leaves the device**.
  * No external telemetry, no advertising ID scrapers, no third-party financial aggregators.
  * No Apple App Tracking Transparency (ATT) prompt is required because zero tracking occurs.
* **Mandatory Legal Clauses:**
  1. **Non-Financial Advisory Disclaimer:** Explicit statement that TIDNB provides behavioral habit self-improvement tools, not certified investment, tax, or legal financial advice.
  2. **Local Storage Liability:** User is responsible for backing up their device; app developers do not store copies of user records.
  3. **Affiliate Disclosure:** Transparent statement that outbound rental links (SharePal/Rentomojo) may generate an affiliate commission.

---

### Item 8: App Support, Documentation & In-App Manifesto
* **In-App Manifesto & Rules Guide (Surface 2 / Settings):**
  * *Why No Bank Sync?* (Explaining privacy, zero-guilt philosophy, and high-ticket focus).
  * *What is a Freedom Day?* (Explaining the $R_{\text{hour}}$ and $R_{\text{day}}$ math).
  * *The 4 Verdict Stamps Explained* (Rules behind `EMI TRAP`, `DUST COLLECTOR`, etc.).
* **Support Channel:**
  * Minimalist `support@tidnb.app` mailto launcher.
  * Diagnostics export: Generates sanitized debug dump (app version, OS build, SQLite schema version) with all monetary values scrubbed.

---

### Item 9: Semantic Versioning & Database Migration Strategy
* **App Versioning Scheme:** `MAJOR.MINOR.PATCH+BUILD`
  * `1.0.0+1`: Initial public MVP release (Core 3 surfaces, local SQLite, deterministic engine).
  * `1.1.0+2`: Widgets + Share Sheet URL scraping + Social brag cards.
  * `1.2.0+3`: One-time TIDNB Pro lifetime IAP unlock + Ghost Portfolio PDF export.
* **Database Schema Migrations:**
  * Managed strictly in `TidnbDatabase` using incremental `version: 1 -> 2 -> 3` with programmatic `onUpgrade(db, oldVersion, newVersion)` blocks.
  * Never alter table destructively; always use `ALTER TABLE ... ADD COLUMN ...`.

---

## 3. Immediate Action Items & Research Roadmap

- [ ] **Sprint 1 (Behavioral & UX Refinements):**
  - Implement the **Urge Craving Resistance Counter** (`+ Resisted Again`) in `UrgeItem` and `VaultItemCard`.
  - Add **Settings & Machine Config** screen (replacing Profile).
  - Add in-app **Manifesto & FAQ** view.
- [ ] **Sprint 2 (Sharing & Data Ownership):**
  - Implement exportable **"Survived the Urge" Brag Cards** (rendered with `RepaintBoundary` to PNG).
  - Implement JSON database export/import for device backup.
- [ ] **Sprint 3 (Platform Expansion & Monetization):**
  - Spike iOS WidgetKit & Android Glance integration via `home_widget`.
  - Implement StoreKit 2 & Google Play Billing client integration for Lifetime Unlock.
