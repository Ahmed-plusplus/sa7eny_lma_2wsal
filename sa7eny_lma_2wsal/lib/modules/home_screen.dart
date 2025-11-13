import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
import 'package:sa7eny_lma_2wsal/layouts/custom_tracking.dart';
import 'package:sa7eny_lma_2wsal/layouts/google_map.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AlarmReadyCubit _cubit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                color: Colors.blue,
              );
            }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AppBar(
        title: const Text('صحينى لما اوصل'),
        backgroundColor: Colors.lightBlueAccent,
      ),
    );
  }

  IconData alarmIconChanged() {
    print('Time in icon: ${DateTime.now()}');
    return _cubit.started ? Icons.alarm_off : Icons.alarm_add;
  }
}
