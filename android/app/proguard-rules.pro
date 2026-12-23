# Flutter ProGuard / R8 Rules for Maha Pharmacy
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep annotations, signatures, and inner classes
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Third party warnings suppression
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
-dontwarn java.lang.invoke.**
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# Suppress harmless warnings for missing optional SDKs in plugins
-ignorewarnings

# Geolocator & Google Play Services Location
-keep class com.baseflow.geolocator.** { *; }
-keep class com.google.android.gms.location.** { *; }
