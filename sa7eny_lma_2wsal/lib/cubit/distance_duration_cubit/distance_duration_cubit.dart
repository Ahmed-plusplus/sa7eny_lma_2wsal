import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/distance_duration_cubit/distance_duration_states.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/duration_extension.dart';

class DistanceDurationCubit extends Cubit<DistanceDurationStates> {
  DistanceDurationCubit() : super(DistanceDurationInitStates());

  static DistanceDurationCubit get(context) => BlocProvider.of(context);

  int kilometer = 1000000;
  int meter = 1000000000;
  Duration? duration;

  void setDistanceDuration({required int meters, required Duration time, forceChange = true}) {
    if(forceChange || meters < kilometer * 1000 + meter){
      kilometer = meters ~/ 1000;
      meter = meters % 1000;
      duration = time;
      emit(GetCurrentDistanceDurationStates());
    }
  }

  String getDistanceDuration() => '${kilometer == 1000000 ? '' : '${kilometer}km '}'
      '${meter == 1000000000 ? '' : '${meter}m '}'
      '${duration == null ? '' : kilometer > 0 || meter > 0 ? '/ ${duration?.getTime()}' : duration?.getTime()}';
}
