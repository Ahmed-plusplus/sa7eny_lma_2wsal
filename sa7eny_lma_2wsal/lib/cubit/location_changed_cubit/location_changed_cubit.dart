import 'package:sa7eny_lma_2wsal/cubit/location_changed_cubit/location_changed_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocationChangedCubit extends Cubit<LocationChangedStates>{

  LocationChangedCubit() :super(LocationChangedInitStates());

  static LocationChangedCubit get(context) => BlocProvider.of(context);



}