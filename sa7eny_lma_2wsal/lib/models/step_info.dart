import 'dart:convert';

import 'package:equatable/equatable.dart';

class StepInfo extends Equatable {

  final String text;
  final int value;

  const StepInfo({
    required this.text,
    required this.value,
  });

  factory StepInfo.fromMap(Map<String, dynamic> map) {
    return StepInfo(
      text: map['text'] as String,
      value: map['value'] as int,
    );
  }

  factory StepInfo.fromJson(String source) => StepInfo.fromMap(
    json.decode(source) as Map<String, dynamic>,
  );

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'value': value,
    };
  }

  String toJson() => json.encode(toMap());

  StepInfo copyWith({
    required String text,
    required int value,
  }) {
    return StepInfo(
      text: this.text,
      value: this.value,
    );
  }

  @override
  List<Object?> get props => [
    text,
    value,
  ];
}
