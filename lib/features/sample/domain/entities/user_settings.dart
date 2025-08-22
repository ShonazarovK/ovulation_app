import 'package:flutter/material.dart';

class UserSettings {
  final DateTime lastPeriodDate;
  final int cycleLength;
  final int periodLength;
  final bool notificationsEnabled;
  final TimeOfDay notificationTime;
  final List<DateTime>? fertileDays;
  final DateTime? ovulationDate;
  final String? locale;

  UserSettings({
    required this.lastPeriodDate,
    required this.cycleLength,
    required this.periodLength,
    required this.notificationsEnabled,
    required this.notificationTime,
    this.fertileDays,
    this.ovulationDate,
    this.locale,
  });

  UserSettings copyWith({
    DateTime? lastPeriodDate,
    int? cycleLength,
    int? periodLength,
    bool? notificationsEnabled,
    TimeOfDay? notificationTime,
    List<DateTime>? fertileDays,
    DateTime? ovulationDate,
    String? locale,
  }) {
    return UserSettings(
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
      cycleLength: cycleLength ?? this.cycleLength,
      periodLength: periodLength ?? this.periodLength,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
      fertileDays: fertileDays ?? this.fertileDays,
      ovulationDate: ovulationDate ?? this.ovulationDate,
      locale: locale ?? this.locale,
    );
  }
}