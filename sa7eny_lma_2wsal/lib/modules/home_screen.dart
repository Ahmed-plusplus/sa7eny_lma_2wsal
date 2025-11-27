import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_states.dart';
import 'package:sa7eny_lma_2wsal/layouts/google_map.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/color_extension.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AlarmReadyCubit _cubit;

  @override
  Widget build(BuildContext context) {
    var heightScreen = MediaQuery.of(context).size.height;
    return Stack(
        children: [
          Scaffold(
          body: Column(
            children: [
              const SizedBox(
                width: double.maxFinite,
                height: 80,
              ),
              Expanded(
                child: MapLayout(
                  cubit: AlarmReadyCubit.get(context),
                ),
              ),
              // Expanded(child: CustomTracking()),
            ],
          ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                _cubit.changeStartState();
                print('started: ${_cubit.started}');
                print('Time in press: ${DateTime.now()}');
              },
              child: BlocConsumer<AlarmReadyCubit, AlarmReadyStates>(
                  listener: (context, state) {},
                  builder: (context, state) {
                    _cubit = AlarmReadyCubit.get(context);
                    return Icon(
                      alarmIconChanged(),
                      color: Colors.orange,
                    );
                  }),
              backgroundColor: Colors.white,
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
            appBar: AppBar(
              title: Text('صحينى لما اوصل', style: TextStyle(color: Colors.orangeAccent.shade100.invertColor()),),
              backgroundColor: Colors.orangeAccent.shade100,
            ),
          ),
          BlocConsumer<MapCreatedCubit, MapCreatedStates>(
            listener: (context, state) {},
            builder: (context, state) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.bottomCenter,
                padding: EdgeInsets.only(bottom: heightScreen / 10.0),
                decoration: state is MapAlreadyCreated ? null : BoxDecoration(
                  color: Colors.orange.shade100,
                  image: DecorationImage(image: AssetImage(
                      'assets/images/splash.jpeg',
                    ),
                    // fit: BoxFit.cover,
                  ),
                ),
                child: state is MapAlreadyCreated ? null : Text(
                  'ارتاح فى طريقك',
                  style: TextStyle(
                    color: Colors.orange.shade100.invertColor(),
                    decoration: TextDecoration.none,
                    fontSize: 36,
                  ),
                ),
              );
            }
          ),
        ],
      );
  }

  IconData alarmIconChanged() {
    print('Time in icon: ${DateTime.now()}');
    return _cubit.started ? Icons.alarm_off : Icons.alarm_add;
  }
}
