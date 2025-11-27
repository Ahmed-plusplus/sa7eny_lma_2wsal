import 'package:google_maps_flutter/google_maps_flutter.dart';

extension ListOfLatLngExtention on List<LatLng>{
  String get via {
    if(isEmpty) return "";
    String viaString = "";
    for(int i = 0; i < length; i++) {
      viaString += "via:${this[i].latitude},${this[i].longitude}${i+1==length ? "|" : ""}";
    }
    return viaString;
  }
}