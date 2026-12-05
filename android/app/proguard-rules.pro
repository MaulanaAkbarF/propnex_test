# Flutter Engine, Embedding & Plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

# MainActivity - Pertahankan seluruh kelas dan method agar tidak di-obfuscate oleh R8
-keep class com.maulana.boilerplate2026.boilerplates.MainActivity {
    public *;
    protected *;
    native <methods>;
}

# freeRASP (Talsec) - Pertahankan native JNI methods
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}

# Pertahankan MethodChannel handler agar tidak di-strip
-keep class io.flutter.plugin.common.MethodChannel { *; }
-keep class io.flutter.plugin.common.MethodChannel$MethodCallHandler { *; }

# Ganti nama file sumber untuk menyulitkan reverse engineering
-renamesourcefileattribute SourceFile
-keepattributes SourceFile,LineNumberTable

# Hapus semua pemanggilan logging di release build
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}

# Hapus assertion di release
-assumenosideeffects class java.lang.AssertionError {
    <init>(...);
}