import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/constant_int_and_double.dart';
import '../../../models/_utilities_models/model_geocoding.dart';
import '../../../utilities/extensions/reference_data/map_type_data_ext.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';
import '../../../utilities/functions/system_func.dart';
import '../../../utilities/functions/webview_func.dart';
import '../_settings/permission_provider.dart';

class LocationProvider extends ChangeNotifier{
  final Geocoding _geocoding = Geocoding();
  PositionModel _positionModel = PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
  double _userLatitude = 0.0;
  double _userLongitude = 0.0;
  String _thoroughfare = '';
  String _subThoroughfare = '';
  String _subLocality = '';
  String _locality = '';
  String _subAdministrativeArea = '';
  String _administrativeArea = '';
  String _postalCode = '';
  String _country = '';

  PositionModel get positionModel => _positionModel;
  double get userLatitude => _userLatitude;
  double get userLongitude => _userLongitude;
  String get thoroughfare => _thoroughfare;
  String get subThoroughfare => _subThoroughfare;
  String get subLocality => _subLocality;
  String get locality => _locality;
  String get subAdministrativeArea => _subAdministrativeArea;
  String get administrativeArea => _administrativeArea;
  String get postalCode => _postalCode;
  String get country => _country;

  /// Fungsi untuk mendapatkan data Latitude, Longitude dan alamat pengguna pada posisi saat ini
  /// Data yang didapat ditetapkan pada objek global, kecuali jika [setToGlobalLocation] bernilai false
  /// Kasih dialogContext ketika pemanggilan fungsi ini untuk menampilkan dialog pemberitahuan [Direkomendasikan]
  Future<PositionModel> getCurrentUserLocation(BuildContext context, {BuildContext? dialogContext, LocationAccuracy? accuracy, int? timeout, bool? initFromMaps, bool? setRequest, bool? fromFirstRequest, bool? setToGlobalLocation}) async {
    try {
      bool conn = await checkInternetConnectivity(context: context);
      if (!conn || !context.mounted) return (initFromMaps != null) ? PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: 'Monas, Jakarta') : PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
      if (dialogContext != null && !dialogContext.mounted) return PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
      bool resp = await PermissionSettingProvider.read(context).requestLocationPermission(context: dialogContext, setRequest: setRequest, fromFirstRequest: fromFirstRequest);
      if (!resp) return PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
      if (!context.mounted) return PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
      final Position initPosition = await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: accuracy ?? LocationAccuracy.high)).timeout(Duration(seconds: timeout ?? 7)); // Prosesnya agak lama disini. Pakai "medium" untuk keseimbangan speed + akurasi
      String address = await getCurrentUserAddress(initPosition.latitude, initPosition.longitude, setToGlobalLocation: setToGlobalLocation);
      final geoResult = PositionModel(latitude: initPosition.latitude, longitude: initPosition.longitude, address: address);
      if (setToGlobalLocation == null || setToGlobalLocation) _positionModel = geoResult;
      clog('🟣 Lokasi Anda saat didapatkan: ${_positionModel.toJson().toJsonStyle}');
      notifyListeners(); // Data geocoding akan diperbarui jika berhasil mendapatkan data terbaru
      return geoResult;
    } catch (e, s) {
      clog('Terjadi masalah saat getCurrentUserLocation: $e, Pakai lokasi: ${_positionModel.toJson().toJsonStyle}\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: "${e.toString()}, Pakai lokasi: ${_positionModel.toJson()}", logs: s.toString());
      if (_positionModel.latitude != initialUserLatitude && _positionModel.longitude != initialUserLongitude) return _positionModel;
      final position = await Geolocator.getLastKnownPosition().timeout(Duration(seconds: 2));
      return PositionModel(latitude: position?.latitude ?? initialUserLatitude, longitude: position?.longitude ?? initialUserLongitude, address: '');
    }
  }

  /// Fungsi untuk mendapatkan data alamat pengguna pada posisi saat ini
  Future<String> getCurrentUserAddress(double latitude, double longitude, {bool? setToGlobalLocation}) async {
    try {
      List<Placemark> placemarks = await getPlacemarks(latitude, longitude);
      if (placemarks.isEmpty) return 'Alamat Tidak Ditemukan';

      List<String> addressParts = [];
      List<String> jalanParts = [];

      void addPart(String? part, List<String> list) {
        if (part != null && part.isNotEmpty) list.add(part);
      }

      addPart(placemarks[0].thoroughfare, jalanParts);
      addPart(placemarks[0].subThoroughfare, jalanParts);
      String jalan = jalanParts.join(' ');
      if (jalan.isNotEmpty) addPart(jalan, addressParts);
      addPart(placemarks[0].subLocality, addressParts);
      addPart(placemarks[0].locality, addressParts);
      addPart(placemarks[0].subAdministrativeArea, addressParts);
      addPart(placemarks[0].administrativeArea, addressParts);
      addPart(placemarks[0].postalCode, addressParts);
      addPart(placemarks[0].country, addressParts);

      if (setToGlobalLocation == null || setToGlobalLocation){
        _thoroughfare = placemarks[0].thoroughfare ?? '';
        _subThoroughfare = placemarks[0].subThoroughfare ?? '';
        _subLocality = placemarks[0].subLocality ?? '';
        _locality = placemarks[0].locality ?? '';
        _subAdministrativeArea = placemarks[0].subAdministrativeArea ?? '';
        _administrativeArea = placemarks[0].administrativeArea ?? '';
        _postalCode = placemarks[0].postalCode ?? '';
        _country = placemarks[0].country ?? '';
      }
      final String fullAddress = addressParts.join(', ');
      clog('🟣 Placemark Anda didapatkan: $fullAddress');
      return fullAddress;
    } catch (e, s) {
      clog('Terjadi masalah saat getCurrentUserAddress: $e, Pakai lokasi: ${_positionModel.toJson().toJsonStyle}\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: "${e.toString()}, Pakai lokasi: ${_positionModel.toJson()}", logs: s.toString());
      return 'Alamat Tidak Ditemukan';
    }
  }

  Future<LatLng> getCurrentUserLatLong(BuildContext context, {BuildContext? dialogContext, int? timeout}) async {
    try {
      bool conn = await checkInternetConnectivity(context: context);
      if (!conn || !context.mounted) return LatLng(initialUserLatitude, initialUserLongitude);
      if (dialogContext != null && !dialogContext.mounted) return LatLng(initialUserLatitude, initialUserLongitude);
      bool resp = await PermissionSettingProvider.read(context).requestLocationPermission(context: dialogContext);
      if (!resp) return LatLng(initialUserLatitude, initialUserLongitude);
      final Position initPosition = await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high)).timeout(Duration(seconds: timeout ?? 7)); // Prosesnya agak lama disini. Pakai "medium" untuk keseimbangan speed + akurasi
      if (_userLatitude == initPosition.latitude && _userLongitude == initPosition.longitude) return LatLng(_userLatitude, _userLongitude);
      _userLatitude = initPosition.latitude;
      _userLongitude = initPosition.longitude;
      clog('LatLong Anda Didapatkan!: [Latitude: ${initPosition.latitude}], [Longitude: ${initPosition.longitude}]');
      notifyListeners(); // Data geocoding akan diperbarui jika berhasil mendapatkan data terbaru
      return LatLng(initPosition.latitude, initPosition.longitude);
    } catch (e, s) {
      clog('Terjadi masalah saat getCurrentUserLocation: $e$e, Pakai lokasi: ${_positionModel.toJson().toJsonStyle}\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: "${e.toString()}, Pakai lokasi: ${_positionModel.toJson()}", logs: s.toString());
      if (_positionModel.latitude != initialUserLatitude && _positionModel.longitude != initialUserLongitude) return LatLng(_positionModel.latitude, _positionModel.longitude);
      final position = await Geolocator.getLastKnownPosition().timeout(Duration(seconds: 2));
      return LatLng(position?.latitude ?? initialUserLatitude, position?.longitude ?? initialUserLongitude);
    }
  }

  /// Fungsi untuk mendapatkan data Latitude, Longitude dari sebuah alamat
  Future<PositionModel> getUserLatLongFromAddress({required String kelurahan, required String kecamatan, required String kota, required String provinsi}) async {
    try {
      String address = '$kelurahan, $kecamatan, $kota, $provinsi, Indonesia';
      bool conn = await checkInternetConnectivity();
      if (!conn) return PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
      List<Location> locations = await _geocoding.locationFromAddress(address);
      if (locations.isEmpty) return PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: address);
      _positionModel = PositionModel(latitude: locations.first.latitude, longitude: locations.first.longitude, address: address);
      notifyListeners(); // Data geocoding akan diperbarui jika berhasil mendapatkan data terbaru
      return _positionModel;
    } catch (e, s) {
      clog('Terjadi masalah saat getUserLatLong: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      final position = await Geolocator.getLastKnownPosition().timeout(Duration(seconds: 2));
      return PositionModel(latitude: position?.latitude ?? initialUserLatitude, longitude: position?.longitude ?? initialUserLongitude, address: '');
    }
  }

  /// Fungsi aman untuk mendapatkan subAdministrativeArea (Kabupaten/Kota) dari koordinat
  Future<String> getSubAdministrativeAreaFromCoordinates(double latitude, double longitude) async {
    if (_positionModel.latitude == latitude && _positionModel.longitude == longitude && _subAdministrativeArea.isNotEmpty) return _subAdministrativeArea;
    try {
      final placemarks = await getPlacemarks(latitude, longitude);
      if (placemarks.isNotEmpty && (placemarks[0].subAdministrativeArea?.isNotEmpty ?? false)) return placemarks[0].subAdministrativeArea!;
    } catch (e, s) {
      clog('Terjadi masalah saat getSubAdministrativeAreaFromCoordinates: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: 'getSubAdministrativeAreaError: $e', logs: s.toString());
    }
    return _subAdministrativeArea;
  }

  /// Fungsi stream untuk mendapatkan posisi dan heading secara realtime
  Stream<Position> getLocationStream(BuildContext context, {BuildContext? dialogContext, int? updatePerMeter, LocationAccuracy? accuracy}) async* {
    bool conn = await checkInternetConnectivity(context: context);
    if (!conn || !context.mounted) throw Exception("Koneksi internet terputus! Tidak bisa mengambil posisi Heading");
    if (dialogContext != null && !dialogContext.mounted) throw Exception("Dialog context unmounted");
    bool resp = await PermissionSettingProvider.read(context).requestLocationPermission(context: dialogContext);
    if (!resp) throw Exception("Permission Lokasi tidak diberikan! Tidak bisa mengambil posisi Heading");
    clog('LOCATION STREAM STARTED!');
    yield* Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy ?? LocationAccuracy.bestForNavigation,
        distanceFilter: updatePerMeter ?? 1,
      ),
    );
  }

  /// Fungsi untuk mendapatkan data alamat dari latitude dan longitude pada Google Maps
  /// Data yang didapat ditetapkan pada objek global, kecuali jika [setToGlobalLocation] bernilai false
  Future<PositionModel?> getLocationFromMaps(double latitude, double longitude, {bool? setToGlobalLocation}) async {
    bool conn = await checkInternetConnectivity();
    if (!conn) return null;
    final result = await getCurrentUserAddress(latitude, longitude, setToGlobalLocation: setToGlobalLocation);
    if (setToGlobalLocation == null || setToGlobalLocation){
      _positionModel = PositionModel(latitude: latitude, longitude: longitude, address: result);
      notifyListeners();
    }
    return PositionModel(latitude: latitude, longitude: longitude, address: result);
  }

  Future<List<Placemark>> getPlacemarks(double lat, double lon) async {
    int retryCount = 0;
    while (retryCount < 3) {
      try {
        return await _geocoding.placemarkFromCoordinates(lat, lon).timeout(Duration(seconds: 3));
      } catch (e, s) {
        retryCount++;
        clog('Terjadi masalah saat getPlacemarks. Percobaan saat ini: $retryCount. Masalah: $e\n$s');
        if (retryCount >= 3) rethrow;
        await Future.delayed(Duration(milliseconds: 1200));
      }
    }
    throw Exception("Gagal mendapatkan alamat");
  }

  Future<void> getRouteOnGoogleMaps(BuildContext context, PositionModel position) async {
    // await launchURL('https://www.google.com/maps/dir/?api=1&destination=${position.latitude},${position.longitude}&travelmode=driving&dir_action=navigate');
    await launchURL('https://www.google.com/maps/dir//${position.latitude},${position.longitude}');
  }

  Future<void> getRouteOnGoogleMapsUsingCar(BuildContext context, PositionModel position) async {
    await launchURL('google.navigation:q=${position.latitude},${position.longitude}');
  }

  /// Fungsi untuk mereset semua value
  void reset(){
    _positionModel = PositionModel(latitude: initialUserLatitude, longitude: initialUserLongitude, address: '');
    _thoroughfare = '';
    _subThoroughfare = '';
    _subLocality = '';
    _locality = '';
    _subAdministrativeArea = '';
    _administrativeArea = '';
    _postalCode = '';
    _country = '';
    clog("Reset Location Provider Data");
  }

  static LocationProvider? read(BuildContext context) => !context.mounted ? null : context.read();
  static LocationProvider? watch(BuildContext context) => !context.mounted ? null : context.watch();
  static T? select<T>(BuildContext context, T? Function(LocationProvider) selector) => !context.mounted ? null : context.select<LocationProvider, T?>(selector);
}