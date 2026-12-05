# AGENTS.md — Panduan Agentic AI untuk Proyek Propnex Test

> **Tujuan file ini:** Memberikan konteks, konvensi, aturan dan batasan yang wajib diikuti oleh AI agent (Antigravity, GitHub Copilot, Cursor, dsb.) saat bekerja di repositori ini. Baca file ini secara menyeluruh sebelum melakukan perubahan apa pun.

---

## 1. Gambaran Proyek

| Atribut              | Nilai                                                                                   |
|----------------------|-----------------------------------------------------------------------------------------|
| **Nama Proyek**      | Propnex Test (`com.maulana.boilerplate2026.boilerplates`)                               |
| **Platform**         | Flutter (Android & iOS)                                                                 |
| **Versi Flutter**    | Flutter `^3.47.2`, Dart SDK `^3.13.2`                                                   |
| **Versi Android**    | minSdk `26`, targetSdk `37`, Gradle `^9.8.0`, AGP `^9.1.0`, KGP `^2.4.0`, JVM `Java 21` |
| **Versi iOS**        | iOS Deployment Target `15.0`                                                            |
| **Backend**          | Firebase (Staging: `boilerplate-e8842`, Prod: `-`) + RESTful API                        |
| **State Management** | `provider` (ChangeNotifier)                                                             |
| **Lokalisasi**       | `easy_localization` — bahasa utama: **Bahasa Indonesia** (`id`)                         |

Proyek ini adalah boilerplate dasar aplikasi mobile Flutter tingkat enterprise untuk pengembangan aplikasi mobile secara cepat, terstruktur, dan terstandar.

---

## 2. Arsitektur & Struktur Direktori

```
lib/
├── main.dart                               # Entry point Staging
├── init_base_configuration.dart            # Inisialisasi Firebase, Provider, App (MyApp widget)
├── firebase_options.dart                   # Konfigurasi Firebase Staging
├── gitignore.dart                          # Nilai sensitif seperti key atau SHA yang tidak boleh dipublikasikan ke Git
│
├── core/
│   ├── constant_values/                    # Semua nilai konstan (teks, enum, aset, model data)
│   │   ├── _setting_value/                 # Konfigurasi log, dsb.
│   │   ├── constant_appearance.dart        # Semua nilai global untuk UI/UX dsb.
│   │   ├── constant_assets.dart            # Path aset (gambar, animasi, ikon, file)
│   │   ├── constant_enum.dart              # Semua enum global
│   │   └── ...
│   │
│   ├── global_values/                      # Data global runtime yang bisa diubah nilainya (mirip seperti DI)
│   │   ├── _global_setting.dart
│   │   ├── global_data.dart
│   │   └── ...
│   │
│   ├── local_storages/                     # SharedPreferences + SQFLite Cipher + Flutter Secure Storage
│   │   └── ...
│   │
│   ├── models/                             # Data model (PODO / JSON serializable)
│   │   ├── auth_model/
│   │   ├── chat_model/
│   │   └── ...
│   │
│   ├── services/
│   │   ├── firebase/                       # Layanan Firebase (Auth, Firestore, RTDB, Messaging, Remote Config, dll.)
│   │   ├── http_services/                  # Layanan HTTP/REST (Dio + SSL Pinning)
│   │   └── geofire/                        # Layanan GeoFire
│   │
│   ├── state_management/
│   │   ├── flutter_state/                  # State lokal (bawaan)
│   │   └── providers/                      # Semua ChangeNotifierProvider
│   │       ├── _settings/                  # AppearanceProvider, PreferenceProvider, dll.
│   │       ├── _utilities/                 # FirebaseAIProvider, LocationProvider, dll.
│   │       ├── auth/
│   │       └── ...
│   │
│   └── utilities/
│       ├── extensions/                     # Helper extensions (primitive data, reference data, dsb.)
│       ├── functions/                      # Helper functions (logger, converts, maps, inputs, math, media, webview, system dsb.)
│       └── theme_configs/                  # Layout global untuk tema, warna, dan gaya teks (themedata, themecolors, textstyles)
│
└── ui/
    ├── _components/                        # Komponen UI reusable (scaffold, button, dialog, form, media, tile, animasi dll)
    ├── page_auth/                          # Halaman autentikasi, onboarding & splash screen
    ├── page_main/                          # Halaman utama (dashboard, subpages, navbar)
    │   ├── _global_pages/                  # Halaman global yang sebagian besar diakses di banyak file
    │   └── ...
    └── page_setting/                       # Halaman pengaturan
```

