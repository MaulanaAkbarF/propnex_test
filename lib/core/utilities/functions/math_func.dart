import 'dart:math';

import 'package:flutter/material.dart';

import 'logger_func.dart';
import 'media_query_func.dart';

double getDynamicInfoHeight(BuildContext context, {double? multiplyMin, double? multiplyMax}) {
  const double pixelMin = 600;
  const double pixelMax = 950;
  double mutiplyMin = multiplyMin ?? 0.28;
  double mutiplyMax = multiplyMax ?? 0.22;

  clog("getDynamicInfoHeight. Media Query Height: ${getMediaQueryHeight(context)}");
  if (getMediaQueryHeight(context) <= pixelMin) return mutiplyMin;
  if (getMediaQueryHeight(context) >= pixelMax) return mutiplyMax;

  final finalValue = mutiplyMin + ((getMediaQueryHeight(context) - pixelMin) * (mutiplyMax - mutiplyMin) / (pixelMax - pixelMin));
  clog("getDynamicInfoHeight. Nilai kalkulasi final: $finalValue");
  return finalValue;
}

double getDynamicBackgroundHeight(BuildContext context, {double? multiplyMin, double? multiplyMax}) {
  const double pixelMin = 600;
  const double pixelMax = 950;
  double mutiplyMin = multiplyMin ?? 0.36;
  double mutiplyMax = multiplyMax ?? 0.31;

  clog("getDynamicBackgroundHeight. Media Query Height: ${getMediaQueryHeight(context)}");
  if (getMediaQueryHeight(context) <= pixelMin) return mutiplyMin;
  if (getMediaQueryHeight(context) >= pixelMax) return mutiplyMax;

  final finalValue =  mutiplyMin + ((getMediaQueryHeight(context) - pixelMin) * (mutiplyMax - mutiplyMin) / (pixelMax - pixelMin));
  clog("getDynamicBackgroundHeight. Nilai kalkulasi final: $finalValue");
  return finalValue;
}

double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const R = 6371;
  final dLat = _deg2rad(lat2 - lat1);
  final dLon = _deg2rad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) + cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c;
}

double _deg2rad(double deg) => deg * pi / 180;