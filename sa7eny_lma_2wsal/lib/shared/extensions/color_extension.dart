import 'package:flutter/material.dart';

extension ColorCompat on Color {
  Color withValues({double? alpha}) {
    if (alpha != null) return withOpacity(alpha);
    return this;
  }
}