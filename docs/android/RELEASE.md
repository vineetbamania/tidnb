# Android Release & Deployment Guide

This guide details the procedure for generating production Android Application Bundles (`.aab`) and releasing TIDNB to the Google Play Store.

---

## 1. Prerequisites

1. **Java Development Kit (JDK):** Version 17.
2. **Flutter SDK:** Version 3.14+ (Dart 3.x).
3. **Android Keystore:** A valid `.jks` or `.keystore` file for signing release builds.

---

## 2. Keystore Setup & `key.properties`

Create a file at `android/key.properties` (never commit this file to git):

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=tidnb-release
storeFile=../tidnb-release-key.jks
```

Verify that `android/.gitignore` excludes:
```
key.properties
*.jks
*.keystore
```

---

## 3. Build Configuration (`android/app/build.gradle.kts`)

Ensure the release signing configuration reads from `key.properties`:

```kotlin
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

---

## 4. Build Commands

Run the sanity check first:
```bash
flutter analyze
flutter test
```

Generate the signed Android App Bundle (AAB):
```bash
flutter build appbundle --release
```

The output bundle will be located at:
`build/app/outputs/bundle/release/app-release.aab`

---

## 5. Play Console Checklist

- [ ] Complete Google Play Data Safety form: Declare **zero data collection** (all financial data stays on-device).
- [ ] Financial features declaration: State that TIDNB is a habit/restraint tool, not a lending or regulated financial transaction app.
- [ ] Upload `.aab` to Internal Testing track for validation on physical devices.