---

## 3. Konvensi Kode

### 3.1 Penamaan

| Jenis             | Konvensi              | Contoh                                         |
| ----------------- | --------------------- |------------------------------------------------|
| File Dart         | `snake_case`          | `firebase_auth_service.dart`                   |
| Kelas             | `PascalCase`          | `FirebaseFirestoreChats`                       |
| Variabel/Fungsi   | `camelCase`           | `createChatGroups()`                           |
| Konstanta         | `camelCase`           | `pureAppNameText`                              |
| Provider          | `[Feature]Provider`   | `FirebaseAIProvider`, `UserProvider`           |
| Model             | `[Feature]Data`       | `ChatGroupData`, `ChatGroupMembers`            |
| Service (Firebase)| `Firebase[Feature]`   | `FirebaseFirestoreChats` (class static)        |
| Fungsi top-level  | `camelCase`           | `askToFirebaseAI()`, `initBaseConfiguration()` |

### 3.2 Bahasa Komentar

- **Komentar dalam kode / `//`**: Bahasa Indonesia, ringkas dan deskriptif. Diutamakan hanya 1 baris.
- **Docstring / `///`**: Bahasa Indonesia, ringkas dan deskriptif.
- **Commit message**: Bahasa Inggris, format: `"type(modul) : Message"`, contoh: `"feat(auth) : Tambah fitur login"`.
- **Pastikan konsisten dengan kode yang ada**.

### 3.3 Logging

Gunakan selalu fungsi logging yang sudah disediakan, **jangan gunakan `print()`**:

```dart
// Benar
clog('Pesan debug');
addLogApp(level: ListLogAppLevel.severe.level, title: 'Judul error', logs: s.toString());

// Salah
print('debug message');
log('log message');
debugPrint('debug message'); // hanya boleh di konteks non-produksi
```

### 3.4 Error Handling

Setiap fungsi async yang berinteraksi dengan layanan eksternal **wajib** menggunakan `try-catch`:

```dart
Future<SomeData?> someFunction() async {
  try {
    // logika utama
    return result;
  } catch (e, s) {
    clog('Gagal melakukan X: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    return null; // atau throw, tergantung konteks
  }
}
```

---

## 4. Aturan Firebase

### 4.1 Firestore

- Operasi Firestore menggunakan **class static** terpisah per fitur:
  - Chat: `FirebaseFirestoreChats` (firebase_firestore_db_chats.dart)
  - Profile: `firebase_firestore_db_profile.dart`
- `persistenceEnabled: true` — data di-cache secara offline.
- Selalu gunakan `SetOptions(merge: true)` saat melakukan `set()` untuk menghindari overwrite data.

### 4.2 Remote Config

- Konfigurasi runtime diambil via `FirebaseRemoteConfigs` (firebase_remote_config.dart).
- Inisialisasi dilakukan di `initFirebaseConfiguration()`.
- Jangan hardcode nilai konfigurasi yang berpotensi berubah — gunakan Remote Config.

### 4.3 Environment (Staging vs Production)

| Aspek                      | Staging                                      | Production                                        |
|----------------------------|----------------------------------------------|---------------------------------------------------|
| Flavor                     | `Runner`                                     | `Runner_Prod`                                     |
| Entry point                | `main_staging.dart`                          | `main_prod.dart`                                  |
| Firebase config            | `firebase_options_staging.dart`              | `firebase_options_prod.dart`                      |
| Firebase service (Android) | `android/app/src/Runner/google-service.json` | `android/app/src/Runner_Prod/google-service.json` |
| Firebase service (iOS)     | `ios/Runner/GoogleService-Info.plist`        | `ios/Runner/GoogleService-Info-Prod.plist`        |
| App Check                  | `AndroidDebugProvider`                       | `PlayIntegrityProvider`                           |
| Crashlytics                | Dinonaktifkan (`kDebugMode`)                 | Aktif                                             |
| Analytics                  | Dinonaktifkan                                | Aktif                                             |
| Firebase AI                | `googleAI()` (hati-hati PII)                 | `vertexAI()` (Blaze Plan)                         |
| Firebase Plan              | Blaze Plan                                   | Blaze Plan                                        |

