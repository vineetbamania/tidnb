# Flutter wrapper & plugin engine classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# TIDNB native entry points, widget providers, receivers & remote views service
-keep class com.vineetbamania.tidnb.** { *; }

# Keep @Keep annotated members from Flutter/AndroidX plugins (e.g. Google Play Billing)
-keep class * {
    @androidx.annotation.Keep <fields>;
    @androidx.annotation.Keep <methods>;
}
-keepclassmembers class * {
    @androidx.annotation.Keep <fields>;
    @androidx.annotation.Keep <methods>;
}
-keep class com.android.billingclient.** { *; }
