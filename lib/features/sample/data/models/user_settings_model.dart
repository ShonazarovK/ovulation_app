import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'user_settings_model.g.dart';

@HiveType(typeId: 2)
class UserSettingsModel {
  @HiveField(0)
  final DateTime lastPeriodDate;

  @HiveField(1)
  final int cycleLength;

  @HiveField(2)
  final int periodLength;

  @HiveField(3)
  final bool notificationsEnabled;

  @HiveField(4)
  final TimeOfDay notificationTime;

  @HiveField(5)
  final List<DateTime>? fertileDays;

  @HiveField(6)
  final DateTime? ovulationDate;

  @HiveField(7)
  final String? locale;

  UserSettingsModel({
    required this.lastPeriodDate,
    required this.cycleLength,
    required this.periodLength,
    this.notificationsEnabled = true,
    required this.notificationTime,
    this.fertileDays,
    this.ovulationDate,
    this.locale,
  });
}