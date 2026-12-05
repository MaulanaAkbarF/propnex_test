import 'package:google_maps_flutter/google_maps_flutter.dart';

class SearchMapsModel {
  final String? id;
  final String? name;
  final String displayname;
  final double lat;
  final double lon;

  SearchMapsModel({
    this.id,
    this.name,
    required this.displayname,
    required this.lat,
    required this.lon,
  });

  @override
  String toString() {
    return '$displayname, $lat, $lon';
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is SearchMapsModel &&
        other.id == id &&
        other.name == name &&
        other.displayname == displayname;
  }

  @override
  int get hashCode => Object.hash(id, name, displayname, lat, lon);
}

class PickedDataModel {
  final LatLng latLong;
  final String addressName;
  final Map<String, dynamic> address;

  PickedDataModel(this.latLong, this.addressName, this.address);
}