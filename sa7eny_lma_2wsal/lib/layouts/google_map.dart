import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_cubit.dart';
import 'dart:convert';

import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_cubit.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/list_of_latlng_extention.dart';
import 'package:toast/toast.dart';

class MapLayout extends StatefulWidget {
  const MapLayout({super.key, required this.cubit});

  final AlarmReadyCubit cubit;

  @override
  State<MapLayout> createState() => MapLayoutState();
}

class MapLayoutState extends State<MapLayout> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? _mapController;
  LatLng _startLocation = LatLng(0.0, 0.0),
      _endLocation = LatLng(0.0, 0.0),
      _currentLocation = LatLng(0.0, 0.0);
  StreamSubscription<Position>? _subscription;
  late LocationChangedCubit _cubit;

  // List to store polyline coordinates
  final List<LatLng> _polylineCoordinates = [];

  final List<LatLng> _outOfRoute = [];

  final Set<Marker> _markers = {};

  bool _updateRoute = true;
  double _zoom = 3;

  // Future<Position> _determinePosition() async {
  void _checkPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return;
      // return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.
        return;
        // return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return;
      // return Future.error(
      //     'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    // return await Geolocator.getCurrentPosition();
    _subscription = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        // intervalDuration: Duration(minutes: 5),
        distanceFilter: 25,
        // foregroundNotificationConfig: ForegroundNotificationConfig(
        //   notificationTitle: '📡 Location Tracking Active',
        //   notificationText: 'موقعك بيتحدث في الخلفية',
        //   enableWakeLock: true,
        // ),
      ),
    ).listen((pos) async {
      debugPrint("📍 ${pos.latitude}, ${pos.longitude}");
      _currentLocation = LatLng(pos.latitude, pos.longitude);
      _zoom = await _mapController?.getZoomLevel() ?? 15;
      _zoom = _zoom == 3 ? 15 : _zoom;
      _mapController?.animateCamera(_animationPosition());
      if(_updateRoute){
        _updateRoute = false;
        _createPolyline(false);
      } else {
        double distToRoute = findNearestDistanceWithRoute();
        double distToDest = remainingDistance();
        Duration durationToDest = remainingTime(distance: distToDest, speed: pos.speed);
        _updateDistanceDuration(distToRoute.toInt(), durationToDest, false);
        if(distToRoute >= 25){
          _outOfRoute.add(_currentLocation);
          _createPolyline(true);
        }
      }
    });
  }

  void _createPolyline(bool drawPolygon) async {
    if(drawPolygon) {
      _polylineCoordinates.clear();
      if (_endLocation.latitude != 0.0 ||
          _endLocation.longitude != 0.0) {
        // Add start and end points to the coordinates list
        _polylineCoordinates.addAll(
            await getRouteCoordinates(_startLocation, _endLocation, _currentLocation));
        // Add the polyline to the set
      } else {
        _updateRoute = true;
      }
      _cubit.polylineChanged(polylineCoordinates: _polylineCoordinates);
    } else if (_endLocation.latitude != 0.0 ||
        _endLocation.longitude != 0.0) {
      getRouteCoordinates(_startLocation, _endLocation, _currentLocation);
    } else {
      _updateRoute = true;
    }
  }

  Future<List<LatLng>> getRouteCoordinates(LatLng start, LatLng end, LatLng current) async {
    // final String apiKey = 'AIzaSyCRl-iFUmIDicfesVoB-BVNWzuElOm26eU';
    // final String apiKey = 'AIzaSyCuTilAfnGfkZtIx0T3qfeOmWZ_N2LpoY';
    // final String apiKey = 'AIzaSyBW6jhkyH-568FLRlcx6m3I7N7bsltNZ_k';
    // final String apiKey = 'AIzaSyBAdArlTNzvuhPmgueDabNmmdvujzGx9d0';
    final String apiKey = 'AIzaSyDY3EjFvbEcS98KkUoxhuzdlxR09FYfimc';
    final String url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}"
        "&departure_time=now&traffic_model=best_guess"
        "${_outOfRoute.isEmpty ? "" :"&waypoints=${_outOfRoute.via}"}"
        "&key=$apiKey";
    // 'https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$apiKey';
    print(url);
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    debugPrint(data.toString());

    if (data['status'] == 'OK') {
      String points = data['routes'][0]['overview_polyline']['points'];
      if(widget.cubit.started){
        int duration = data['routes'][0]['legs'][0]['duration']['value'];
        int distance = data['routes'][0]['legs'][0]['distance']['value'];
        String durationText = data['routes'][0]['legs'][0]['duration']['text'];
        _updateDistanceDuration(distance, Duration(seconds: duration), true);
        if(duration <= 300){
          // TODO:: push notification with sound
          showToast(context, '$durationText remaining');
        }
      }
      Future.delayed(Duration(minutes: 5), () => _updateRoute = true);
      return decodePolyline(points);
    } else {
      _updateRoute = true;
      throw Exception('Failed to load directions');
    }
  }

  List<LatLng> decodePolyline(String encoded) {
    List<LatLng> polylineCoordinates = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      polylineCoordinates.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return polylineCoordinates;
  }

  void showToast(BuildContext context, String text){
    ToastContext().init(context);
    Toast.show(text, duration: 5, backgroundColor: Colors.white38, textStyle: const TextStyle(color: Colors.black));
  }

  double findNearestDistanceWithRoute() {
    double minDist = double.infinity;

    for (int i = 0; i < _polylineCoordinates.length; i++) {
      double d = _distance(_currentLocation, _polylineCoordinates[i]);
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

  double remainingDistance() {
    if (_polylineCoordinates.isEmpty) return 0;
    int index = nearestPointIndex(_currentLocation);

    double dist = _distance(_currentLocation, _polylineCoordinates[index]);
    for (int i = index; i < _polylineCoordinates.length - 1; i++) {
      dist += _distance(_polylineCoordinates[i], _polylineCoordinates[i + 1]);
    }
    return dist;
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

    for (int i = 0; i < _polylineCoordinates.length; i++) {
      double d = _distance(userLoc, _polylineCoordinates[i]);
      if (d < minDist) {
        minDist = d;
        index = i;
      }
    }
    return index;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkPermission();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationChangedCubit, LocationChangedStates>(
        listener: (context, state) {},
        builder: (context, state) {
          _cubit = LocationChangedCubit.get(context);
          return GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: _startLocation,
              zoom: 3,
            ),
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              controller.animateCamera(_currentLocation.longitude == 0.0 &&
                      _currentLocation.latitude == 0.0
                  ? CameraUpdate.zoomTo(_zoom)
                  : _animationPosition()
              );
              _controller.complete(controller);
              MapCreatedCubit mapCreatedCubit = MapCreatedCubit.get(context);
              mapCreatedCubit.mapCreated();
            },
            polylines: _cubit.polylines,
            markers: _markers,
            mapToolbarEnabled: true,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            trafficEnabled: true,
            onLongPress: (latlng) {
              _startLocation = _currentLocation;
              _endLocation = latlng;
              // if (_markers.length == 2) {
                _markers.clear();
                _markers.add(Marker(
                  markerId: MarkerId('start'),
                  position: _startLocation,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueBlue),
                ));
              // }
              _markers.add(Marker(
                markerId: MarkerId('end'),
                position: _endLocation,
              ));
              _updateRoute = true;
              _createPolyline(true);
            },
            onTap: (latlng) {
              _startLocation = LatLng(0.0, 0.0);
              _endLocation = LatLng(0.0, 0.0);
              _outOfRoute.clear();
              _markers.clear();
              _updateRoute = true;
              _createPolyline(true);
            },
          );
        });
  }

  _animationPosition() => CameraUpdate.newCameraPosition(
    CameraPosition(
      target: _currentLocation,
      zoom: _zoom,
    ),
  );

  void _updateDistanceDuration(int distance, Duration duration, bool forceChange) {
    if(mounted) {
      DistanceDurationCubit distanceDurationCubit = DistanceDurationCubit.get(context);
      distanceDurationCubit.setDistanceDuration(meters: distance, time: duration, forceChange: forceChange);
    }
  }

}
