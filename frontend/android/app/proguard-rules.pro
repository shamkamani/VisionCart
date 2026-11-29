# Flutter — keep all Flutter wrapper classes
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }

# ARCore
-keep class com.google.ar.** { *; }
-dontwarn com.google.ar.**

# Sceneform (gorisse fork)
-keep class com.google.ar.sceneform.** { *; }
-dontwarn com.google.ar.sceneform.**
-keep class com.gorisse.thomas.sceneform.** { *; }
-dontwarn com.gorisse.thomas.sceneform.**

# Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Stripe
-keep class com.stripe.android.** { *; }
-dontwarn com.stripe.android.**
-keep class com.flutter.stripe.** { *; }

# Dio / OkHttp (used internally by some Flutter plugins)
-dontwarn okhttp3.**
-dontwarn okio.**

# Hive
-keep class * extends com.google.protobuf.GeneratedMessageLite { *; }

# flutter_secure_storage
-keep class androidx.security.crypto.** { *; }

# Kotlin stdlib
-dontwarn kotlin.**
-keep class kotlin.** { *; }
-keepclassmembers class kotlin.Metadata { *; }

# General: keep all classes referenced by name via reflection
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception