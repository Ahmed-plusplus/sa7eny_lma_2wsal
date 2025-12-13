import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_cubit.dart';
import 'package:sa7eny_lma_2wsal/modules/home_screen.dart';
import 'package:sa7eny_lma_2wsal/shared/bloc_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(MobileAds.instance.initialize());
  Bloc.observer = MyBlocObserver();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocationChangedCubit()),
        BlocProvider(create: (context) => AlarmReadyCubit()),
        BlocProvider(create: (context) => MapCreatedCubit()),
        BlocProvider(create: (context) => DistanceDurationCubit()),
      ],
      child: MaterialApp(
        title: 'Sa7eny lma 2wsal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
