import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_states.dart';

class AlarmReadyCubit extends Cubit<AlarmReadyStates> {

  AlarmReadyCubit() : super(AlarmReadyInitStates());

  static AlarmReadyCubit get(context) => BlocProvider.of(context);

  bool started = false;

  void changeStartState(){
    started = !started;
    emit(ChangingStartState());
  }

}