import '../constant_values/constant_enum.dart';
import '../models/_utilities_models/model_search_maps.dart';
import '../utilities/extensions/primitive_data/int_ext.dart';

/// Nilai data yang dapat diakses secara global
/// Sering digunakan untuk DI, mendapatkan data dari class lain atau menetukan kondisi secara global
class GlobalData {
  static bool initFromProduction = false;
  static String randomDeviceIdentifier = '';
  static String? fcmToken;
  static String? appCheckToken;
  static String? mapSearchSessionToken;
  static int mapSearchDebounceMills = 350;
  static bool isFcmHasInitialized = false;
  static bool isFcmListenerHasInitialized = false;
  static bool isUnautheticated = false;
  static bool isProfileIncompelite = false;
  static bool isNotConnected = false;
  static bool onGoogleMapsImplementationPlatformView = false;
  static bool onHybridWebview = false;

  static List<SearchMapsModel> lastSearchOptions = [];
  static SavedDataConditions savedDataConditions = SavedDataConditions.ABORT;
  static bool onShowLoadingDialog = false;
  static bool isDevModeActive = false;

  static String idempotencyKeyLogin = '';
}

/// Data informasi perangkat pengguna. Data didapatkan saat aplikasi pertama kali dijalankan
class GlobalDeviceInfo {
  /// ID HP Pengguna
  static String id = GlobalData.randomDeviceIdentifier;

  /// Merek HP Pengguna
  static String brand = 'unknown';

  /// Kode Model HP Pengguna
  static String model = 'unknown';

  /// Kode Nama HP Pengguna
  static String device = 'unknown';

  /// Manufaktur/Perusahaan Pembuat HP Pengguna
  static String manufacturer = 'unknown';

  /// Kode Nama SOC HP Pengguna
  static String board = 'unknown';

  /// Nama Perangkat Keras HP Pengguna
  static String hardware = 'unknown';

  /// Versi Android Pengguna
  static String versionRelease = 'unknown';

  /// Versi SDK Android Pengguna
  static int versionSdkInt = 0;

  /// Nama Versi Android Pengguna
  static String versionCodeName = 'unknown';

  /// Pengecekan apakah pengguna menggunakan perangkat fisik atau emulator
  static bool isPhysicalDevice = false;

  /// Pengecekan apakah mode developer pada perangkat pengguna aktif
  static bool isDeviceOnDeveloperMode = false;

  /// Pengecekan apakah perangkat pengguna saat ini sudah ter-jailbreak/root
  static bool isDeviceHasJailbreaked = false;

  static String getPysicalDevice() => isPhysicalDevice ? 'Ya' : 'Tidak';

  /// Total penyimpanan tersisa pada perangkat. Jika sisa penyimpanan tinggal sedikit, bisa dilakukan optimasi dari sisi aplikasi
  static int freeDisk = 0;

  /// Total RAM fisik pada perangkat
  static int ramSize = 0;

  /// Total RAM tersisa pada perangkat
  static int availableRam = 0;

  /// Pengecekan apakah pengguna menggunakan perangkat yang memiliki RAM kecil
  static bool lowRamDevice = true;

  static Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'device': device,
      'manufacturer': manufacturer,
      'board': board,
      'hardware': hardware,
      'version_release': versionRelease,
      'version_sdk_int': versionSdkInt,
      'version_code_name': versionCodeName,
      'is_physical_device': isPhysicalDevice,
      'physical_device_desc': getPysicalDevice(),
      'free_disk': freeDisk.readAsByte,
      'ram_size': "$ramSize MB",
      'available_ram': "$availableRam MB",
      'low_ram_device': lowRamDevice,
    };
  }
}