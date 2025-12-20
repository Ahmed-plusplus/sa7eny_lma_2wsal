import 'package:flutter_background_service/flutter_background_service.dart';

class CustomBackgroundService {

  CustomBackgroundService._();

  static final CustomBackgroundService _instance =
      CustomBackgroundService._();

  static CustomBackgroundService getInstance() => _instance;

  FlutterBackgroundService service = FlutterBackgroundService();
}