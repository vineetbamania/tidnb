# Android Share Sheet Integration Spec

## 1. Overview

One of TIDNB's core conversion hooks is the **15-Second OS-Level Share Sheet**. When a user browses Amazon, Flipkart, or a high-ticket e-commerce site and feels an urge to buy, they tap the browser's or app's native **Share** icon and select **TIDNB**.

The app receives the shared link, sanitizes the URL, parses product details or pre-fills the logging sheet, and drops the user directly into Surface 3 (the 15-Second Logging Bottom Modal).

---

## 2. Android Manifest Configuration

Add the following intent filter inside `<activity android:name=".MainActivity">` in `android/app/src/main/AndroidManifest.xml`:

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
    C --> D["Sanitize URL & strip tracking query params"]
    D --> E["Forward to Flutter via MethodChannel / EventChannel"]
    E --> F["TidnbController opens Surface 3 Logging Sheet"]
    F --> G["Item price & title scraped/prefilled"]
    G --> H["User selects 2 taps: Usage Frequency & Payment Mode"]
    H --> I["Deterministic Engine evaluates & locks in Vault"]
```

---

## 4. MethodChannel Contract

- **Channel Name:** `com.tidnb.app/share`
- **Method:** `getInitialSharedText` -> returns `String?`
- **Event Stream:** `onSharedTextReceived` -> emits `String` when app is already in memory via `onNewIntent`.

---

## 5. URL Sanitization Rules

Before processing the URL:
1. Strip tracking tokens: `utm_source`, `utm_medium`, `tag`, `ref_`, `aff_id`.
2. Extract product ID or canonical product page URL.
3. Validate protocol: Allow only `https://`.
