# Android Share Sheet Integration Spec

## 1. Overview

One of TIDNB's core conversion hooks is the **15-Second OS-Level Share Sheet**. When a user browses Amazon, Flipkart, or a high-ticket e-commerce site and feels an urge to buy, they tap the browser's or app's native **Share** icon and select **TIDNB**.

The app receives the shared text/URL, strips tracking query parameters on-device (zero HTTP calls), extracts a suggested item title from URL slugs or share text prefixes, and opens Surface 3 (the 15-Second Logging Bottom Modal).

---

## 2. Android Manifest Configuration

Add the following intent filter inside `<activity android:name=".MainActivity">` in [`AndroidManifest.xml`](file:///Users/garimabamania/Work/Apps/tidnb/android/app/src/main/AndroidManifest.xml):

```xml
<intent-filter>
    <action android:name="android.intent.action.SEND" />
    <category android:name="android.intent.category.DEFAULT" />
    <data android:mimeType="text/plain" />
</intent-filter>
```

Set launch mode to avoid duplicate instances:
```xml
android:launchMode="singleTask"
```

---

## 3. Intent Handling Flow

```mermaid
flowchart TD
    A["User on Amazon / Flipkart"] -->|"Taps Share -> TIDNB"| B["Android OS launches/notifies MainActivity"]
    B --> C["Kotlin MainActivity extracts Intent.EXTRA_TEXT"]
    C --> D["Forward to Flutter via com.tidnb.tidnb/share_intent"]
    D --> E["ShareUrlSanitizer validates https:// & strips tracking params offline"]
    E --> F["TidnbApp opens Surface 3 LogUrgeSheet"]
    F --> G["URL badge & slug-derived title prefilled locally (0 network calls)"]
    G --> H["User enters price & taps Frequency + Payment Mode"]
    H --> I["TidnbEngine evaluates & locks in Vault"]
```

---

## 4. MethodChannel Contract

- **Channel Name:** `com.tidnb.tidnb/share_intent`
- **Flutter -> Native Method:** `consumeInitialSharedText` -> returns and clears pending `String?` from cold start.
- **Native -> Flutter Method:** `onSharedText` -> pushes `String` when app is already in memory via `onNewIntent`.

---

## 5. URL Sanitization Rules

Implemented in [`ShareUrlSanitizer`](file:///Users/garimabamania/Work/Apps/tidnb/lib/core/utils/share_url_sanitizer.dart) before displaying or saving a link:
1. Validate protocol: Allow only `https://` URLs with valid authority (`http://` and custom schemes are rejected).
2. Strip tracking tokens: `utm_*`, `pf_rd_*`, `pd_rd_*`, `aff_id`, `affiliate`, `affiliate_id`, `tag`, `ref`, `ref_`, `referrer`, `fbclid`, `gclid`, `dclid`, `yclid`, `mc_cid`, `mc_eid`, `igshid`, `si`, `smid`, `psc`, `sprefix`, `crid`, `dib`, `dib_tag`, `srsltid`.
3. Extract readable item title offline from share text prefix or URL path slug.
