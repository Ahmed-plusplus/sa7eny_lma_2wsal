import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/decoder.dart';

class PolylinePoint extends Equatable {
  final String points;
  late List<LatLng> coordinate;

  PolylinePoint({
    required this.points,
  }){
    coordinate = Decoder.decodePolyline(points);
  }

  factory PolylinePoint.fromMap(Map<String, dynamic> map) {
    return PolylinePoint(
      points: map['points'] as String,
    );
  }

  factory PolylinePoint.fromJson(String source) => PolylinePoint.fromMap(
    json.decode(source) as Map<String, dynamic>,
  );


  Map<String, dynamic> toMap() {
    return {
      'points': points,
    };
  }

  String toJson() => json.encode(toMap());

  PolylinePoint copyWith({
    required String points,
  }) {
    return PolylinePoint(
      points: this.points,
    );
  }

  @override
  List<Object?> get props => [
    points,
  ];
}
