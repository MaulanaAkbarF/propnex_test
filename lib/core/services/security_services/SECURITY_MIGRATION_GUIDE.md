# 🛡️ Panduan Migrasi Fitur Keamanan Anti-Hooking ke Proyek Baru

> **Dokumen ini adalah rujukan tunggal** untuk memindahkan seluruh sistem pertahanan anti-hooking, anti-tampering, dan runtime application self-protection (RASP) dari boilerplate ini ke proyek Flutter baru/asli.

---

## 📑 Daftar Isi
1. [Daftar Berkas Terkait Keamanan](#1-daftar-berkas-terkait-keamanan)
2. [Prasyarat Dependensi & Kredensial](#2-prasyarat-dependensi--kredensial)
   - [2.1 Dependencies (`pubspec.yaml`)](#21-dependencies-pubspecyaml)
   - [2.2 Kredensial, Hash Sertifikat & Fallback SSL (`lib/gitignore.dart`)](#22-kredensial-hash-sertifikat--fallback-ssl-libgitignoredart)
3. [Panduan Sisi Android Native](#3-panduan-sisi-android-native)
   - [3.1 Native C++ Watchdog (`security_check.cpp` & `CMakeLists.txt`)](#31-native-c-watchdog-security_checkcpp--cmakeliststxt)
   - [3.2 Konfigurasi Maven Repository Talsec (`android/build.gradle.kts`)](#32-konfigurasi-maven-repository-talsec-androidbuildgradlekts)
   - [3.3 Android Build Configuration, CMake & Keystore Signing (`app/build.gradle.kts` & `key.properties`)](#33-android-build-configuration-cmake--keystore-signing-appbuildgradlekts--keyproperties)
   - [3.4 Activity & MethodChannel (`MainActivity.kt`)](#34-activity--methodchannel-mainactivitykt)
   - [3.5 Network Security Config (`network_security_config.xml`)](#35-network-security-config-network_security_configxml)
   - [3.6 Manifest (`AndroidManifest.xml`)](#36-manifest-androidmanifestxml)
   - [3.7 Obfuskasi R8 / ProGuard (`proguard-rules.pro`)](#37-obfuskasi-r8--proguard-proguard-rulespro)
4. [Panduan Sisi iOS Native](#4-panduan-sisi-ios-native)
   - [4.1 `AppDelegate.swift` & `NativeIOSSecurity`](#41-appdelegateswift--nativeiossecurity)
   - [4.2 Konfigurasi `Info.plist`](#42-konfigurasi-infoplist)
5. [Panduan Sisi Dart & Flutter](#5-panduan-sisi-dart--flutter)
   - [5.1 Layanan freeRASP (`freerasp_service.dart`)](#51-layanan-freerasp-freerasp_servicedart)
   - [5.2 Layanan Keamanan Native (`native_security_service.dart`)](#52-layanan-keamanan-native-native_security_servicedart)
   - [5.3 Fallback & Dynamic SSL Pinning (`http_config.dart`)](#53-fallback--dynamic-ssl-pinning-http_configdart)
   - [5.4 State Management & Pendaftaran Provider (`security_provider.dart`)](#54-state-management--pendaftaran-provider-security_providerdart)
   - [5.5 Inisialisasi Startup (`init_base_configuration.dart`)](#55-inisialisasi-startup-init_base_configurationdart)
   - [5.6 Dependensi Fungsi Pembantu & Penyesuaian Mandiri (*Decoupling*)](#56-dependensi-fungsi-pembantu--penyesuaian-mandiri-decoupling)
6. [Checklist Pengujian & Verifikasi](#6-checklist-pengujian--verifikasi)

---

## 1. Daftar Berkas Terkait Keamanan

Saat memindahkan ke proyek baru, pastikan seluruh berkas berikut disalin dan disesuaikan:

```
├── android/
│   ├── build.gradle.kts                                           # Maven repository Talsec (freeRASP)
│   ├── key.properties.example                                     # Template konfigurasi keystore rilis
│   └── app/
│       ├── build.gradle.kts                                       # CMake, signingConfigs (release key.properties), ProGuard
│       ├── proguard-rules.pro                                     # Rule obfuskasi ProGuard hardened
│       └── src/main/
│           ├── AndroidManifest.xml                                # Permissions & network security config
│           ├── cpp/
│           │   ├── CMakeLists.txt                                 # Build script C++ CMake
│           │   └── security_check.cpp                             # Watchdog native C++ (anti-hooking, Frida, Flutter engine, Magisk)
│           ├── kotlin/.../MainActivity.kt                         # MethodChannel handler & FLAG_SECURE
│           └── res/xml/network_security_config.xml                # Anti cleartext & system CA only
│
├── ios/
│   └── Runner/
│       ├── AppDelegate.swift                                      # Native iOS security (NativeIOSSecurity, anti-ptrace, inline hook)
│       └── Info.plist                                             # URL Schemes untuk deteksi Cydia/Sileo
│
└── lib/
    ├── gitignore.dart                                             # Secrets, certificate hashes & fallback SSL pinning
    ├── init_base_configuration.dart                               # Inisialisasi security saat cold start
    └── core/
        ├── services/
        │   ├── http_services/
        │   │   └── http_config.dart                               # SSL Pinning dengan remote config + local fallback
        │   └── security_services/
        │       ├── freerasp_service.dart                          # freeRASP implementation
        │       ├── native_security_service.dart                   # Challenge-response & device compromise check
        │       └── SECURITY_MIGRATION_GUIDE.md                    # File panduan ini
        └── state_management/providers/_settings/
            └── security_provider.dart                             # Provider untuk secure mode & integrity verify
```

---

## 2. Prasyarat Dependensi & Kredensial

### 2.1 Dependencies (`pubspec.yaml`)
Pastikan package berikut tersedia di proyek target:
```yaml
dependencies:
  ffi: ^latest_version                  # Direct Dart FFI ke native C++/Swift
  freerasp: ^latest_version              # RASP (Talsec)
  crypto: ^latest_version                # Hashing & HMAC
  http_certificate_pinning: ^latest_version # SSL Pinning
  flutter_secure_storage: ^latest_version   # Hardware-backed Keystore/Keychain
```

### 2.2 Kredensial, Hash Sertifikat & Fallback SSL (`lib/gitignore.dart`)
> 📌 **Catatan Boilerplate:** Pada boilerplate dasar, variabel hash sertifikat dan fallback SSL sengaja dikosongkan agar proses prototyping dan development tidak terblokir. Saat diimplementasikan ke **proyek asli**, variabel-variabel ini **wajib diisi**.

Isi variabel berikut di `lib/gitignore.dart`:
```dart
const String googleMapsApiKey = "API_KEY_ANDA";
const String freeraspWatcherEmail = "keamanan@domainanda.com"; // Email penerima alert ancaman Talsec
const String freeraspSha256Base64GercepinRelease = "BASE64_SHA256_RELEASE_KEYSTORE"; // Dari signing key rilis
const String freeraspSha256Base64Debug = "BASE64_SHA256_DEBUG_KEYSTORE"; // Dari debug.keystore
const String iosTeamId = "APPLE_TEAM_ID"; // 10 digit Apple Team ID
```

> **Cara mengambil SHA-256 Base64 Keystore:**
> ```bash
> keytool -list -v -keystore <keystore-file> -alias <alias-name> | grep SHA256:
> # Ambil nilai HEX SHA256, lalu konversikan ke Base64 (bukan format hex berkolon).
> ```

---

## 3. Panduan Sisi Android Native

### 3.1 Native C++ Watchdog (`security_check.cpp` & `CMakeLists.txt`)

Salin folder `android/app/src/main/cpp/` ke proyek baru. Lakukan penyesuaian wajib di `security_check.cpp`:

1. **Dynamic JNI Registration & Nama Kelas (`JNI_OnLoad`):**
   Implementasi JNI didaftarkan secara dinamis via `JNI_OnLoad` (`env->RegisterNatives`) menggunakan string terenkripsi saat kompilasi (`makeObf`). Hal ini menyembunyikan simbol fungsi dari tabel ekspor ELF biner (`nm -D libsecurity_check.so`) agar tidak mudah dianalisis penyerang.
   Ubah target kelas pada konstanta obfuscated:
   ```cpp
   // Sesuaikan dengan package dan nama Activity proyek baru:
   static constexpr auto kMainActivityClass = makeObf("com/perusahaan/app/MainActivity");
   ```
   Serta sesuaikan nama fungsi fallback `Java_<nama_package>_<NamaActivity>_<namaFungsi>`:
   ```cpp
   Java_com_perusahaan_app_MainActivity_isSecurityCompromised
   Java_com_perusahaan_app_MainActivity_killProcessNative
   Java_com_perusahaan_app_MainActivity_securityChallenge
   ```

2. **Kunci Rahasia Challenge-Response:**
   Ubah konstanta obfuscated `kChallengeSecretKey` dengan string unik:
   ```cpp
   static constexpr auto kChallengeSecretKey = makeObf("KUNCI_RAHASIA_UNIK_PROYEK_ANDA_2026");
   ```
   > ⚠️ String ini diobfukasikan dengan XOR `0x5C`. Pastikan nilainya **sama persis** dengan de-obfuskasi di `native_security_service.dart` dan `AppDelegate.swift` (lihat Bagian 5.2).

3. **Direct Dart FFI Exports (`extern "C"`):**
   Fungsi-fungsi keamanan utama diekspor langsung dengan C-linkage dan visibilitas default agar dapat dipanggil langsung dari Dart AOT melalui `dart:ffi`:
   ```cpp
   extern "C" __attribute__((visibility("default"))) __attribute__((used))
   bool checkNativeSecurityFFI();

   extern "C" __attribute__((visibility("default"))) __attribute__((used))
   void killProcessNativeFFI();

   extern "C" __attribute__((visibility("default"))) __attribute__((used))
   int securityChallengeFFI(const char* nonce, int64_t timestamp, char* outBuffer, int maxBufferLen);
   ```
   > 💡 **Penting:** Atribut `__attribute__((visibility("default")))` wajib digunakan karena `app/build.gradle.kts` menggunakan flag `-fvisibility=hidden`. Tanpa atribut ini, simbol FFI akan disembunyikan oleh compiler dan gagal di-*lookup* oleh Dart.

4. **Fitur Deteksi Hooking Lanjutan yang Tersedia:**
   - **Inline Hook Detection (`isInlineHookPresent`):** Memeriksa byte pembuka (*prologue*) fungsi libc kritis (`open`, `read`, `ptrace`, `kill`, `connect`, `mprotect`, `mmap`) terhadap opcode *branch/jump trampoline* ARM64 (`0x14000000`, `LDR X16/X17`), ARM32, dan x86 yang diinjeksikan oleh Frida GumJS, SandHook, atau Dobby.
   - **Flutter Engine Memory Tampering Scan (`isFlutterEngineMemoryTampered`):** Memindai alokasi memori `/proc/self/maps` untuk segmen `libflutter.so` dan `libapp.so`. Jika segmen kode dieksekusi memiliki izin tulis `rwxp` (Read-Write-Execute), ini indikasi pasti bahwa Frida `Memory.protect` atau skrip *patching* (seperti bypass verifikasi TLS BoringSSL `ssl_verify_result`) sedang aktif.
   - **Memory RWX Scan (`isRwxMemoryPresent`):** Mendeteksi alokasi memori berizin `rwxp` di seluruh proses aplikasi.
   - **Port-Agnostic D-Bus Probe (`isFridaDbusPortOpen`):** Memindai semua listening port TCP di localhost (127.0.0.1) dan mengirim probe handshake autentikasi D-Bus (`\0AUTH\r\n`). Jika port merespons `REJECTED`, port tersebut dipastikan adalah Frida Server, meskipun penyerang mengubah port default ke port acak.
   - **Thread Name & Pipe Scan:** Memindai thread (`task/*/comm`) untuk nama `gmain`, `gum-js-loop`, `pool-frida`, `gdbus`, serta link di `/proc/self/fd` untuk pipa komunikasi Frida.
   - **Multi-Watchdog Heartbeat Liveness:** Tiga thread independen dengan pengecekan interval acak memverifikasi apakah salah satu thread dihentikan/di-freeze oleh debugger/Frida.

5. **Kalibrasi Integritas Mandiri .so (Self-Integrity CRC32):**
   - Secara default `sEnableSoIntegrityCheck = false` agar tidak mematikan aplikasi selama tahap pengembangan.
   - Saat rilis produksi, Anda dapat mengaktifkannya untuk mencegah binary patching pada `libsecurity_check.so`:
     1. Bangun APK rilis pertama kali.
     2. Ekstrak `libsecurity_check.so` dari APK (misal arsitektur `arm64-v8a`).
     3. Hitung CRC32 dari 4096 byte pertama.
     
     **PowerShell:**
     ```powershell
     $bytes = [System.IO.File]::ReadAllBytes("libsecurity_check.so")[0..4095]
     # Hitung CRC32 lalu konversikan ke hex 0x...
     ```
     
     **Bash/Python:**
     ```bash
     python3 -c "import zlib; data = open('libsecurity_check.so', 'rb').read(4096); print(hex(zlib.crc32(data)))"
     ```
     4. Masukkan hasil hex ke `kExpectedSoCrc32` dan ubah `sEnableSoIntegrityCheck = true`.

---

### 3.2 Konfigurasi Maven Repository Talsec (`android/build.gradle.kts`)

freeRASP (Talsec) memerlukan repositori Maven resmi Talsec untuk mengunduh artefak keamanan native Android (`TalsecSecurity`).

**Jika proyek menggunakan root `android/build.gradle.kts`:**
Tambahkan baris maven Talsec ke dalam blok `repositories`:
```kotlin
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://europe-west3-maven.pkg.dev/talsec-artifact-repository/freerasp") }
    }
}
```

**Jika proyek menggunakan Gradle 8+ modern (`android/settings.gradle.kts` dengan `dependencyResolutionManagement`):**
```kotlin
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://europe-west3-maven.pkg.dev/talsec-artifact-repository/freerasp") }
    }
}
```

---

### 3.3 Android Build Configuration, CMake & Keystore Signing (`app/build.gradle.kts` & `key.properties`)

Pada berkas `android/app/build.gradle.kts`, ada 3 hal utama yang **wajib dikonfigurasikan**:

#### 1. Konfigurasi CMake & Native Build (`externalNativeBuild`)
Agar biner C++ `libsecurity_check.so` otomatis dikompilasi oleh Gradle dan disematkan ke APK:
```kotlin
android {
    defaultConfig {
        // Sembunyikan semua simbol fungsi C++ agar tidak terlihat pada tabel ELF
        externalNativeBuild {
            cmake {
                cppFlags += "-fvisibility=hidden"
            }
        }
    }

    // Arahkan ke CMakeLists.txt di folder cpp
    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
            version = "3.22.1"
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}
```

#### 2. Konfigurasi Keystore Signing Otomatis (`key.properties`)
Pada boilerplate ini, konfigurasi `android/app/build.gradle.kts` telah dirancang agar **otomatis mendeteksi keberadaan file `key.properties`**:

1. **Salin Template Keystore:**
   Salin `android/key.properties.example` menjadi `android/key.properties`:
   ```bash
   cp android/key.properties.example android/key.properties
   ```
2. **Isi Kredensial Keystore Rilis Anda:**
   ```properties
   storePassword=password_keystore_rahasia
   keyPassword=password_key_rahasia
   keyAlias=alias_produksi_anda
   storeFile=../keystore/release-key.jks
   ```
3. **Mekanisme Otomatis di `build.gradle.kts`:**
   - Jika `android/key.properties` **ditemukan**, Gradle otomatis menggunakan signingConfig `release` dengan keystore asli.
   - Jika `android/key.properties` **tidak ditemukan** (misal saat cloning awal boilerplate), Gradle otomatis fallback ke `debug` signing agar build prototyping tidak error.

```kotlin
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

signingConfigs {
    create("release") {
        if (hasReleaseKey) {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }
}

buildTypes {
    getByName("release") {
        isMinifyEnabled = true
        isShrinkResources = true
        proguardFiles(
            getDefaultProguardFile("proguard-android-optimize.txt"),
            "proguard-rules.pro"
        )
        signingConfig = if (hasReleaseKey) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
    }
}
```

---

### 3.4 Activity & MethodChannel (`MainActivity.kt`)

Salin implementasi `MainActivity.kt` ke proyek baru. Pastikan:
1. **Pewarisan Kelas:**
   Gunakan `FlutterFragmentActivity` (bukan `FlutterActivity` biasa) agar kompatibel dengan autentikasi biometrik (`local_auth`) dan dialog native.
2. **Package Name & Load Library:**
   Muat library biner C++ `security_check` saat startup pada mode non-debug:
   ```kotlin
   package com.perusahaan.app // Sesuaikan dengan namespace aplikasi Anda

   class MainActivity : FlutterFragmentActivity() {
       companion object {
           init {
               if (!BuildConfig.DEBUG) {
                   try {
                       System.loadLibrary("security_check")
                   } catch (e: Throwable) {
                       e.printStackTrace()
                   }
               }
           }
       }
   ```
3. **Handler MethodChannel (`com.gercepin.security/channel`) vs FFI:**
   - **`"setSecureMode"` (MethodChannel):** Menerapkan/menghapus `WindowManager.LayoutParams.FLAG_SECURE` pada window. Tetap menggunakan MethodChannel karena memerlukan referensi ke instance `Window`/`Activity` Android.
   - **`"killProcess"` (MethodChannel fallback):** Memanggil `killProcessNative()`, `Process.killProcess()`, dan `exitProcess(1)`.
   - **Pengecekan Kompromi & Integritas Native (Direct Dart FFI):** Pemeriksaan `isDeviceCompromised()` dan `verifyNativeIntegrity()` dialihkan langsung via Direct Dart FFI (`dart:ffi`) ke biner C++ (`libsecurity_check.so`). Jalur ini melewati lapisan Java/Kotlin ART sepenuhnya, sehingga skrip Frida yang meng-hook method Java `MainActivity.isSecurityCompromised` akan menjadi sia-sia.

---

### 3.5 Network Security Config (`network_security_config.xml`)

Salin file `android/app/src/main/res/xml/network_security_config.xml`.
- **Fungsi:** Memblokir seluruh traffic HTTP non-SSL (`cleartextTrafficPermitted="false"`) dan hanya menerima sertifikat dari CA sistem resmi pada build rilis (menangkal interception oleh user-installed proxy CA seperti Charles Proxy, HTTP Toolkit, Mitmproxy, Burp Suite).

---

### 3.6 Manifest (`AndroidManifest.xml`)

Tambahkan atribut dan izin keamanan pada `android/app/src/main/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.DETECT_SCREEN_CAPTURE" />
    <uses-permission android:name="android.permission.DETECT_SCREEN_RECORDING" />

    <application
        ...
        android:extractNativeLibs="true"
        android:allowBackup="false"
        android:usesCleartextTraffic="false"
        android:networkSecurityConfig="@xml/network_security_config">
```

---

### 3.7 Obfuskasi R8 / ProGuard (`proguard-rules.pro`)

Salin file `android/app/proguard-rules.pro`. Sesuaikan nama package pada target class:
```pro
# Flutter Engine, Embedding & Plugins (Wajib dipertahankan agar tidak blank hitam di mode release)
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

# MainActivity - Pertahankan seluruh kelas dan method agar tidak di-obfuscate oleh R8
-keep class com.perusahaan.app.MainActivity {
    public *;
    protected *;
    native <methods>;
}
```

> ⚠️ **Catatan Penting:** Jangan gunakan `-repackageclasses ''` karena akan memindahkan kelas internal Flutter Engine ke root package dan merusak pencarian JNI C++ runtime (`libflutter.so`), yang berakibat aplikasi gagal memuat engine Flutter dan hanya menampilkan layar blank hitam.


---

## 4. Panduan Sisi iOS Native

### 4.1 `AppDelegate.swift` & `NativeIOSSecurity`

Implementasi iOS di boilerplate ini telah diperkuat dengan:
1. **Obfuskasi Byte-Level Kunci Rahasia:**
   Kunci challenge-response disimpan sebagai array byte yang di-mask dengan XOR `0x5C` dan didekode saat runtime, sehingga tidak dapat diekstrak sebagai string ASCII plaintext via `strings` pada Mach-O binary.
2. **Isolasi Runtime Swift (`fileprivate struct NativeIOSSecurity`):**
   Seluruh fungsi pemeriksaan keamanan diisolasi di luar `@objc class AppDelegate`. Hal ini mencegah penyerang meng-hook atau mem-bypass pemeriksaan melalui Objective-C runtime method swizzling atau skrip Frida `ObjC.classes.AppDelegate['- performSecurityChecks']`.
3. **Anti-Debugging `ptrace(PT_DENY_ATTACH)`:**
   Pada mode non-debug, aplikasi memanggil `ptrace(31, 0, nil, 0)` secara dinamis via `dlsym`. Jika debugger (seperti LLDB atau Frida) mencoba me-attach, kernel Darwin akan langsung mematikan aplikasi dengan segmentasi sinyal.
4. **Deteksi Inline Hooking Mach-O ARM64 (`isCriticalSyscallHooked`):**
   Memeriksa prologue instruksi fungsi-fungsi penting (`exit`, `abort`, `sysctl`, `connect`) terhadap opcode trampoline Frida Interceptor (`0x58000050`, `0xd61f0200`, `0x14000000`).
5. **Background Watchdog Timer:**
   `DispatchSourceTimer` berjalan setiap 7 detik di antrean background untuk memantau keberadaan Frida, jailbreak, dylib injection, dan hook secara berkelanjutan.
6. **Direct Dart FFI Exports (`@_cdecl`):**
   Fungsi-fungsi keamanan diekspor langsung ke tabel biner Mach-O menggunakan anotasi Swift `@_cdecl`:
   ```swift
   @_cdecl("checkNativeSecurityFFI")
   public func checkNativeSecurityFFI() -> Bool

   @_cdecl("killProcessNativeFFI")
   public func killProcessNativeFFI()

   @_cdecl("securityChallengeFFI")
   public func securityChallengeFFI(noncePtr: UnsafePointer<CChar>?, timestamp: Int64, outBuffer: UnsafeMutablePointer<CChar>?, maxBufferLen: Int32) -> Int32
   ```
   Dart FFI dapat mengakses fungsi ini langsung via `DynamicLibrary.process()` tanpa melalui Objective-C runtime atau MethodChannel.

---

### 4.2 Konfigurasi `Info.plist`

Tambahkan scheme URL Cydia & Sileo ke `ios/Runner/Info.plist`:
```xml
<key>LSApplicationQueriesSchemes</key>
<array>
   <string>cydia</string>
   <string>sileo</string>
   <string>zbra</string>
   <string>filza</string>
   <string>undecimus</string>
</array>
```

---

## 5. Panduan Sisi Dart & Flutter

### 5.1 Layanan freeRASP (`freerasp_service.dart`)
1. **Mode Boilerplate:** Jika hash di `lib/gitignore.dart` masih kosong, `FreeRaspService.init()` otomatis melewati inisialisasi agar development berjalan lancar.
2. **Saat Migrasi ke Proyek Asli:**
   - Isi `freeraspSha256Base64GercepinRelease`, `freeraspSha256Base64Debug`, dan `iosTeamId` di `lib/gitignore.dart`.
   - Sesuaikan package name Android dan bundle ID iOS di `_buildConfig()`.
3. Callback `onHooks`, `onPrivilegedAccess`, `onAppIntegrity`, dan `onDebug` dikonfigurasi sebagai **kritis** (`isCritical: true`) yang menghapus session user, melaporkan log ke backend, dan mematikan aplikasi dengan `forceKillApp()`.

---

### 5.2 Layanan Keamanan Native (`native_security_service.dart`)

Layanan ini mengelola challenge-response dan background monitoring dengan memisahkan dua jalur eksekusi:

1. **Jalur Direct Dart FFI (`_NativeSecurityFFIBindings`):**
   - Menggunakan `DynamicLibrary.open('libsecurity_check.so')` pada Android dan `DynamicLibrary.process()` pada iOS.
   - Menjalankan `isDeviceCompromised()` dan `verifyNativeIntegrity()` secara langsung di level *machine code* tanpa melalui lapisan Java/Kotlin ART atau Objective-C runtime.
   - Kebal terhadap skrip Frida publik yang menargetkan `MethodChannel` atau Java method hooking.
2. **Jalur MethodChannel (`com.gercepin.security/channel`):**
   - Dikhususkan untuk fungsi manipulasi UI Window seperti `setSecureMode(bool enabled)` (`FLAG_SECURE` di Android dan proteksi layer di iOS).

Kunci rahasianya diobfukasikan secara byte-level:

```dart
static const List<int> _obfSecretBytes = [
  59, 111, 46, 63, 111, 44, 109, 50, 3, 49, 108, 62, 109, 48, 111, 3, 47, 111, 63, 41, 46, 109, 40, 37, 3, 55, 111, 37, 3, 110, 108, 110, 106,
];
static const int _obfMask = 0x5C;

static String get _challengeSecret =>
    String.fromCharCodes(_obfSecretBytes.map((b) => b ^ _obfMask));
```

#### 🛠️ Cara Mengganti Kunci Rahasia untuk Proyek Baru:
Pilih string kunci baru yang panjang dan unik (misal: `kunci_unik_perusahaan_anda_2026`), lalu jalankan script berikut untuk menghasilkan representasi yang disinkronkan ke 3 platform:

**Skrip Generator (PowerShell):**
```powershell
$kunci = "kunci_unik_perusahaan_anda_2026"
$mask = 0x5C
$bytes = [System.Text.Encoding]::UTF8.GetBytes($kunci)
$obf = $bytes | ForEach-Object { $_ -bxor $mask }
Write-Host "Array Byte untuk Dart & Swift:" ($obf -join ", ")
```

- **Di Dart (`native_security_service.dart`):** Tempelkan angka array ke `_obfSecretBytes`.
- **Di Swift (`AppDelegate.swift`):** Tempelkan angka array ke `obfBytes` di `challengeSecret`.
- **Di C++ (`security_check.cpp`):** Masukkan string asli ke `makeObf("kunci_unik_perusahaan_anda_2026")`. Fungsi template `makeObf` di C++ otomatis melakukan XOR `0x5C` saat compile time!

---

### 5.3 Fallback & Dynamic SSL Pinning (`http_config.dart`)

Implementasi SSL Pinning menggabungkan pengambilan fingerprint SPKI dinamis via Firebase Remote Config dengan fallback lokal di `lib/gitignore.dart`:
- Memverifikasi sertifikat server sebelum request HTTP dieksekusi via `http_certificate_pinning`.
- Jika Remote Config belum ter-fetch atau offline, fallback SHA-256 SPKI fingerprint lokal akan digunakan.

---

### 5.4 State Management & Pendaftaran Provider (`security_provider.dart`)

#### 1. Pendaftaran di `MultiProvider`
Daftarkan `SecuritySettingProvider` di dalam `MultiProvider` pada root aplikasi (`init_base_configuration.dart` atau `main.dart`):
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => SecuritySettingProvider()),
    // Provider lainnya...
  ],
  child: const MyApp(),
)
```

#### 2. Penggunaan di Halaman Sensitif
Gunakan method pembantu di level provider untuk mengamankan halaman sensitif dari screenshot / screen recording:
```dart
@override
void initState() {
  super.initState();
  SecuritySettingProvider.read(context).setSecureMode(true);
}

@override
void dispose() {
  SecuritySettingProvider.read(context).setSecureMode(false);
  super.dispose();
}
```

---

### 5.5 Inisialisasi Startup (`init_base_configuration.dart`)
Pastikan pada fungsi inisialisasi startup aplikasi (misal `initBaseConfiguration()`) terdapat pemanggilan startup security dan pengaktifan pemantauan berkala:
```dart
try {
  await FreeRaspService.instance.init();
  final bool isNativeCompromised = await NativeSecurityService.instance.isDeviceCompromised();
  final bool isIntegrityValid = await NativeSecurityService.instance.verifyNativeIntegrity();
  if ((isNativeCompromised || !isIntegrityValid) && kReleaseMode) {
    clog('🔴 [Security] Ancaman terdeteksi oleh Native Security Check saat startup!');
    await forceKillApp();
  }
  NativeSecurityService.instance.startPeriodicIntegrityCheck();
} catch (e, s) {
  clog('Terjadi masalah saat inisiasi keamanan aplikasi: $e\n$s');
  if (!kDebugMode) FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
}
```

---

### 5.6 Dependensi Fungsi Pembantu & Penyesuaian Mandiri (*Decoupling*)

Saat memindahkan berkas Dart keamanan (`freerasp_service.dart` dan `native_security_service.dart`) ke proyek baru, perhatikan dependensi pembantu internal berikut agar tidak terjadi error kompilasi:

#### 1. Fungsi `forceKillApp()`
Berkas keamanan memanggil `forceKillApp()` untuk menghentikan aplikasi secara paksa. Di proyek baru, pastikan fungsi ini tersedia:
```dart
Future<void> forceKillApp() async {
  try {
    const platform = MethodChannel('com.boilerplate.security/channel');
    await platform.invokeMethod('killProcess');
  } catch (_) {
  } finally {
    SystemNavigator.pop(); // atau exit(0);
  }
}
```

#### 2. Fungsi Logging (`clog` & `addLogApp`)
Pada boilerplate ini, logging menggunakan fungsi `clog()` dan `addLogApp()`. Jika proyek target menggunakan mekanisme logging berbeda (misal `debugPrint`, package `logger`, atau langsung `FirebaseCrashlytics`), ganti pemanggilan fungsi logging tersebut sesuai konvensi proyek Anda.

#### 3. Penanganan Sesi Pengguna di `FreeRaspService._handleThreat`
Pada `freerasp_service.dart`, saat ancaman kritis terdeteksi:
```dart
// Di boilerplate ini:
await UserProvider.read(context)?.setAuth(null);
await SecurityServiceHttp(context).reportFreeRaspThread(context);
```
Sesuaikan logika di atas dengan manajemen auth/state (misalnya Bloc, Riverpod, atau Provider auth milik proyek target) dan endpoint pelaporan ancaman backend proyek Anda (atau hilangkan jika backend belum mendukung pelaporan ancaman runtime).

---

## 6. Checklist Pengujian & Verifikasi

Sebelum merilis aplikasi ke production, jalankan checklist berikut:

- [ ] **Konfigurasi Keystore Rilis:** Salin `android/key.properties.example` ke `android/key.properties` dan pastikan file keystore rilis valid.
- [ ] **Isi Kredensial di `gitignore.dart`:** Masukkan SHA-256 Base64 rilis, Apple Team ID, dan SPKI fingerprint fallback.
- [ ] **Ganti Kunci Rahasia:** Hasilkan kunci rahasia unik baru menggunakan skrip generator dan sinkronkan di Dart, C++, dan Swift.
- [ ] **Build Obfuscation:** Bangun APK/AppBundle rilis dengan flag obfuskasi:
  ```bash
  flutter build appbundle --release --obfuscate --split-debug-info=symbols/
  ```
- [ ] **Uji Root / Jailbreak:** Buka aplikasi di perangkat dengan root (Magisk/Zygisk) atau jailbreak. Aplikasi harus mendeteksi ancaman dan menutup otomatis di mode release.
- [ ] **Uji Frida Injection & Custom Port:** Coba jalankan `frida -U -f <package_name>` atau spawn dengan port acak (`frida-server -l 0.0.0.0:1337`). Native watchdog C++ (probe D-Bus / maps / thread) atau GCD watchdog iOS harus mendeteksinya dan mematikan proses (`SIGKILL`).
- [ ] **Uji Inline Hooking:** Suntikkan script Frida yang meng-hook libc `open`, `read`, `mprotect`, atau `ptrace`. Deteksi `isInlineHookPresent()` pada C++ dan `isCriticalSyscallHooked()` pada iOS harus memicu terminasi proses secara langsung.
- [ ] **Uji Pemantauan Berkala (Periodic Integrity Watchdog):** Jalankan aplikasi selama > 2 menit dan pantau log. Pastikan `startPeriodicIntegrityCheck()` di Dart dan GCD watchdog di iOS terus memantau tanpa memicu *false positive*.
- [ ] **Uji Screenshot (Secure Mode):** Masuk ke halaman yang mengaktifkan `setSecureMode(true)`. Coba ambil tangkapan layar di Android (harus muncul pesan *"Can't take screenshot due to security policy"* atau layar hitam).
- [ ] **Uji MITM Proxy & SSL Pinning:** Arahkan proxy perangkat ke Charles/Burp Suite dengan user CA terpasang. Request API harus gagal karena ditolak oleh `network_security_config` dan SSL Pinning (baik via Remote Config maupun fallback).
- [ ] **Uji Challenge-Response:** Jalankan `NativeSecurityService.instance.verifyNativeIntegrity()`. Nilai kembalian harus bernilai `true`.