---

## 5. Panduan penulisan kode

### 5.1 Membuat Halaman Baru

- Awali pembuatan class dengan template kode berikut.
- Pastikan pembuatan class halaman utama berada di path `lib/ui/page_main`.
- Pastikan pembuatan class komponen/helper reusable berada di path `lib/ui/_components`.

```dart
import 'package:flutter/material.dart';
import 'package:boilerplate_2026/ui/_components/custom_scaffold/custom_scaffold.dart';
import 'package:provider/provider.dart';

import 'core/state_management/providers/_settings/appearance_provider.dart';
import 'core/utilities/functions/media_query_func.dart';

class NewClass extends StatelessWidget {
  const NewClass({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppearanceSettingProvider>(
      builder: (context, provider, child) {
        if (provider.isTabletMode.condition){
          if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
          if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
        }
        return _setPhoneLayout(context);
      }
    );
  }

  Widget _setPhoneLayout(BuildContext context){
    return CustomScaffold(
      // Atribut yang diperlukan. Kamu bisa explore class CustomScaffold.
      // ...
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      // Atribut yang diperlukan. Kamu bisa explore class CustomScaffold.
      // ...
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    // Return widget, Biasanya diawali dengan ListView dengan shrinkWrap: true
    // ...
  }
}
```

### 5.2 Membuat Model Baru

- Saat membuat model baru, pastikan semua property final dan optinal, serta buat juga copyWith-nya seperti berikut.
- Pastikan pembuatan class model berada di path `lib/core/models`.

```dart
class NewModel {
  final String property1;
  final int? property2;

  NewModel({
    required this.property1,
    this.property2,
  });

  NewModel copyWith({
    String? property1,
    int? property2,
  }) =>
          NewModel(
            property1: property1 ?? this.property1,
            property2: property2 ?? this.property2,
          );

  factory NewModel.fromJson(Map<String, dynamic> json) => NewModel(
    property1: json["property_1"],
    property2: json["property_2"],
  );

  Map<String, dynamic> toJson() => {
    "property1": property1,
    "property_2": property2,
  };
}
```

### 5.3 Membuat Service Baru

- Pastikan pembuatan class model berada di path `lib/core/service/http_services/endpoints`.
- Berikut contoh pola kode deklarasi method di service.

```dart
class NewServiceHttp extends HttpConnection {
  NewServiceHttp(super.context);

  Future<bool> requestOtp(String phoneNumber) async {
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/request", body: {
      "phone_number": phoneNumber,
    });
    if ((resp != null) && resp.success) return true;
    return false;
  }

  Future<UserAuth?> verifyOtp(String phoneNumber, String otpCode) async {
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/verify", body: {
      "phone_number": phoneNumber,
      "otp_code": otpCode,
    });
    if ((resp != null) && resp.success) return UserAuth.fromJson(resp.data);
    return null;
  }

  Future<List<HistoryOrderData>> getHistoryOrder(int page, {String? search, bool? showErrorBottomSheet}) async {
    ApiResponse? resp = await dioRequest(DioMethod.get, "${ApiService.getEndpoint()}/orders/histories", params: {
      "page": page.toString(),
      if (search != null) "search": search
    }, showErrorBottomSheet: showErrorBottomSheet);
    if ((resp != null) && resp.success) return resp.data.map<HistoryOrderData>((item) => HistoryOrderData.fromJson(item)).toList();
    // if ((resp != null) && resp.success) return resp.data["data"].map<HistoryOrderData>((item) => HistoryOrderData.fromJson(item)).toList();
    return [];
  }

  Future<String?> updateUserAvatar({File? photo}) async {
    if (photo != null) {
      File? photoCompressed = await compressImage(photo);
      ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/profile/avatar", body: FormData.fromMap({
        "image": await MultipartFile.fromFile(photoCompressed.path),
      }));
      if ((resp != null) && resp.success) return checkValidMainStorageUrl(resp.data["avatar_url"], true);
    }
    return null;
  }
}
```

