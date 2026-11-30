# iOS Share Extension Integration Spec

## 1. Overview

On iOS, users share product URLs directly from Safari, Chrome, Amazon, or Flipkart to TIDNB using the native `TidnbShareExtension` (`ShareViewController`).

Because launching a full Flutter runtime inside an iOS Share Extension can exceed iOS extension memory limits (~120MB or lower depending on OS version), TIDNB uses a lightweight native Swift extension with an App Group `UserDefaults` handoff.

---

## 2. Architecture & App Group Handoff

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Safari as Safari / Amazon App
    participant Ext as TidnbShareExtension (Swift)
    participant Group as App Group (group.com.tidnb.tidnb)
    participant TIDNB as Flutter Main App

    User->>Safari: Tap Share -> TIDNB
    Safari->>Ext: Launch ShareViewController
    Ext->>Ext: Extract UTType.url / UTType.plainText
    Ext->>Group: Save text under pendingSharedUrgeUrl
    Ext->>Safari: Open tidnb://share & completeRequest
    Safari->>TIDNB: Deep link launches or resumes app
    TIDNB->>Group: consumeInitialSharedText (reads & clears key)
    TIDNB->>TIDNB: ShareUrlSanitizer (https:// only, strips tracking)
    TIDNB->>User: Display Surface 3 (15-Sec Logging Modal)
```

---

## 3. Configuration Steps

### 3.1 App Group Setup
1. App Group identifier: `group.com.tidnb.tidnb`.
2. Enabled on all three targets:
   - `Runner` (`ios/Runner/Runner.entitlements`)
   - `TidnbWidgetsExtension` (`ios/TidnbWidgetsExtension/TidnbWidgetsExtension.entitlements`)
   - `TidnbShareExtension` (`ios/TidnbShareExtension/TidnbShareExtension.entitlements`)

### 3.2 URL Scheme
Custom URL scheme `tidnb` declared in [`ios/Runner/Info.plist`](file:///Users/garimabamania/Work/Apps/tidnb/ios/Runner/Info.plist):
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>com.tidnb.tidnb</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>tidnb</string>
        </array>
    </dict>
</array>
```

### 3.3 ShareViewController Implementation (Swift)
Implemented in [`ios/TidnbShareExtension/ShareViewController.swift`](file:///Users/garimabamania/Work/Apps/tidnb/ios/TidnbShareExtension/ShareViewController.swift):
- Extracts `UTType.url` or `UTType.plainText` safely without force-unwraps (`!`).
- Writes the payload to `UserDefaults(suiteName: "group.com.tidnb.tidnb")` under `pendingSharedUrgeUrl`.
- Opens `tidnb://share` via responder chain selector (`openURL:`) compatible with `APPLICATION_EXTENSION_API_ONLY = YES`, then calls `extensionContext?.completeRequest(returningItems: nil)`.
- Main app reads and clears `pendingSharedUrgeUrl` via `com.tidnb.tidnb/share_intent` (`consumeInitialSharedText`) in [`AppDelegate.swift`](file:///Users/garimabamania/Work/Apps/tidnb/ios/Runner/AppDelegate.swift) and [`TidnbApp`](file:///Users/garimabamania/Work/Apps/tidnb/lib/app/app.dart).
