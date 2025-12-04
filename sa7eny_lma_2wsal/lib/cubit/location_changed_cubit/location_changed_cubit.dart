import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocationChangedCubit extends Cubit<LocationChangedStates>{

  LocationChangedCubit() :super(LocationChangedInitStates());

  static LocationChangedCubit get(context) => BlocProvider.of(context);

  // Set of polylines
  final Set<Polyline> polylines = {};

  void polylineChanged({
    required List<LatLng> polylineCoordinates,
}){
    polylines.clear();
    if(polylineCoordinates.isNotEmpty) {
      polylines.add(Polyline(
        polylineId: PolylineId("path"),
        points: polylineCoordinates,
        color: Colors.red,
        width: 5,
      ));
    }
    emit(PolylineChangedStates());
  }

}