### 5.4 Membuat State Management Baru (Provider)

- Semua provider didaftarkan di `MultiProvider` dalam `init_base_configuration.dart`.
- Gunakan `Consumer<T>` atau `context.watch<T>()` untuk rebuild widget.
- Gunakan `MyFeatureProvider.read(context).init()` untuk aksi satu kali.

```dart
class MyFeatureProvider extends ChangeNotifier {
  // Deklarasi objek
  bool _isLoading = false;

  // Deklarasi kode untuk ambil nilai objek
  bool get isLoading => _isLoading;

  // Method
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      // ...
    } catch {
      clog('Gagal melakukan X: $e\n$s');
      addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      // ...
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Deklarasi paling bawah
  static MyFeatureProvider? read(BuildContext context) => !context.mounted ? null : context.read();
  static MyFeatureProvider? watch(BuildContext context) => !context.mounted ? null : context.read();
}
```

### 5.5 Penggunaan teks, style dan warna

- Gunakan widget Teks, Markdown, dll. pada folder `lib/ui/_components/custom_text`
- Gunakan styling dan warna untuk teks pada folder `lib/core/utilities/theme_configs`.
- Jangan gunakan widget teks langsung (`Text`) dan style langsung (`TextStyle`), serta warna langsung.

### 5.6 Penggunaan divider

- Gunakan widget Divider pada folder `lib/ui/_components/divider`
- Jangan menggunakan divider langsung seperti `Spacer`, `SizedBox` dll.

### 5.7 Penggunaan tombol

- Gunakan widget tombol pada folder `lib/ui/_components/button`
- Jangan menggunakan button dengan membuat secara kustom atau button bawaan langsung seperti `ElevatedButton`, `OutlinedButton`, kecuali `IconButton`

### 5.8 Penggunaan textfield

- Gunakan widget tombol pada folder `lib/ui/_components/textfield`
- Jangan menggunakan textfield dengan membuat secara kustom.

### 5.9 Penggunaan selected item (CheckBox, ChoiceChip, ExpansionTile, RadioButton)

- Gunakan widget tombol pada folder `lib/ui/_components/selected_item`
- Jangan menggunakan selected item dengan membuat secara kustom atau dari widget bawaan Flutter.

### 5.10 Penggunaan dialog

- Gunakan widget tombol pada folder `lib/ui/_components/dialog`
- Jangan menggunakan dialog dengan membuat secara kustom atau dari widget bawaan Flutter.

### 5.10 Penggunaan widget untuk menampilkan media (Aset JPG, PNG, SVG, JSON, File, XFile dll)

- Gunakan widget tombol pada folder `lib/ui/_components/media`
- Jangan menggunakan widget media dengan membuat secara kustom atau dari widget bawaan Flutter.

### 5.10 Penggunaan widget untuk handle state (loading, error, success, dll)

- Gunakan widget tombol pada folder `lib/ui/_components/future_state`
- Jangan menggunakan widget dengan membuat secara kustom.

### CATATAN!

> Jangan hardcode nilai seperti padding, space, ukuran dll. langsung di kode. Gunakan nilai konstan yang tersedia di `lib/core/constant_values` atau `lib/core/global_values`. Untuk extension, function, helper dll. selalu cek di folder `lib/core/utilities`. Begitupun dengan Widget, selalu cek di `lib/ui/_components`. Jika ingin menambahkan extension, function, helper dll. tambahkan di folder sesuai yang disebutkan.

> Jika component atau objek yang ingin kamu gunakan tidak ada/tidak tersedia di component saat ini, tambahkan ke folder yang sesuai.

---

## 6. HTTP Services

