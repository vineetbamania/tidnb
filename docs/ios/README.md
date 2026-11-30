# TIDNB iOS Architecture & Setup

This directory contains the iOS platform documentation, engineering standards, and native integration specs for **Things I Did Not Buy (TIDNB)**.

---

## 1. Technical Environment

- **Minimum Deployment Target:** iOS 15.0+
- **Xcode Version:** 15.x / 16.x
- **Language:** Swift 5.9+ / Objective-C runtime bridges
- **Architecture:** `arm64` (Apple Silicon & modern physical devices)
- **Dependency Management:** CocoaPods (`Podfile`) & Swift Package Manager (SPM)

---

## 2. Directory Structure

```
ios/
├── Runner/
│   ├── AppDelegate.swift      # Main application delegate
│   ├── Info.plist             # App permissions & configuration
│   ├── Assets.xcassets        # App icons & brutalist launch assets
│   └── Base.lproj/            # Storyboards
├── Runner.xcodeproj/          # Project settings
├── Runner.xcworkspace/        # Workspace file
├── Flutter/                   # Generated Flutter build configs
└── Podfile                    # CocoaPods spec
```

---

## 3. Platform Integrations

1. **Share Extension (`NSExtension`):** Native iOS Share Extension enabling users to share links directly from Safari, Amazon, or social apps into TIDNB without launching the full Flutter engine immediately.
2. **Haptic Feedback:** `UIImpactFeedbackGenerator(style: .heavy)` and `UINotificationFeedbackGenerator` for tactile stamp actions.
3. **Local Notifications:** `UNUserNotificationCenter` handling daily 9:30 PM reminder without remote push server requirements.
4. **Local Storage:** SQLite (`sqflite`) stored in `ApplicationSupportDirectory` or an App Group shared container.

---

## 4. Key Documentation Links

- [iOS Standards](file:///Users/garimabamania/Work/Apps/tidnb/docs/ios/STANDARDS.md)
- [Share Extension Specification](file:///Users/garimabamania/Work/Apps/tidnb/docs/ios/SHARE_EXTENSION.md)
- [Release & App Store Deployment](file:///Users/garimabamania/Work/Apps/tidnb/docs/ios/RELEASE.md)
