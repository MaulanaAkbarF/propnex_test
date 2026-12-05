class PositionModel{
  final double latitude;
  final double longitude;
  final String? address;
  final String? placeName;
  final String? placeDescription;

  PositionModel({
    required this.latitude,
    required this.longitude,
    this.address,
    this.placeName,
    this.placeDescription
  });

  PositionModel copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? placeName,
    String? placeDescription,
  }) {
    return PositionModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      placeName: placeName ?? this.placeName,
      placeDescription: placeDescription ?? this.placeDescription,
    );
  }

  Map<String, dynamic> toJson() => {
    "latitude": latitude,
    "longitude": longitude,
    "address": address,
    "place_name": placeName,
    "place_description": placeDescription
  };
}

class CurrentAndTargetPositionModel {
  final PositionModel currentLocation;
  final PositionModel targetLocation;

  CurrentAndTargetPositionModel({
    required this.currentLocation,
    required this.targetLocation
  });

  CurrentAndTargetPositionModel copyWith({
    PositionModel? currentLocation,
    PositionModel? targetLocation,
  }) {
    return CurrentAndTargetPositionModel(
      currentLocation: currentLocation ?? this.currentLocation,
      targetLocation: targetLocation ?? this.targetLocation
    );
  }

  Map<String, dynamic> toJson() => {
    "current_location": currentLocation.toJson(),
    "target_location": targetLocation.toJson()
  };
}