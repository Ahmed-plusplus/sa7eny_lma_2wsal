import 'dart:async';
import 'dart:math';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sa7eny_lma_2wsal/models/route_step.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/list_of_latlng_extention.dart';
import 'package:sa7eny_lma_2wsal/shared/pair.dart';
import 'package:http/http.dart' as http;
import 'package:sa7eny_lma_2wsal/shared/statics/decoder.dart';

class LocationShared {

  LocationShared._();

  static final LocationShared _instance = LocationShared._();
  static LocationShared getInstance() => _instance;

  LatLng startLocation = LatLng(0.0, 0.0),
      endLocation = LatLng(0.0, 0.0),
      currentLocation = LatLng(0.0, 0.0);
  Stream<Position>? positionStream;

  final List<LatLng> polylineCoordinates = [];

  final List<LatLng> outOfRoute = [];

  final List<RouteStep> steps = [];

  final Set<Marker> markers = {};

  int lastIndexInRouteStep = 0;

  double findNearestDistanceWithRoute() {
    double minDist = double.infinity;

    for (int i = 0; i < polylineCoordinates.length; i++) {
      double d = _distance(currentLocation, polylineCoordinates[i]);
      if (d < minDist) {
        minDist = d;
      }
    }
    return minDist;
  }

  Duration remainingTime({required double distance, required double speed}) {
    if (speed < 0.5) speed = 0.5; // لو واقف
    double seconds = distance / speed;
    return Duration(seconds: seconds.round());
  }

  double remainingDistanceOffline() {
    if (polylineCoordinates.isEmpty) return 0;
    int index = nearestPointIndex(currentLocation);

    double dist = _distance(currentLocation, polylineCoordinates[index]);
    for (int i = index; i < polylineCoordinates.length - 1; i++) {
      dist += _distance(polylineCoordinates[i], polylineCoordinates[i + 1]);
    }
    return dist;
  }

  Pair<double, double> remainingDistanceDuration({required double speed}) {
    if (steps.isEmpty) return Pair(first: 0, second: 0);
    if (speed < 0.5) speed = 0.5;
    Pair<int, int> index =
    nearestPointOnlineIndex(currentLocation, lastIndexInRouteStep);

    lastIndexInRouteStep = index.first;

    double dist = _distance(
        currentLocation, steps[index.first].polyline.coordinate[index.second]);
    for (int i = index.second + 1;
    i < steps[index.first].polyline.coordinate.length;
    i++) {
      var coord = steps[index.first].polyline.coordinate;
      dist += _distance(coord[i - 1], coord[i]);
    }
    double durt = dist / speed;
    for (int i = index.first + 1; i < steps.length; i++) {
      dist += steps[i].distance.value;
      durt += steps[i].duration.value;
    }
    return Pair(first: dist, second: durt);
  }

  /// حساب المسافة بين نقطتين
  double _distance(LatLng a, LatLng b) {
    const R = 6371000; // متر
    final lat1 = _degToRad(a.latitude);
    final lat2 = _degToRad(b.latitude);
    final dLat = _degToRad(b.latitude - a.latitude);
    final dLng = _degToRad(b.longitude - a.longitude);

    final h = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLng / 2) * sin(dLng / 2);

