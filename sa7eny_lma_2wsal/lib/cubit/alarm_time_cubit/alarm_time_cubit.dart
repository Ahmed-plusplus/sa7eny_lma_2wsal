import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_time_cubit/alarm_time_states.dart';

class AlarmTimeCubit extends Cubit<AlarmTimeStates>{

  AlarmTimeCubit() : super(AlarmTimeInitStates()){
    time = 5; // get the value from shared preferences, default 5
  }

  static AlarmTimeCubit get(context) => BlocProvider.of(context);

  late int time;

  void increaseTime(){
    time++;
    // update time in shared preferences
    emit(AlarmTimeIncreaseState());
  }

  bool decreaseTime(){
    if(time == 1){
      return false;
    }
    time--;
    // update time in shared preferences
    emit(AlarmTimeDecreaseState());
    return true;
  }


}