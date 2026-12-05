import 'logger_func.dart';

/// Melakukan parsing tipe data dari response API dan mengubahnya menjadi tipe data String jika respon tipe data dari API selain String
String funcResponseToString(dynamic data){
  try {
    if (data == null) return "";
    if (data.runtimeType != String) clog('⚠️ Respon Tipe Data Tidak Sesuai! responseToString. Runtime Diterima: ${data.runtimeType}');
    return data.toString();
  } catch (e, s) {
    clog('Terjadi masalah saat responseToString: $e\n$s');
    return "";
  }
}

/// Melakukan parsing tipe data dari response API dan mengubahnya menjadi tipe data int jika respon tipe data dari API selain int
int funcResponseToInt(dynamic data){
  try {
    if (data == null) return 0;
    if (data.runtimeType != int) clog('⚠️ Respon Tipe Data Tidak Sesuai! responseToInt. Runtime Diterima: ${data.runtimeType}');

    if (data is String) return int.tryParse(data) ?? 0;
    if (data is int) return data;
    if (data is double) return data.truncate();
    if (data is bool) return data ? 1 : 0;

    return int.tryParse(data.toString()) ?? 0;
  } catch (e, s) {
    clog('Terjadi masalah saat responseToInt: $e\n$s');
    return 0;
  }
}

/// Melakukan parsing tipe data dari response API dan mengubahnya menjadi tipe data double jika respon tipe data dari API selain double
double funcResponseToDouble(dynamic data){
  try {
    if (data == null) return 0.0;
    if (data.runtimeType != double) clog('⚠️ Respon Tipe Data Tidak Sesuai! responseToDouble. Runtime Diterima: ${data.runtimeType}');

    if (data is String) return double.tryParse(data) ?? 0;
    if (data is int) return double.tryParse(data.toString()) ?? 0;
    if (data is double) return data;
    if (data is bool) return data ? 1.0 : 0.0;

    return double.tryParse(data.toString()) ?? 0;
  } catch (e, s) {
    clog('Terjadi masalah saat responseToDouble: $e\n$s');
    return 0.0;
  }
}

bool funcResponseToBool(dynamic data){
  try {
    if (data == null) return false;
    if (data.runtimeType != bool) clog('⚠️ Respon Tipe Data Tidak Sesuai! funcResponseToBool. Runtime Diterima: ${data.runtimeType}');

    if (data is String) {
      final lower = data.toLowerCase().trim();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    if (data is bool) return data;
    if (data is num) return data != 0;
    final str = data.toString().toLowerCase().trim();
    if (str == 'true' || str == '1') return true;
    if (str == 'false' || str == '0') return false;

    return false;
  } catch (e, s) {
    clog('Terjadi masalah saat funcResponseToBool: $e\n$s');
    return false;
  }
}

DateTime funcResponseToDateTime(dynamic data){
  try {
    if (data == null) return DateTime.now();
    if (data.runtimeType != DateTime) clog('⚠️ Respon Tipe Data Tidak Sesuai! funcResponseToDateTime. Runtime Diterima: ${data.runtimeType}');

    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isEmpty) return DateTime.now();
      return DateTime.parse(trimmed);
    }
    if (data is DateTime) return data;
    if (data is num) return DateTime.fromMillisecondsSinceEpoch(data.toInt());
    final str = data.toString().trim();
    if (str.isEmpty) return DateTime.now();

    return DateTime.parse(str);
  } catch (e, s) {
    clog('Terjadi masalah saat funcResponseToDateTime: $e\n$s');
    return DateTime.now();
  }
}