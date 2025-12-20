import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_states.dart';
import 'package:sa7eny_lma_2wsal/shared/location_shared.dart';
import 'package:sa7eny_lma_2wsal/shared/services/custom_background_service.dart';

class AlarmReadyCubit extends Cubit<AlarmReadyStates> {

  final service = CustomBackgroundService.getInstance().service;

  AlarmReadyCubit() : super(AlarmReadyInitStates()) {
    service.on('closeAlarm').listen((event) {
      started = false;
      emit(ChangingStartState());
    });
  }

  static AlarmReadyCubit get(context) => BlocProvider.of(context);

  bool started = false;

  void changeStartState() async{
    started = !started;
    if(started){
      service.startService();
      Future.delayed(Duration(seconds: 1), () {
        service.invoke('sendData', {
          'locationShared': LocationShared.getInstance(),
        });
      });
    } else {
      if (await service.isRunning()) {
        service.invoke('stopService');
      }
    }
    emit(ChangingStartState());
  }

}