- Semua request HTTP menggunakan **Dio** dengan SSL Pinning (`http_certificate_pinning`).
- Konfigurasi Dio ada di `lib/core/services/http_services/http_config.dart`.
- URL base dan endpoint ada di `lib/core/services/http_services/_global_url.dart` dan subfolder `endpoints/`.
- **Jangan bypass SSL Pinning** di production. Hanya boleh dinonaktifkan di debug mode.

---

## 7. Aset & Lokalisasi

### 7.1 Menambahkan Aset Baru

Setiap kali menambahkan file aset seperti icon, image, file dll baru, **wajib** lakukan tiga langkah berikut:

1. **Tambahkan aset ke dalam folder `assets`**
2. **Tambahkan path di `lib/core/constant_values/assets_values.dart`**.
3. **Panggil objek ke dalam Widget yang ada pada path `lib/ui/_components/media/media_widgets.dart`**

Setiap kali menambahkan file aset translation baru, **wajib** lakukan dua langkah berikut:

1. **Daftarkan di `pubspec.yaml`** di bagian `flutter.assets`.
2. **Daftarkan di `lib/core/constant_values/list_string_or_map_string_values.dart`**.

Jika tidak, aset tidak akan termuat saat runtime.

### 7.2 Struktur Aset

```
assets/
├── animations/    # File animasi (.json Lottie, dsb.)
├── file/          # File statis (PDF, dsb.)
├── font/          # Font custom (Inter, ProductSans, Urbanist, Nunito, dsb.)
├── icon/          # Ikon aplikasi
├── image/         # Gambar statis
└── translations/
    └── id/        # File terjemahan Bahasa Indonesia (JSON per fitur)
```

### 7.3 Lokalisasi

- Teks UI **wajib** menggunakan `easy_localization` — jangan hardcode string UI.
- File JSON lokalisasi berada di `assets/translations/id/` dengan satu file per fitur (misal: `chat.json`, `auth.json`).
- Gunakan `context.tr()` **(Wajib gunakan context)** untuk mengambil teks:
  ```dart
  Text(context.tr('button_global.next'))
  ```

---

## 8. Build aplikasi

Untuk build aplikasi rilis dan perlindungan dari ancaman reverse-engineering / hooking (Dart AOT obfuscation), selalu sertakan `--obfuscate --split-debug-info=symbols/`.

### 8.1 Aplikasi distribusi internal atau testing (APK)

Untuk build aplikasi distribusi internal (APK), gunakan perintah:

```bash
// Tanpa analisa ukuran
flutter build apk --flavor Runner -t lib/main_staging.dart --release --obfuscate --split-debug-info=symbols/ --build-name=1.0.1 --build-number=10001
flutter build apk --flavor Runner_Prod -t lib/main_prod.dart --release --obfuscate --split-debug-info=symbols/ --build-name=1.0.1 --build-number=10001

// Dengan analisa ukuran
flutter build apk --flavor Runner -t lib/main_staging.dart --release --obfuscate --split-debug-info=symbols/ --analyze-size --target-platform android-arm64 --build-name=1.0.1 --build-number=10001
flutter build apk --flavor Runner_Prod -t lib/main_prod.dart --release --obfuscate --split-debug-info=symbols/ --analyze-size --target-platform android-arm64 --build-name=1.0.1 --build-number=10001
```

### 8.2 Aplikasi testing rilis

```bash
// Test langsung via IDE
flutter run --profile

// Test via build apk
flutter build --profile

// Test langsung via IDE untuk mode rilis production
flutter run --flavor Runner_Prod -t lib/main_prod.dart --release
```

### 8.3 Aplikasi rilis publik (AppBundle/AppStore)

Untuk build aplikasi distribusi PlayStore (AppBundle), gunakan perintah:

```bash
flutter build appbundle --flavor Runner_Prod -t lib/main_prod.dart --release --obfuscate --split-debug-info=symbols/10001/ --build-name=1.0.1 --build-number=10001
```

Untuk build aplikasi distribusi AppStore, gunakan perintah:

