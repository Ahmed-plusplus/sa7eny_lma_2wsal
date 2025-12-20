import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_ready_cubit/alarm_ready_cubit.dart';
import 'package:sa7eny_lma_2wsal/shared/services/custom_background_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalNotification {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        print('Notification action received: ${response.actionId}');
        if (response.actionId == 'close_alarm_id') {
          print('Close alarm action clicked');
          // var service = CustomBackgroundService.getInstance().service;
          // if (await service.isRunning()) {
          //   service.invoke('stopService');
          //   print('Background service stop invoked');
          // }
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('stop_service', true);
          print('Stop service flag set in SharedPreferences');
        }
      },
    );

    const channel = AndroidNotificationChannel(
      'sa7eny_lma_2wsal_bg_channel',
      'Background Notifications',
      importance: Importance.max,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> show(String title, String body) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'sa7eny_lma_2wsal_bg_channel',
        'Background Notifications',
        importance: Importance.max,
        priority: Priority.high,
        // color: Colors.orange,
        // colorized: true,
        autoCancel: false,
        // enableLights: false,
        actions: [
          AndroidNotificationAction(
            'close_alarm_id',
            'انهاء',
            showsUserInterface: true,
            cancelNotification: true,
            titleColor: Colors.orange,
          ),
        ],
      ),
    );

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  static void dismissAll() => _plugin.cancelAll();

}
