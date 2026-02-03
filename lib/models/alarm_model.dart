import 'package:flutter/material.dart';
import 'package:hive/hive.dart';


part 'alarm_model.g.dart';

@HiveType(typeId: 0)
class Alarm extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  int hour;

  @HiveField(2)
  int minute;

  @HiveField(3)
  String label;

  @HiveField(4)
  bool enabled;

  @HiveField(5)
  bool isLocationBased;

  @HiveField(6)
  List<int> repeatDays;

  @HiveField(7)
  int snoozeMinutes;

  @HiveField(8)
  String destinationLabel;

  @HiveField(9)
  int arrivalHour;

  @HiveField(10)
  int arrivalMinute;

  @HiveField(11)
  int estimatedTravelMinutes;

  @HiveField(12)
  int trafficDelayMinutes;

  @HiveField(13)
  int bufferMinutes;

  @HiveField(14)
  bool trafficAware;

  @HiveField(15)
  double? destinationLatitude;

  @HiveField(16)
  double? destinationLongitude;

  Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    required this.label,
    this.enabled = true,
    this.isLocationBased = false,
    this.repeatDays = const [],
    this.snoozeMinutes = 10,
    this.destinationLabel = '',
    this.arrivalHour = 0,
    this.arrivalMinute = 0,
    this.estimatedTravelMinutes = 0,
    this.trafficDelayMinutes = 0,
    this.bufferMinutes = 0,
    this.trafficAware = true,
    this.destinationLatitude,
    this.destinationLongitude,
  });

  TimeOfDay get time => TimeOfDay(hour: hour, minute: minute);

  TimeOfDay get arrivalTime => TimeOfDay(hour: arrivalHour, minute: arrivalMinute);
}
