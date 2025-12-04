import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:sa7eny_lma_2wsal/models/location_info.dart';
import 'package:sa7eny_lma_2wsal/models/polyline_point.dart';
import 'package:sa7eny_lma_2wsal/models/step_info.dart';

class RouteStep extends Equatable {

  final StepInfo distance;
  final StepInfo duration;
  final LocationInfo endLocation;
  final String htmlInstructions;
  final PolylinePoint polyline;
  final LocationInfo startLocation;
  final String travelMode;

  const RouteStep({
    required this.distance,
    required this.duration,
    required this.endLocation,
    required this.htmlInstructions,
    required this.polyline,
    required this.startLocation,
    required this.travelMode,
  });

  factory RouteStep.fromMap(Map<String, dynamic> map) {
    return RouteStep(
      distance: StepInfo.fromMap(map['distance'] as Map<String, dynamic>),
      duration: StepInfo.fromMap(map['duration'] as Map<String, dynamic>),
      endLocation: LocationInfo.fromMap(map['end_location'] as Map<String, dynamic>),
      htmlInstructions: map['html_instructions'] as String,
      polyline: PolylinePoint.fromMap(map['polyline'] as Map<String, dynamic>),
      startLocation: LocationInfo.fromMap(map['start_location'] as Map<String, dynamic>),
      travelMode: map['travel_mode'] as String,
    );
  }

  factory RouteStep.fromJson(String source) => RouteStep.fromMap(
    json.decode(source) as Map<String, dynamic>,
  );


  Map<String, dynamic> toMap() {
    return {
      'distance': distance.toMap(),
      'duration': duration.toMap(),
      'end_location': endLocation.toMap(),
      'html_instructions': htmlInstructions,
      'polyline': polyline.toMap(),
      'start_location': startLocation.toMap(),
      'travel_mode': travelMode,
    };
  }

  String toJson() => json.encode(toMap());

  RouteStep copyWith({
    required StepInfo distance,
    required StepInfo duration,
    required LocationInfo endLocation,
    required String htmlInstructions,
    required PolylinePoint polyline,
    required LocationInfo startLocation,
    required String travelMode,
  }) {
    return RouteStep(
      distance: this.distance,
      duration: this.duration,
      endLocation: this.endLocation,
      htmlInstructions: this.htmlInstructions,
      polyline: this.polyline,
      startLocation: this.startLocation,
      travelMode: this.travelMode,
    );
  }

  @override
  List<Object?> get props => [
    distance,
    duration,
    endLocation,
    htmlInstructions,
    polyline,
    startLocation,
    travelMode,
  ];
}
