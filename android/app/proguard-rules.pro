# Flutter ProGuard Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }

# Isar ProGuard Rules
-keep class io.isar.** { *; }
-keep class * implements io.isar.IsarLink { *; }
-keep class * implements io.isar.IsarCollection { *; }

# Google ML Kit ProGuard Rules
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_** { *; }

# Ignore missing Play Core Split Install references in Flutter engine
-dontwarn com.google.android.play.core.**

# Ignore missing ML Kit text recognition engines not bundled or used
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Telephony Keep Rules
-keep class com.shirthik.telephony.** { *; }

# Share Plus Keep Rules
-keep class class.dev.flutter.plugins.share_plus.** { *; }

# Permission Handler Keep Rules
-keep class com.baseflow.permissionhandler.** { *; }

# Flutter Local Notifications Keep Rules
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.firebase.messaging.** { *; }
-dontwarn com.google.firebase.messaging.**
