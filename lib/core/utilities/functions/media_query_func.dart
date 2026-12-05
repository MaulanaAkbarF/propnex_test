import 'package:flutter/material.dart';

import '../../constant_values/constant_int_and_double.dart';

/// Fungsi untuk mendapatkan lebar maksimal dari lebar layar perangkat pengguna
double getMediaQueryWidth(BuildContext context, {double? size}) {
  if (size != null) return MediaQuery.of(context).size.width * size;
  return MediaQuery.of(context).size.width;
}

/// Fungsi untuk mendapatkan tinggi maksimal dari tinggi layar perangkat pengguna
double getMediaQueryHeight(BuildContext context, {double? size}) {
  if (size != null) return MediaQuery.of(context).size.height * size;
  return MediaQuery.of(context).size.height;
}

/// Fungsi untuk mendapatkan nilai tinggi dari status bar.
/// Sering digunakan untuk menambahkan padding pada UI agar tidak tertutup oleh tampilan status bar
double getMediaQueryStatusBarHeight(BuildContext context, {double? size}) {
  if (size != null) return MediaQuery.of(context).viewPadding.top * size;
  return MediaQuery.of(context).viewPadding.top;
}

/// Fungsi untuk mendapatkan nilai tinggi dari navigasi.
/// Sering digunakan untuk menambahkan padding pada UI agar tidak tertutup oleh tampilan navigasi
double? getMediaQueryNavigationHeight(BuildContext context, {double? size}) {
  if (size != null) return MediaQuery.of(context).viewPadding.bottom * size;
  return MediaQuery.of(context).viewPadding.bottom;
}

/// Fungsi untuk mendapatkan tinggi keyboard virtual
/// Sering digunakan untuk responsivitas tampilan saat keyboard virtual [onFocus] aktif
double getMediaQueryKeyboardHeight(BuildContext context, {double? size}) {
  if (size != null) return MediaQuery.of(context).viewInsets.bottom * size;
  return MediaQuery.of(context).viewInsets.bottom;
}

/// Fungsi untuk mendapatkan ukuran skala teks sistem
/// Sering digunakan untuk responsivitas tampilan ketika ukuran teks berubah dengan ukuran yang dipilih x skala teks dari sistem
double getMediaQueryTextScaler(BuildContext context, {double? size}) {
  final TextScaler textScaler = MediaQuery.of(context).textScaler;
  if (size != null) return textScaler.scale(size);
  return textScaler.scale(1);
}

/// Fungsi untuk mendapatkan nilai boolean apakah perangkat pengguna adalah tablet atau bukan
bool getMediaQueryIsTablet(BuildContext context) => MediaQuery.of(context).size.shortestSide >= shortestSideForTablet;