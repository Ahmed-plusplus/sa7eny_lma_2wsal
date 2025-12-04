import 'dart:convert';

import 'package:equatable/equatable.dart';

class LocationInfo extends Equatable {

  final double lat;
  final double lng;

  const LocationInfo({
    required this.lat,
    required this.lng,
  });

  factory LocationInfo.fromMap(Map<String, dynamic> map) {
    return LocationInfo(
      lat: map['lat'] as double,
      lng: map['lng'] as double,
    );
  }

  factory LocationInfo.fromJson(String source) => LocationInfo.fromMap(
    json.decode(source) as Map<String, dynamic>,
  );

  Map<String, dynamic> toMap() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }

  String toJson() => json.encode(toMap());

  LocationInfo copyWith({
    required double lat,
    required double lng,
  }) {
    return LocationInfo(
      lat: this.lat,
      lng: this.lng,
    );
  }

  @override
  List<Object?> get props => [
    lat,
    lng,
  ];
}
