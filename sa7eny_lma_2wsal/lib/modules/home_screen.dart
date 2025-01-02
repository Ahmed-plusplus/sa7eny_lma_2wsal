import 'package:flutter/material.dart';
import 'package:sa7eny_lma_2wsal/layouts/google_map.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MapLayout(),
    );
  }
}
