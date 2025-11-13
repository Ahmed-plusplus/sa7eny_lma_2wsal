// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:live_tracking_map/live_tracking_map.dart';
//
// class CustomTracking extends StatefulWidget {
//   @override
//   _CustomTrackingState createState() => _CustomTrackingState();
// }
//
// class _CustomTrackingState extends State<CustomTracking> {
//   LatLng? currentLocation;
//   String etaText = '';
//   String distanceText = '';
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Custom Tracking')),
//       body: Column(
//         children: [
//           Expanded(
//             child: LiveTrackingMapWidget(
//               destination: const LatLng(30.314850, 31.314357),
//               pickUpLocation: const LatLng(30.0537097, 31.4341895),
//               mapService: GoogleMapService(
//                 apiKey: "AIzaSyDY3EjFvbEcS98KkUoxhuzdlxR09FYfimc",
//               ),
//               // Provide custom location updates
//               currentLocation: currentLocation,
//               onRoutePointsUpdate: (points) {
//                 // Handle route updates
//               },
//               onDistanceUpdate: (distance) {
//                 if (mounted) {
//                   setState(() {
//                     distanceText = '${(distance / 1000).toStringAsFixed(1)} km';
//                   });
//                 }
//               },
//               onETAUpdate: (eta) {
//                 if (mounted) {
//                   setState(() {
//                     etaText = eta.inMinutes > 0 ? '${eta.inMinutes} min' : 'Arrived';
//                   });
//                 }
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Example of custom location update
//   void updateLocation(LatLng newLocation) {
//     setState(() {
//       currentLocation = newLocation;
//     });
//   }
// }