import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_places_autocomplete_text_field/google_places_autocomplete_text_field.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_cubit.dart';
import 'package:sa7eny_lma_2wsal/shared/location_shared.dart';
import 'package:sa7eny_lma_2wsal/shared/services/background_service.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/custom_utils.dart';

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
  LocationShared locationShared = LocationShared.getInstance();

  StreamSubscription<Position>? _subscription;
  late LocationChangedCubit _cubit;

  double _zoom = 3;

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
    locationShared.positionStream ??= Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        // intervalDuration: Duration(minutes: 1),
        distanceFilter: 25,
        // foregroundNotificationConfig: ForegroundNotificationConfig(
        //   notificationTitle: '📡 Location Tracking Active',
        //   notificationText: 'موقعك بيتحدث في الخلفية',
        //   enableWakeLock: true,
        // ),
      ),
    );
    _subscription = locationShared.positionStream?.listen((pos) async {
      debugPrint("📍 ${pos.latitude}, ${pos.longitude}");
      locationShared.currentLocation = LatLng(pos.latitude, pos.longitude);
      _zoom = await _mapController?.getZoomLevel() ?? 15;
      _zoom = _zoom == 3 ? 15 : _zoom;
      _mapController?.animateCamera(_animationPosition());
      double distToRoute = locationShared.findNearestDistanceWithRoute();
      Pair<double, double> distDurtToDest =
          locationShared.remainingDistanceDuration(speed: pos.speed);
      // Duration durationToDest = remainingTime(distance: distToDest, speed: pos.speed);
      Duration durationToDest =
          Duration(seconds: distDurtToDest.second.round());
      _updateDistanceDuration(
          distDurtToDest.first.toInt(), durationToDest, false);
      // if (widget.cubit.started && distToRoute >= 25) {
      //   locationShared.outOfRoute.add(locationShared.currentLocation);
      //   _createPolyline();
      // }
      // if (widget.cubit.started) {
      //   if(distDurtToDest.second <= 300) {
      //     // TODO:: push notification with sound
      //     isDestinationNear.value = 1;
      //     if (mounted) {
      //       CustomUtils.showToast(context: context,
      //           text: '${durationToDest.toString()} remaining');
      //     }
      //   }
      // }
    });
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
          target: locationShared.currentLocation,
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
          target: locationShared.startLocation,
          zoom: 3,
        ),
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
          controller.animateCamera(locationShared.currentLocation.longitude == 0.0 &&
                  locationShared.currentLocation.latitude == 0.0
              ? CameraUpdate.zoomTo(_zoom)
              : _animationPosition());
          _controller.complete(controller);
          MapCreatedCubit mapCreatedCubit = MapCreatedCubit.get(context);
          mapCreatedCubit.mapCreated();
        },
        polylines: _cubit.polylines,
        markers: locationShared.markers,
        mapToolbarEnabled: true,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        trafficEnabled: true,
        onLongPress: (latlng) => detectDestination(latlng),
        onTap: (latlng) {
          locationShared.startLocation = LatLng(0.0, 0.0);
          locationShared.endLocation = LatLng(0.0, 0.0);
          locationShared.lastIndexInRouteStep = 0;
          locationShared.outOfRoute.clear();
          locationShared.markers.clear();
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
            type: MaterialType.card,
            child: child,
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
    locationShared.startLocation = locationShared.currentLocation;
    locationShared.endLocation = latlng;
    // if (locationShared.markers.length == 2) {
    locationShared.markers.clear();
    locationShared.markers.add(Marker(
      markerId: MarkerId('start'),
      position: locationShared.startLocation,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    ));
    // }
    locationShared.markers.add(Marker(
      markerId: MarkerId('end'),
      position: locationShared.endLocation,
    ));
    _createPolyline();
  }

  void _createPolyline() {
    locationShared.createPolyline(_updateDistanceDuration)
        .then((x) => _cubit.polylineChanged(polylineCoordinates: locationShared.polylineCoordinates));
  }
}
