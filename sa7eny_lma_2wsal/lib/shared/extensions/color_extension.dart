import 'package:flutter/material.dart';

extension ColorExtension on Color {
  Color withValues({double? alpha}) {
    if (alpha != null) return withOpacity(alpha);
    return this;
  }
  Color invertColor(){
    return Color.fromARGB(alpha, 255 - red, 255 - green, 255 - blue);
  }
}