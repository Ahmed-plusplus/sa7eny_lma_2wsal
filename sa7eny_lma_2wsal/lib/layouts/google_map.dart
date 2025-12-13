import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_places_autocomplete_text_field/google_places_autocomplete_text_field.dart';
import 'package:http/http.dart' as http;
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_cubit.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/custom_utils.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';

import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_cubit.dart';
import 'package:sa7eny_lma_2wsal/layouts/custom_icon.dart';
import 'package:sa7eny_lma_2wsal/models/route_step.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/list_of_latlng_extention.dart';
import 'package:sa7eny_lma_2wsal/shared/pair.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/decoder.dart';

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

  final List<RouteStep> steps = [];

  final Set<Marker> _markers = {};

  // Timer? _timer;

  // bool _updateRoute = true;
  double _zoom = 3;
  int lastIndexInRouteStep = 0;

  TextEditingController textController = TextEditingController();

  final String _sessionToken = const Uuid().v4();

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
      double distToRoute = findNearestDistanceWithRoute();
      Pair<double, double> distDurtToDest =
          remainingDistanceDuration(speed: pos.speed);
      // Duration durationToDest = remainingTime(distance: distToDest, speed: pos.speed);
      Duration durationToDest =
          Duration(seconds: distDurtToDest.second.round());
      _updateDistanceDuration(
          distDurtToDest.first.toInt(), durationToDest, false);
      if (widget.cubit.started && distToRoute >= 25) {
        _outOfRoute.add(_currentLocation);
        _createPolyline();
      }
    });
  }

  void _createPolyline() async {
    _polylineCoordinates.clear();
    if (_endLocation.latitude != 0.0 || _endLocation.longitude != 0.0) {
      // Add start and end points to the coordinates list
      _polylineCoordinates.addAll(await getRouteCoordinates(
          _startLocation, _endLocation));
      // Add the polyline to the set
    }
    _cubit.polylineChanged(polylineCoordinates: _polylineCoordinates);
  }

  Future<List<LatLng>> getRouteCoordinates(
      LatLng start, LatLng end) async {
    // final String apiKey = 'AIzaSyCRl-iFUmIDicfesVoB-BVNWzuElOm26eU';
    // final String apiKey = 'AIzaSyCuTilAfnGfkZtIx0T3qfeOmWZ_N2LpoY';
    // final String apiKey = 'AIzaSyBW6jhkyH-568FLRlcx6m3I7N7bsltNZ_k';
    // final String apiKey = 'AIzaSyBAdArlTNzvuhPmgueDabNmmdvujzGx9d0';
    // final String apiKey = 'AIzaSyDY3EjFvbEcS98KkUoxhuzdlxR09FYfimc';
    final String apiKey = dotenv.get('GOOGLE_MAPS_API_KEY');
    final String url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}"
        "&departure_time=now&traffic_model=best_guess"
        "${_outOfRoute.isEmpty ? "" : "&waypoints=${_outOfRoute.via}"}"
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
      _updateDistanceDuration(distance, Duration(seconds: duration), true);
      if (widget.cubit.started && duration <= 300) {
        // TODO:: push notification with sound
        if (mounted) {
          CustomUtils.showToast(context: context, text: '$durationText remaining');
        }
      }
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
      _startLocation = LatLng(0.0, 0.0);
      _endLocation = LatLng(0.0, 0.0);
      lastIndexInRouteStep = 0;
      _outOfRoute.clear();
      _markers.clear();
      if(mounted) {
        CustomUtils.showToast(context: context, text: 'فشل فى تحديد المسار');
      }
      return [];
      // throw Exception('Failed to load directions');
    }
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

  double remainingDistanceOffline() {
    if (_polylineCoordinates.isEmpty) return 0;
    int index = nearestPointIndex(_currentLocation);

    double dist = _distance(_currentLocation, _polylineCoordinates[index]);
    for (int i = index; i < _polylineCoordinates.length - 1; i++) {
      dist += _distance(_polylineCoordinates[i], _polylineCoordinates[i + 1]);
    }
    return dist;
  }

  Pair<double, double> remainingDistanceDuration({required double speed}) {
    if (steps.isEmpty) return Pair(first: 0, second: 0);
    if (speed < 0.5) speed = 0.5;
    Pair<int, int> index =
        nearestPointOnlineIndex(_currentLocation, lastIndexInRouteStep);

    lastIndexInRouteStep = index.first;

    double dist = _distance(
        _currentLocation, steps[index.first].polyline.coordinate[index.second]);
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

    for (int i = 0; i < _polylineCoordinates.length; i++) {
      double d = _distance(userLoc, _polylineCoordinates[i]);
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
    // if(_timer != null && _timer!.isActive){
    //   _timer!.cancel();
    // }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationChangedCubit, LocationChangedStates>(
        listener: (context, state) {},
        builder: (context, state) {
          _cubit = LocationChangedCubit.get(context);
          return Stack(
            alignment: Alignment.topLeft,
            children: [
              _googleMap(),
              _searchField(),
            ],
          );
        });
  }

  CameraUpdate _animationPosition() => CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _currentLocation,
          zoom: _zoom,
        ),
      );

  void _updateDistanceDuration(
      int distance, Duration duration, bool forceChange) {
    if (mounted) {
      DistanceDurationCubit distanceDurationCubit =
          DistanceDurationCubit.get(context);
      distanceDurationCubit.setDistanceDuration(
          meters: distance, time: duration, forceChange: forceChange);
    }
  }

  Widget _googleMap() => GoogleMap(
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
              : _animationPosition());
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
        onLongPress: (latlng) => detectDestination(latlng),
        onTap: (latlng) {
          _startLocation = LatLng(0.0, 0.0);
          _endLocation = LatLng(0.0, 0.0);
          lastIndexInRouteStep = 0;
          _outOfRoute.clear();
          _markers.clear();
          _createPolyline();
          if (widget.cubit.started) {
            widget.cubit.changeStartState();
          }
        },
      );

  Widget _searchField() => Padding(
        padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 60.0),
        child: GooglePlacesAutoCompleteTextFormField(
          config: GoogleApiConfig(
            apiKey: dotenv.get('GOOGLE_MAPS_API_KEY'),
            sessionToken: _sessionToken,
            fetchPlaceDetailsWithCoordinates: true, // if you require the coordinates from the place details
            countries: [WidgetsBinding.instance.platformDispatcher.locale.countryCode!.toLowerCase()],
          ),
          textEditingController: textController,
          // proxyURL: "https://your-proxy.com/", // only needed if you build for the web
          // debounceTime: 400, // defaults to 600 ms
          // countries: ["de"], // optional, by default the list is empty (no restrictions)
          decoration: InputDecoration(
            hintText: 'إبحث عن وجهتك',
            // hintText: 'Search on your destination',
            hintStyle: const TextStyle(color: Colors.orange),
            // labelText: 'الوجهة',
            // labelStyle: TextStyle(color: Colors.orange),
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.orange,
              ),
            ),
            fillColor: Colors.white,
            filled: true,
            prefixIcon: const CustomIcon(icon: Icons.search),
            suffixIcon: IconButton(
              onPressed: () => textController.text = '',
              icon: const CustomIcon(icon: Icons.cancel_outlined),
            ),
            focusColor: Colors.orange,
            focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.orange,
                  width: 2.0,
                ),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.orange,
              ),
            ),
            hoverColor: Colors.orange,
            helperStyle: TextStyle(color: Colors.orange),
            counterStyle: TextStyle(color: Colors.orange),
            labelStyle: TextStyle(color: Colors.orange),
            floatingLabelStyle: TextStyle(color: Colors.orange),
          ),
          textInputAction: TextInputAction.done,
                          //TextInputAction.search, // if it's possible to search on input place
          // onFieldSubmitted: (inputText){
          //
          // },
          predictionsStyle: TextStyle(
            color: Colors.orange,
          ),
          style: TextStyle(color: Colors.orange),
          overlayContainerBuilder: (child) => Material(
            elevation: 1.0,
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: child,
            type: MaterialType.card,
          ),
          onTapOutside: (event) => Future.delayed(Duration(milliseconds: 200,), () => mounted ? FocusScope.of(context).unfocus(): null),
          onPredictionWithCoordinatesReceived: (prediction) {
            // this method will return latlng with place detail
            print("Coordinates: (${prediction.lat},${prediction.lng})");
            detectDestination(LatLng(double.parse(prediction.lat ?? "0.0"),
                double.parse(prediction.lng ?? "0.0")));
          }, // this callback is called when fetchCoordinates is true
          onSuggestionClicked: (prediction) {
            textController.text = prediction.description ?? '';
            textController.selection = TextSelection.fromPosition(TextPosition(
                offset: prediction.description == null
                    ? 0
                    : prediction.description!.length));
          },
        ),
      );

  void detectDestination(LatLng latlng) {
    _startLocation = _currentLocation;
    _endLocation = latlng;
    // if (_markers.length == 2) {
    _markers.clear();
    _markers.add(Marker(
      markerId: MarkerId('start'),
      position: _startLocation,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    ));
    // }
    _markers.add(Marker(
      markerId: MarkerId('end'),
      position: _endLocation,
    ));
    _createPolyline();
  }
}
