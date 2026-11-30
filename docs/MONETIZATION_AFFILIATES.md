# TIDNB Monetization & Ethical Affiliate Architecture

**Things I Did Not Buy (TIDNB)**  
*India-First, Low-Overhead, High-Trust Monetization*

---

## 1. The Strategy: "Prove Value Before Asking"

Most personal finance apps fail in price-sensitive markets (such as India) because they charge recurring upfront subscriptions (\$4.99/mo or ₹299/mo) before delivering demonstrable value.

TIDNB inverts this pattern:
1. **Free Pilot Tier (Up to 5 Concurrent Vaults):** Users experience zero friction, zero ads, and full access to the deterministic engine, Ghost Portfolio, PDF slip export, and Trophy Brag Cards.
2. **Value Proof:** Users see real rupees saved, Freedom Days won, and their **Monthly Ghost Portfolio** wealth projection before encountering any upgrade prompt.
3. **Pay-Out-Of-Savings Unlock:** Once a user manages >5 concurrent cooling-off vaults or chooses to support local-first development from Settings, they can unlock **TIDNB Pro Lifetime** (fallback display `₹1,999`, localized automatically via StoreKit / Google Play Billing).

---

## 2. Revenue Streams

### Stream 1: TIDNB Pro Lifetime Unlock (**Shipped in v1.0**)
- **Model:** One-time non-consumable In-App Purchase (`tidnb_pro_lifetime`) via Google Play Billing / Apple StoreKit.
- **Trigger:** When user attempts to exceed **5 active cooling-off vaults** simultaneously on Free Pilot, or taps **UNLOCK PRO** inside Machine Config ([`SettingsScreen`](file:///Users/garimabamania/Work/Apps/tidnb/lib/presentation/settings/settings_screen.dart)).
- **Shipped Scope (v1.0):**
  - Unlimited active cooling-off vaults (lifts the 5-vault Free Pilot cap).
  - Offline/cached purchase restoration backed by store verification + cryptographic receipt tag consistency check.
- **Post-MVP Roadmap:**
  - Deep Impulse Pattern Insights breakdowns beyond local baseline insights.
  - Custom Freedom Clock targets (e.g., "Quit toxic job by September").
  - Tiered Pro export gates if introduced in future releases.

### Stream 2: "Rent Before You Regret" Affiliate Hooks (**Post-MVP Roadmap — Not Shipped in v1.0**)
- **Planned Trigger:** When an urge receives a `DUST COLLECTOR` stamp (e.g., ₹2,50,000 camera or ₹60,000 console).
- **Planned UX Treatment:** Non-intrusive card below the Cost-Per-Use breakdown:
  > *"Only need this for a weekend trip? Rent it instead of spending ₹2,50,000."*
- **Affiliate Link Protocol:** Sanitized outgoing links with zero cookie fingerprinting or personal baseline transmission.

### Stream 3: High-Intent Wealth Lock-In Referrals (**Post-MVP Roadmap — Not Shipped in v1.0**)
- **Planned Trigger:** Only when a user permanently kills a major urge (e.g., taps "Kill Urge" on a ₹1,00,000 purchase).
- **Planned UX Treatment:**
  > *"You just kept ₹1,00,000 in your pocket. Consider moving it into a liquid fund or high-yield FD before the urge returns."*
- **Status:** Intentionally excluded from v1.0 to maintain strict zero-network runtime purity (`tidnb` makes zero outgoing HTTP calls).

---

## 3. Privacy & Anti-Greed Principles

1. **No Data Monetization:** User financial profiles are never brokered, aggregated, or sold to lending partners or credit bureaus.
2. **No Predatory Loans:** TIDNB will **never** display personal loan or credit card offers in-app.
3. **Ethical Alignment:** We only earn when the user chooses restraint over impulse.
