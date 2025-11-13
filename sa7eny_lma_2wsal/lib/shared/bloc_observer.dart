import 'package:bloc/bloc.dart';

class MyBlocObserver extends BlocObserver
{
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    print('BlocObserver: onCreate -- ${bloc.runtimeType}');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    print('BlocObserver: onChange -- ${bloc.runtimeType}, $change');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    print('BlocObserver: onError -- ${bloc.runtimeType}, $error');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    print('BlocObserver: onClose -- ${bloc.runtimeType}');
  }
}