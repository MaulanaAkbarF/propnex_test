// ignore_for_file: constant_identifier_names
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum SystemUIOverlayStyle { TRANSPARENT, SURFACE, ON_SURFACE, LIGHT, DARK }

enum SystemUIOverlayType { HIDE, TOP, BOTTOM, SHOWALL }

enum GradientType { LINEAR, RADIAL, SWEEP }

enum ProviderState { INITIAL, LOADING, SUCCESS, FAILED, EMPTY, CASE1, CASE2, CASE3, CASE4 }

enum PaginatorEmptyType { DEFAULT, INCOMING_ORDER, PROMO_EMPTY, HISTORY_ONPROGESS, HISTORY_COMPLETED, HISTORY_SCHEDULED, GUEST_MODE}

enum SavedDataConditions { ABORT, SUCCESS }

enum GlobalDioType { public, public_longrequest, ssl, ssl_longrequest }

enum DioMethod { get, post, put, patch, delete }

enum GetPermissionType {
  locationDisabled(),
  locationWhileInUse(),
  locationDenied(),
  locationDeniedForever(),
  locationUnableToDetermine(),
  notificationGranted(),
  notificationDenied(),
  notificationFirebaseDenied(),
  cameraDenied(),
  galleryDenied();

  const GetPermissionType();
}

enum GoogleMapsState {
  initial("Mengisiasi..."),
  loading("Mencari Alamat..."),
  loadingPosition("Mencari posisi Kamu..."),
  success("Alamat Ditemukan!"),
  failed("Alamat Tidak Ditemukan!"),
  onSearch("Mencari Alamat");

  final String label;
  const GoogleMapsState(this.label);

  String text(BuildContext context) => context.tr('enum_googlemapsstate.$name');
}

enum GoogleMapsUpdateState {
  idle("Mengisiasi..."),
  loadingPosition("Mencari posisi Kamu..."),
  loadingPolyline("Mencari posisi Kamu...");

  final String label;
  const GoogleMapsUpdateState(this.label);

  String text(BuildContext context) => context.tr('enum_googlemapsupdatestate.$name');
}

enum MapSearchTechnology {
  openStreetMap("Cari"),
  googleMaps("Cari");

  final String label;
  const MapSearchTechnology(this.label);

  String text(BuildContext context) => context.tr('enum_mapsearchtechnology.$name');
}

enum NotificationCases {
  /// Case 1 s/d 10 untuk kondisi di dashboard
  CASE1("case1"),
  CASE2("case2"),
  /// Case 11 s/d 20 untuk kondisi di all services
  CASE11("case11"),
  CASE12("case12"),
  /// Case 9999 untuk default
  CASE9999("case9999");

  final String text;
  const NotificationCases(this.text);
}

enum ListMediaFolder {
  documents("Documents"),
  downloads("Download"),
  musics("Music"),
  pictures("Pictures"),
  videos("Video");

  final String path;
  const ListMediaFolder(this.path);
}