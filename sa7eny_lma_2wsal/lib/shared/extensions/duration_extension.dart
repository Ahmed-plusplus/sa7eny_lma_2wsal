extension DurationExtension on Duration {
  String getTime() => '${inHours < 10 ? '0$inHours' : '$inHours'}:${inMinutes % 60 < 10 ? '0${inMinutes % 60}' : '${inMinutes % 60}'}';
}