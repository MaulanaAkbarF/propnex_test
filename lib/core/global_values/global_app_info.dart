import '../utilities/functions/date_and_time_func.dart';

/// Nilai konstan pada konfigurasi aplikasi
String appNameText = "Propnex Test";
String _localAppVersionText = '';
String get localAppVersionText {
  if (_localAppVersionText.isNotEmpty) return _localAppVersionText;
  try {
    return '$localAppBuildName, Build $localAppBuildNumber. Updated: ${formattedDate(null, appLastUpdates.toString(), returnFormat: "dd MMMM yyyy")}';
  } catch (_) {
    return '$localAppBuildName, Build $localAppBuildNumber. Updated: ${appLastUpdates.day}-${appLastUpdates.month}-${appLastUpdates.year}';
  }
}
set localAppVersionText(String value) {
  _localAppVersionText = value;
}
String localAppBuildName = 'v1.0.0';
String localAppBuildNumber = '10000';
String buildSignature = '';
String appCopyrightText = '@maulanaakbarfirdausya';
DateTime appLastUpdates = DateTime(2027, 1, 1); /// (Tahun, bulan, tanggal)
DateTime installTime = DateTime.now();