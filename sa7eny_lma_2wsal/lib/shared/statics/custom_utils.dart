import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:toast/toast.dart';

class CustomUtils{
  CustomUtils._();

  static void navigation(BuildContext context, Widget screen){
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen));
  }

  static void showToast({
    required BuildContext context,
    required String text,
    duration = 5,
    backgroundColor = Colors.white60,
    color = Colors.black,
  }){
    ToastContext().init(context);
    Toast.show(text, duration: duration, backgroundColor: backgroundColor, textStyle: TextStyle(color: color));
  }
}