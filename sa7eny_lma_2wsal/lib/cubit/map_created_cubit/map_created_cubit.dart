import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/map_created_cubit/map_created_states.dart';

class MapCreatedCubit extends Cubit<MapCreatedStates> {

  MapCreatedCubit() : super(MapCreatedInitStates());

  static MapCreatedCubit get(context) => BlocProvider.of(context);

  void mapCreated(){
    Future.delayed(Duration(seconds: 5),
            () => emit(MapAlreadyCreated())
    );
  }

}