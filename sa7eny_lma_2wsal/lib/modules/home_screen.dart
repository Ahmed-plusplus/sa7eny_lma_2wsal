import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_states.dart';
import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_cubit.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_states.dart';
import 'package:sa7eny_lma_2wsal/layouts/banner_ad_widget.dart';
import 'package:sa7eny_lma_2wsal/layouts/custom_icon.dart';
import 'package:sa7eny_lma_2wsal/layouts/google_map.dart';
import 'package:sa7eny_lma_2wsal/layouts/interstitial_ad_screen.dart';
import 'package:sa7eny_lma_2wsal/modules/settings_screen.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/color_extension.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/custom_utils.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/network_connection.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AlarmReadyCubit _cubit;
  InterstitialAdScreen interstitialAdScreen = InterstitialAdScreen();

  @override
  void dispose() {
    // TODO: implement dispose
    interstitialAdScreen.dispose();
    NetworkConnection.dispose();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    NetworkConnection.init(context);
  }

  @override
  Widget build(BuildContext context) {
    var heightScreen = MediaQuery.of(context).size.height;
    return Stack(
      children: [
        _homeScreen(),
        _splashScreen(heightScreen),
      ],
    );
  }

  Widget _createDistanceDurationWidget() => BlocConsumer<DistanceDurationCubit, DistanceDurationStates>(
      listener: (context, state) {},
      builder: (context, state) {
        DistanceDurationCubit distanceDurationCubit = DistanceDurationCubit.get(context);
        return Text(
          distanceDurationCubit.getDistanceDuration(),
          style: TextStyle(
            backgroundColor: Colors.white,
          ),
        );
      }
    );

  Widget _floatingButton() => FloatingActionButton(
      onPressed: () => interstitialAdScreen.start(() {
        if(!_cubit.started && LocationChangedCubit.get(context).polylines.isEmpty){
          CustomUtils.showToast(context: context, text: 'يجب تحديد المسار أولاً');
          return;
        }
        _cubit.changeStartState();
      }),
      backgroundColor: Colors.white,
      child: CustomIcon(icon: _cubit.started ? Icons.alarm_off : Icons.alarm_add,),
    );

  AppBar _appBar() => AppBar(
    title: Text(
      'صحينى لما اوصل',
      style:
      TextStyle(color: Colors.orangeAccent.shade100.invertColor()),
    ),
    backgroundColor: Colors.orangeAccent.shade100,
    actions: [
      // IconButton(onPressed: () => interstitialAdScreen.start(), icon: Icon(Icons.ac_unit))
    //   IconButton(
    //     onPressed: () => CustomUtils.navigation(context, SettingsScreen()),
    //     icon: Icon(Icons.settings),
    //   ),
    ],
  );

  Widget _splashScreen(double height) => BlocConsumer<MapCreatedCubit, MapCreatedStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.bottomCenter,
          padding: EdgeInsets.only(bottom: height / 10.0),
          decoration: state is MapAlreadyCreated
              ? null
              : BoxDecoration(
            color: Colors.orange.shade100,
            image: DecorationImage(
              image: AssetImage(
                'assets/images/splash.jpeg',
              ),
              // fit: BoxFit.cover,
            ),
          ),
          child: state is MapAlreadyCreated
              ? null
              : Text(
            'ارتاح فى طريقك',
            style: TextStyle(
              color: Colors.orange.shade100.invertColor(),
              decoration: TextDecoration.none,
              fontSize: 36,
            ),
          ),
        );
      });

  Widget _homeScreen() => Scaffold(
    body: Column(
      children: [
        BannerAdWidget(),
        Expanded(
          child: MapLayout(
            cubit: AlarmReadyCubit.get(context),
          ),
        ),
        // Expanded(child: CustomTracking()),
      ],
    ),
    floatingActionButton: BlocConsumer<AlarmReadyCubit, AlarmReadyStates>(
        listener: (context, state) {},
        builder: (context, state) {
          _cubit = AlarmReadyCubit.get(context);
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if(_cubit.started)
                _createDistanceDurationWidget(),
              _floatingButton(),
            ],
          );
        }),
    floatingActionButtonLocation:
    FloatingActionButtonLocation.centerFloat,
    appBar: _appBar(),
  );
}
