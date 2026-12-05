import '../../../../ui/_components/selected_item/expansion_tile.dart';
import '../../../constant_values/constant_string_list.dart';
import '../../../models/_utilities_models/model_country_data.dart';
import '../../../services/http_services/global_url.dart';
import '../logger_func.dart';

String? checkValidMainStorageUrl(String? url, bool ignoreValidUrl){
  if (ignoreValidUrl == true) return url;
  final baseUrl = ApiService.getMainStorageUrl;
  if (url != null){
    if (!url.startsWith(baseUrl)) {
      clog("URL Storage bermasalah! Url tidak valid");
      return '$baseUrl/$url';
    } else {
      return url;
    }
  }
  return null;
}

List<CountryDataModel> convertToCountryDataModel() {
  return countryDataModelList.map((map) => CountryDataModel(
    id: map['id']!,
    name: map['name']!,
    isoCode: map['iso_code']!,
    dialCode: map['dial_code']!,
    flagEmoji: map['flag_emoji']!,
  )).toList();
}

String parseIso8601(String date) => DateTime.parse(date.replaceAll(' ', 'T')).toString();

CountryDataModel? getCountryDataModelById(int id) => convertToCountryDataModel().firstWhere((country) => country.id == id, orElse: () => throw Exception('ID negara tidak ditemukan'));

(List<Expansion>, String) convertDialCodeToList() {
  return (countryDataModelList.map((map) => Expansion(text: map['dial_code']!)).toList(), '+62');
}

String formattedDateToAlphanumeric(DateTime date) {
  return "${date.year}${date.month.toString()
    .padLeft(2, '0')}${date.day.toString()
    .padLeft(2, '0')}${date.hour.toString()
    .padLeft(2, '0')}${date.minute.toString()
    .padLeft(2, '0')}${date.second.toString()
    .padLeft(2, '0')}${date.millisecond.toString()
    .padLeft(3, '0')}";
}