    return 2 * R * atan2(sqrt(h), sqrt(1 - h));
  }

  double _degToRad(double deg) => deg * pi / 180;

  /// إيجاد أقرب نقطة في المسار
  int nearestPointIndex(LatLng userLoc) {
    double minDist = double.infinity;
    int index = 0;

    for (int i = 0; i < polylineCoordinates.length; i++) {
      double d = _distance(userLoc, polylineCoordinates[i]);
      if (d < minDist) {
        minDist = d;
        index = i;
      }
    }
    return index;
  }

  /// إيجاد أقرب نقطة في المسار
  Pair<int, int> nearestPointOnlineIndex(LatLng userLoc, int lastIdx) {
    double minDist = double.infinity;
    int index = lastIdx;
    int idx = lastIdx;

    for (int x = lastIdx; x < steps.length; x++) {
      var list = steps[x].polyline.coordinate;
      for (int i = 0; i < list.length; i++) {
        double d = _distance(userLoc, list[i]);
        if (d < minDist) {
          minDist = d;
          index = x;
          idx = i;
        }
      }
    }
    return Pair(first: index, second: idx);
  }

  Future<void> createPolyline([void Function(int distance, Duration duration, bool forceChange)? updateDistanceDuration]) async {
    polylineCoordinates.clear();
    if (endLocation.latitude != 0.0 || endLocation.longitude != 0.0) {
      // Add start and end points to the coordinates list
      polylineCoordinates.addAll(await getRouteCoordinates(
          startLocation, endLocation, updateDistanceDuration));
      // Add the polyline to the set
    }
  }

  Future<List<LatLng>> getRouteCoordinates(
      LatLng start, LatLng end, void Function(int distance, Duration duration, bool forceChange)? updateDistanceDuration) async {
    // final String apiKey = 'AIzaSyCRl-iFUmIDicfesVoB-BVNWzuElOm26eU';
    // final String apiKey = 'AIzaSyCuTilAfnGfkZtIx0T3qfeOmWZ_N2LpoY';
    // final String apiKey = 'AIzaSyBW6jhkyH-568FLRlcx6m3I7N7bsltNZ_k';
    // final String apiKey = 'AIzaSyBAdArlTNzvuhPmgueDabNmmdvujzGx9d0';
    // final String apiKey = 'AIzaSyDY3EjFvbEcS98KkUoxhuzdlxR09FYfimc';
    final String apiKey = dotenv.get('GOOGLE_MAPS_API_KEY');
    final String url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}"
        "&departure_time=now&traffic_model=best_guess"
        "${outOfRoute.isEmpty ? "" : "&waypoints=${outOfRoute.via}"}"
        "&key=$apiKey";
    // 'https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$apiKey';
    print(url);
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    debugPrint(data.toString());

    if (data['status'] == 'OK') {
      String points = data['routes'][0]['overview_polyline']['points'];
      List list = data['routes'][0]['legs'][0]['steps'];
      steps.clear();
      steps.addAll(
          List.generate(list.length, (i) => RouteStep.fromMap(list[i])));

      int duration =
      data['routes'][0]['legs'][0]['duration_in_traffic']['value'];
      int distance = data['routes'][0]['legs'][0]['distance']['value'];
      String durationText =
      data['routes'][0]['legs'][0]['duration_in_traffic']['text'];
      updateDistanceDuration?.call(distance, Duration(seconds: duration), true);

      // Future.delayed(Duration(minutes: 5), () => _updateRoute = true);
      // if(_timer != null && _timer!.isActive){
      //   _timer!.cancel();
      // }
      // _timer = Timer(Duration(minutes: 5), () => _updateRoute = true);
      return Decoder.decodePolyline(points);
      // List<LatLng> retList = [];
      // for(RouteStep step in steps){
      //   retList.addAll(DecodePolyline.decode(step.polyline.points));
      // }
      // return retList;
    } else {
      // _updateRoute = true;
      startLocation = LatLng(0.0, 0.0);
      endLocation = LatLng(0.0, 0.0);
      lastIndexInRouteStep = 0;
      outOfRoute.clear();
      markers.clear();
      return [];
      // throw Exception('Failed to load directions');
    }
  }

  static Map<String, dynamic> _latLngToJson(LatLng p) => {
    'lat': p.latitude,
    'lng': p.longitude,
  };

  static LatLng _latLngFromJson(Map<String, dynamic> json) =>
      LatLng(json['lat'], json['lng']);

  Map<String, dynamic> toJson() {
    return {
      'startLocation': _latLngToJson(startLocation),
      'endLocation': _latLngToJson(endLocation),
      'currentLocation': _latLngToJson(currentLocation),
      'polylineCoordinates':
      polylineCoordinates.map(_latLngToJson).toList(),
      'outOfRoute':
      outOfRoute.map(_latLngToJson).toList(),
      'steps': steps.map((e) => e.toJson()).toList(),
      'lastIndexInRouteStep': lastIndexInRouteStep,
    };
  }

  factory LocationShared.fromJson(Map<String, dynamic> json) {
    final instance = LocationShared.getInstance();

    instance.startLocation =
        _latLngFromJson(json['startLocation']);
    instance.endLocation =
        _latLngFromJson(json['endLocation']);
    instance.currentLocation =
        _latLngFromJson(json['currentLocation']);

    instance.polylineCoordinates
      ..clear()
      ..addAll(
        (json['polylineCoordinates'] as List)
            .map((e) => _latLngFromJson(e)),
      );

    instance.outOfRoute
      ..clear()
      ..addAll(
        (json['outOfRoute'] as List)
            .map((e) => _latLngFromJson(e)),
      );

    instance.steps
      ..clear()
      ..addAll(
        (json['steps'] as List)
            .map((e) => RouteStep.fromJson(e)),
      );

    instance.lastIndexInRouteStep =
    json['lastIndexInRouteStep'];

    return instance;
  }

}