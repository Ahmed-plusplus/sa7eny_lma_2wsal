import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'dart:convert';

import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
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
  LatLng _currentLocation = LatLng(0.0, 0.0),
      _destinationLocation = LatLng(0.0, 0.0);
  StreamSubscription<Position>? _subscription;
  late LocationChangedCubit _cubit;

  // List to store polyline coordinates
  final List<LatLng> _polylineCoordinates = [];

  final Set<Marker> _markers = {};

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
        // accuracy: LocationAccuracy.high,
        intervalDuration: Duration(minutes: 1),
        // distanceFilter: 10,
        // foregroundNotificationConfig: ForegroundNotificationConfig(
        //   notificationTitle: '📡 Location Tracking Active',
        //   notificationText: 'موقعك بيتحدث في الخلفية',
        //   enableWakeLock: true,
        // ),
      ),
    ).listen((pos) async {
      debugPrint("📍 ${pos.latitude}, ${pos.longitude}");
      debugPrint("diff: ${(pos.latitude - _currentLocation.latitude) *
          (pos.latitude - _currentLocation.latitude) +
          (pos.longitude - _currentLocation.longitude) *
              (pos.longitude - _currentLocation.longitude)}");
      debugPrint("diff: ${10000 * 1.0 / 111195.0 * 1.0 / 111195.0}");

      if ((pos.latitude - _currentLocation.latitude) *
                  (pos.latitude - _currentLocation.latitude) +
              (pos.longitude - _currentLocation.longitude) *
                  (pos.longitude - _currentLocation.longitude) <
          10000 * 1.0 / 111195.0 * 1.0 / 111195.0) {
        return;
      }
      _currentLocation = LatLng(pos.latitude, pos.longitude);
      _zoom = await _mapController?.getZoomLevel() ?? 14;
      _zoom = _zoom == 3 ? 14 : _zoom;
      int length = _markers.length;
      _markers.clear();
      _markers.add(Marker(
        markerId: MarkerId('start'),
        position: _currentLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ));
      _mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _currentLocation,
          zoom: _zoom,
        ),
      ));
      if (length == 2) {
        _markers.add(Marker(
          markerId: MarkerId('end'),
          position: _destinationLocation,
        ));
      }
      _createPolyline();
    });
  }

  void _createPolyline() async {
    _polylineCoordinates.clear();
    if (_destinationLocation.latitude != 0.0 ||
        _destinationLocation.longitude != 0.0) {
      // Add start and end points to the coordinates list
      _polylineCoordinates.addAll(
          await getRouteCoordinates(_currentLocation, _destinationLocation));
    }
    // Add the polyline to the set
    _cubit.polylineChanged(polylineCoordinates: _polylineCoordinates);
  }

  Future<List<LatLng>> getRouteCoordinates(LatLng start, LatLng end) async {
    // final String apiKey = 'AIzaSyCRl-iFUmIDicfesVoB-BVNWzuElOm26eU';
    // final String apiKey = 'AIzaSyCuTilAfnGfkZtIx0T3qfeOmWZ_N2LpoY';
    // final String apiKey = 'AIzaSyBW6jhkyH-568FLRlcx6m3I7N7bsltNZ_k';
    // final String apiKey = 'AIzaSyBAdArlTNzvuhPmgueDabNmmdvujzGx9d0';
    final String apiKey = 'AIzaSyDY3EjFvbEcS98KkUoxhuzdlxR09FYfimc';
    final String url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&departure_time=now&traffic_model=best_guess&key=$apiKey";
    // 'https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$apiKey';
    print(url);
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    debugPrint(data.toString());

    if (data['status'] == 'OK') {
      String points = data['routes'][0]['overview_polyline']['points'];
      if(widget.cubit.started){
        int duration = data['routes'][0]['legs']['duration']['value'];
        String durationText = data['routes'][0]['legs']['duration']['text'];
        if(duration <= 300){
          showToast(context, '$durationText remaining');
        }
      }
      return decodePolyline(points);
    } else {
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
    Toast.show(text, duration: 2, backgroundColor: Colors.white38, textStyle: const TextStyle(color: Colors.black));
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
              target: _currentLocation,
              zoom: 3,
            ),
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              controller.animateCamera(_currentLocation.longitude == 0.0 &&
                      _currentLocation.latitude == 0.0
                  ? CameraUpdate.zoomTo(_zoom)
                  : CameraUpdate.newCameraPosition(
                      CameraPosition(
                        target: _currentLocation,
                        zoom: _zoom,
                      ),
                    ));
              _controller.complete(controller);
            },
            polylines: _cubit.polylines,
            markers: _markers,
            onLongPress: (latlng) {
              _destinationLocation = latlng;
              if (_markers.length == 2) {
                _markers.clear();
                _markers.add(Marker(
                  markerId: MarkerId('start'),
                  position: _currentLocation,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueBlue),
                ));
              }
              _markers.add(Marker(
                markerId: MarkerId('end'),
                position: _destinationLocation,
              ));
              _createPolyline();
            },
            onTap: (latlng) {
              _destinationLocation = LatLng(0.0, 0.0);
              _markers.clear();
              _markers.add(Marker(
                markerId: MarkerId('start'),
                position: _currentLocation,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueBlue),
              ));
              _createPolyline();
            },
          );
        });
  }
}
