# Flutter engine
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# App package (Java/Kotlin classes apenas)
-keep class com.gestorcezinha.bar_manager.** { *; }

# Play Core missing classes (Flutter deferred components references)
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