```bash
flutter build ios --flavor Runner_Prod -t lib/main_prod.dart --release --obfuscate --split-debug-info=symbols/10001/ --build-name=1.0.1 --build-number=10001
```

---

## 9. CI/CD

Pipeline CI/CD dikonfigurasi di `.gitlab-ci.yml`. Jangan ubah file ini kecuali ada kebutuhan eksplisit dari tim DevOps.

---

## 10. Aturan Khusus untuk AI Agent

### 10.1 Hal yang WAJIB Dilakukan

- **Baca struktur direktori** sebelum membuat file baru — pastikan file berada di folder yang tepat sesuai arsitektur di atas.
- **Ikuti konvensi penamaan** yang sudah ada (lihat §3.1).
- **Tambahkan error handling** di setiap fungsi async yang menyentuh layanan eksternal.
- **Gunakan `clog()` dan `addLogApp()`** untuk logging, bukan `print()`, `log()`, atau `debugPrint()`.
- **Daftarkan provider baru** di `init_base_configuration.dart` saat membuat provider.
- **Daftarkan aset translation baru** di `pubspec.yaml` DAN `list_string_or_map_string_values.dart`.
- **Tulis komentar dalam Bahasa Indonesia, Commit dengan Bhs Inggris**.
- **Gunakan `SetOptions(merge: true)`** pada operasi Firestore `set()`.
- **Pertahankan semua komentar dan docstring yang ada** kecuali diminta untuk mengubahnya.

### 10.2 Hal yang DILARANG

- **Jangan hapus atau ubah urutan** provider yang ditandai `// Provider default. Jangan dihapus atau dipindah!`.
- **Jangan gunakan `FirebaseAI.googleAI()`** untuk data sensitif / PII pengguna.
- **Jangan bypass SSL Pinning** di konfigurasi production.
- **Jangan hardcode API key, secret, atau URL** yang seharusnya ada di Remote Config atau env file. Masukkan ke gitignore.dart.
- **Jangan gunakan `print()`**
- **Jangan modifikasi `.gitlab-ci.yml`** tanpa instruksi eksplisit.
- **Jangan modifikasi `firebase_options_prod.dart`** atau `google-services.json` tanpa instruksi eksplisit.
- **Jangan gunakan `main.dart`** sebagai entry point production — gunakan `main_prod.dart`.

### 10.3 Cara Memahami Kode yang Ada

Sebelum mengimplementasikan fitur baru, lakukan langkah ini:

1. **Cari pola yang sudah ada** — cek apakah ada service, provider, atau model yang serupa.
2. **Perhatikan pola yang sudah ada** — konsistensikan struktur, indentasi, gaya penulisan kode, penggunaan global value dll.
3. **Ikuti pola tersebut** — konsistensi lebih penting dari "cara terbaik" secara teori.
4. **Jangan membuat abstraksi baru** kecuali ada duplikasi yang jelas (3+ tempat).
5. **Cek folder `constant_values`** dan `global_values`** sebelum mendefinisikan nilai baru.
6. **Cek `assets_values.dart`** sebelum menggunakan path aset secara literal.

---

## 11. Pertanyaan Umum untuk AI Agent

**Q: Di mana harus menambahkan logika bisnis baru?**
> Logika bisnis diletakkan di `Provider` (state management) atau `Service` (lib/core/services/). Widget hanya boleh berisi logika presentasi.

**Q: Di mana mendefinisikan warna, tema, dan style?**
> Di `lib/ui/_theme_configs/themedata.dart`, `themecolors.dart`, dan `textstyles.dart` — gunakan `Theme.of(context)` di widget.

**Q: Bagaimana cara membaca data user yang sedang login?**
> Gunakan `UserProvider.read(context)?.user` (one-time read) atau `UserProvider.watch(context)?.user` (reactive).

**Q: Di mana meletakkan widget yang dipakai di banyak halaman?**
> Di `lib/ui/_components/` untuk semua widget dan komponen reusable.

---

*File ini diperbarui terakhir: 2026-10-02. Jika ada perubahan arsitektur signifikan, perbarui dokumen ini bersamaan dengan perubahan kode.*
