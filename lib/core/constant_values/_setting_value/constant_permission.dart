import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

enum ListLocationPermission {
  whileInUse("Diizinkan", LocationPermission.whileInUse),
  denied("Ditolak", LocationPermission.denied),
  deniedForever("Ditolak Permanen", LocationPermission.deniedForever),
  always("Selalu Aktif", LocationPermission.always),
  unableToDetermine("Tidak Teridentifikasi", LocationPermission.unableToDetermine);

  final String label;
  final LocationPermission permission;
  const ListLocationPermission(this.label, this.permission);

  String text(BuildContext context) => context.tr('setting_pages.permission_status_$name');
}

enum ListNotificationPermission {
  authorized("Diizinkan"),
  denied("Ditolak"),
  notDetermined("Tidak Ditentukan"),
  provisional("Sementara");

  final String label;
  const ListNotificationPermission(this.label);

  String text(BuildContext context) => context.tr('setting_pages.permission_status_$name');
}

enum ListCameraPermission {
  authorized("Diizinkan"),
  denied("Ditolak"),
  notDetermined("Tidak Ditentukan"),
  provisional("Sementara");

  final String label;
  const ListCameraPermission(this.label);

  String text(BuildContext context) => context.tr('setting_pages.permission_status_$name');
}

enum ListGalleryPermission {
  authorized("Diizinkan"),
  denied("Ditolak"),
  notDetermined("Tidak Ditentukan"),
  provisional("Sementara");

  final String label;
  const ListGalleryPermission(this.label);

  String text(BuildContext context) => context.tr('setting_pages.permission_status_$name');
}

enum ListStoragePermission {
  authorized("Diizinkan"),
  denied("Ditolak"),
  notDetermined("Tidak Ditentukan"),
  provisional("Sementara");

  final String label;
  const ListStoragePermission(this.label);

  String text(BuildContext context) => context.tr('setting_pages.permission_status_$name');
}