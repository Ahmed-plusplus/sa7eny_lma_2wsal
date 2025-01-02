import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MapLayout extends StatefulWidget {
  const MapLayout({super.key});

  @override
  State<MapLayout> createState() => MapLayoutState();
}

class MapLayoutState extends State<MapLayout> {

  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  Position? _currentPosition, _destinationPosition;
  LatLng _currentLocation = LatLng(0.0, 0.0), _destinationLocation = LatLng(0.0, 0.0);

  // List to store polyline coordinates
  List<LatLng> _polylineCoordinates = [];

  // Set of polylines
  Set<Polyline> _polylines = {};

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return Future.error('Location services are disabled.');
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
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return await Geolocator.getCurrentPosition();
  }

  void _createPolyline() {
    // Add start and end points to the coordinates list
    _polylineCoordinates.add(_currentLocation);
    _polylineCoordinates.add(_destinationLocation);

    // Add the polyline to the set
    setState(() {
      _polylines.add(Polyline(
        polylineId: PolylineId("path"),
        points: _polylineCoordinates,
        color: Colors.red,
        width: 5,
      ));
    });
  }

  Future<List<LatLng>> getRouteCoordinates(LatLng start, LatLng end) async {
    final String apiKey = 'AIzaSyCRl-iFUmIDicfesVoB-BVNWzuElOm26eU';
    final String url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$apiKey';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data['status'] == 'OK') {
      List<dynamic> points =
      data['routes'][0]['overview_polyline']['points'];
      return decodePolyline(points.toString());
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
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      polylineCoordinates.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return polylineCoordinates;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _determinePosition().then((position){
      setState(() {
        _currentPosition = position;
        _destinationPosition = position;
        _currentLocation = LatLng(_currentPosition?.latitude??0.0, _currentPosition?.longitude??0.0);
        _destinationLocation = _currentLocation;
      });
    }).catchError((e)=> print('error: ${e.toString()}'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        mapType: MapType.hybrid,
        initialCameraPosition: CameraPosition(
          target: _currentLocation,
          zoom: 6,
        ),
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
        polylines: _polylines,
        markers: {
          Marker(markerId: MarkerId('start'), position: _currentLocation),
          Marker(markerId: MarkerId('end'), position: _destinationLocation),
        },
      ),
    );
  }

}
