# Prepared for when R8 minification is enabled (currently OFF — see
# build.gradle's `minifyEnabled false`). No physical/emulator device was
# available during this build session to verify runtime behavior after
# obfuscation, so shipping unminified was the verifiable choice. Flip
# minifyEnabled/shrinkResources to true only after installing the resulting
# APK on a real device and exercising every feature area (see
# docs/manual_test_checklist.md).

# Firebase (Auth/Firestore) — plugins bundle their own consumer-rules.pro
# via AGP, but keep the models explicitly in case a future version doesn't.
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Play Core (Flutter's deferred-components support references it even
# when unused) — silence the missing-class warning rather than keep it.
-dontwarn com.google.android.play.core.**

# mobile_scanner / ML Kit barcode scanning
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Freezed-generated models are plain Dart, not Java — no keep rules needed
# on that side; this file only concerns the embedded Android/Kotlin layer.
