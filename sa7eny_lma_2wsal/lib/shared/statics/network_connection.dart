import 'dart:async';

import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/custom_utils.dart';

class NetworkConnection {

  NetworkConnection._();

  NetworkConnection.init(BuildContext context) {
    _listenInternet(context);
  }

  static Future<bool> hasInternet() async {
    return await InternetConnectionChecker().hasConnection;
  }

  static late final StreamSubscription _internetSub;

  static void _listenInternet(BuildContext context) {
    _internetSub =
        InternetConnectionChecker().onStatusChange.listen((status) {
          if (status == InternetConnectionStatus.connected) {
            print("🌍 Internet Available");
          } else {
            if(context.mounted) {
              CustomUtils.showToast(
                  context: context, text: 'تأكد من اتصالك بالإنترنت');
            }
            // AlertDialog dialog = AlertDialog(
            //   title: const Text('No Internet Connection'),
            //   content: const Text(
            //       'Please check your internet connection.'),
            //   actions: [
            //     TextButton(
            //       onPressed: () {
            //         Navigator.of(context).pop();
            //       },
            //       child: const Text('OK'),
            //     ),
            //   ],
            // );
            // if(context.mounted) {
            //   showDialog(context: context, builder: (context) => dialog);
            // }
            print("🚫 No Internet");
          }
        });
  }

  static void dispose() {
    _internetSub.cancel();
  }


}