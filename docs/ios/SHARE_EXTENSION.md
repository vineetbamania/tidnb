# iOS Share Extension Integration Spec

## 1. Overview

On iOS, users share product URLs directly from Safari, Chrome, Amazon, or Flipkart to TIDNB using an iOS Share Extension (`ShareViewController`).

Because launching a full Flutter runtime inside an iOS Share Extension can exceed iOS memory limits (often capped at 30MB for extensions), TIDNB employs a lightweight native Swift bridge or App Group handoff.

---

## 2. Architecture & App Group Handoff

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Safari as Safari / Amazon App
    participant Ext as iOS Share Extension (Swift)
    participant Group as App Group (UserDefaults / SQLite)
    participant TIDNB as Flutter Main App

    User->>Safari: Tap Share -> TIDNB
    Safari->>Ext: Launch ShareViewController
    Ext->>Ext: Extract URL from NSItemProvider
    Ext->>Group: Write pending URL to shared container
    Ext->>Safari: Dismiss extension & open tidnb://share
    Safari->>TIDNB: Deep link opens main app
    TIDNB->>Group: Read pending URL & clear entry
    TIDNB->>User: Display Surface 3 (15-Sec Logging Modal)
```

---

## 3. Configuration Steps

### 3.1 App Group Setup
1. In Apple Developer Portal, create App Group `group.com.tidnb.app`.
2. Enable App Groups in:
   - Runner Target (`Runner.entitlements`)
   - ShareExtension Target (`ShareExtension.entitlements`)

### 3.2 URL Scheme
Declare custom URL scheme `tidnb` in `ios/Runner/Info.plist`:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>tidnb</string>
        </array>
    </dict>
</array>
```

### 3.3 ShareViewController Implementation (Swift)
```swift
import UIKit
import Social
import UniformTypeIdentifiers

class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        extractUrlAndRedirect()
    }

    private func extractUrlAndRedirect() {
        guard let item = extensionContext?.inputItems.first as? NSExtensionItem,
              let attachments = item.attachments else {
            extensionContext?.completeRequest(returningItems: nil)
            return
        }

        for provider in attachments {
            if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] (item, error) in
                    if let url = item as? URL {
                        self?.saveAndOpen(url: url)
                    }
                }
                return
            }
        }
    }

    private func saveAndOpen(url: URL) {
        let defaults = UserDefaults(suiteName: "group.com.tidnb.app")
        defaults?.set(url.absoluteString, forKey: "pendingSharedUrgeUrl")
        
        let customUrl = URL(string: "tidnb://share")!
        var responder: UIResponder? = self
        while responder != nil {
            if let application = responder as? UIApplication {
                application.open(customUrl, options: [:], completionHandler: nil)
                break
            }
            responder = responder?.next
        }
        self.extensionContext?.completeRequest(returningItems: nil)
    }
}
```
