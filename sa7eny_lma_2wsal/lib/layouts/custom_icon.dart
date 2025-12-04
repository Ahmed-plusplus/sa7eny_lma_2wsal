import 'package:flutter/material.dart';

class CustomIcon extends StatefulWidget {
  const CustomIcon({super.key, required this.icon, this.color = Colors.orange});

  final IconData icon;
  final Color color;

  @override
  State<CustomIcon> createState() => _CustomIconState();
}

class _CustomIconState extends State<CustomIcon> {
  @override
  Widget build(BuildContext context) {
    return Icon(
      widget.icon,
      color: widget.color,
    );
  }
}
