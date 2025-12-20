
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sa7eny_lma_2wsal/shared/location_shared.dart';
import 'package:sa7eny_lma_2wsal/shared/pair.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/local_notification.dart';
import 'package:shared_preferences/shared_preferences.dart';

ValueNotifier<int> isDestinationNear = ValueNotifier(0);
var _listener = () async {
  print(isDestinationNear.value);
  if (isDestinationNear.value > 0) {
    await LocalNotification.show(
      "Destination Near",
      "You are approaching your destination.",
    );
  }
};

StreamSubscription? _stream;

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  print('background service: started');
  LocalNotification.init();
  service.on('sendData').listen((map) async {
    LocationShared locationShared = LocationShared.fromJson(map?['locationShared']);
    print('background service: received locationShared data');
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
    var listener = locationShared.positionStream?.listen((pos) {
      debugPrint("service: 📍 ${pos.latitude}, ${pos.longitude}");
      locationShared.currentLocation = LatLng(pos.latitude, pos.longitude);
      double distToRoute = locationShared.findNearestDistanceWithRoute();
      Pair<double, double> distDurtToDest =
      locationShared.remainingDistanceDuration(speed: pos.speed);
      if (distToRoute >= 25) {
        locationShared.outOfRoute.add(locationShared.currentLocation);
        locationShared.createPolyline();
      }
      if(distDurtToDest.second <= 300) {
        // TODO:: push notification with sound
        isDestinationNear.value++;
      }
    });

    final prefs = await SharedPreferences.getInstance();
    _stream = Stream.periodic(Duration(seconds: 1)).listen((_) async {
      // try {
        print('stream: checking stop flag');
        await prefs.reload();
        var shouldStop = prefs.getBool('stop_service') ?? false;
        if (shouldStop) {
          print('Stop flag detected, stopping service...');
          await prefs.setBool('stop_service', false); // reset
          print('background service: stopped');
          service.invoke('closeAlarm');
          isDestinationNear.value = 0;
          listener?.cancel();
          isDestinationNear.removeListener(_listener);
          LocalNotification.dismissAll();
          service.stopSelf();
          _stream?.cancel();
        }
      // } catch (e) {
      //   print('Error checking stop flag: $e');
      // }
    });
    service.on('stopService').listen((event) {
      print('background service: stopped');
      service.invoke('closeAlarm');
      isDestinationNear.value = 0;
      _stream?.cancel();
      listener?.cancel();
      LocalNotification.dismissAll();
      isDestinationNear.removeListener(_listener);
      service.stopSelf();
    });
    // Future.delayed(
    //   const Duration(seconds: 10),
    //       () async {
    //     isDestinationNear.value++;
    //   },
    // );
  });

  // Timer.periodic(Duration(seconds: 2), (_) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final shouldStop = prefs.getBool('stop_service') ?? false;
  //   if (shouldStop) {
  //     listener?.cancel();
  //     service.stopSelf();
  //   }
  // });

  isDestinationNear.addListener(_listener);
  // var cancelNotificationListener = () {
  //   if(isDestinationNear.value == -1){
  //     print('background service: stopped');
  //     service.invoke('closeAlarm');
  //     isDestinationNear.value = 0;
  //     listener?.cancel();
  //     isDestinationNear.removeListener(_listener);
  //     service.stopSelf();
  //   }
  // };
  // isDestinationNear.addListener(cancelNotificationListener);


  // await LocalNotification.show(
  //   "Service Started",
  //   "Background service is running.",
  // );
}
