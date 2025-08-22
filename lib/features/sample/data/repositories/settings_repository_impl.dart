import 'package:flutter/material.dart';

import '../../../../hive_service.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../models/user_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final HiveService hiveService;

  SettingsRepositoryImpl({required this.hiveService});

  @override
  Future<UserSettings> getSettings() async {
    final model = await hiveService.getSettings();
    if (model == null) {
      return UserSettings(
        lastPeriodDate: DateTime.now(),
        cycleLength: 28,
        periodLength: 5,
        notificationsEnabled: true,
        notificationTime: const TimeOfDay(hour: 9, minute: 0),
        locale: 'uz', // Default to Uzbek
      );
    }
    return UserSettings(
      lastPeriodDate: model.lastPeriodDate,
      cycleLength: model.cycleLength,
      periodLength: model.periodLength,
      notificationsEnabled: model.notificationsEnabled,
      notificationTime: model.notificationTime,
      fertileDays: model.fertileDays,
      ovulationDate: model.ovulationDate,
      locale: model.locale,
    );
  }

  @override
  Future<void> saveSettings(UserSettings settings) async {
    final model = UserSettingsModel(
      lastPeriodDate: settings.lastPeriodDate,
      cycleLength: settings.cycleLength,
      periodLength: settings.periodLength,
      notificationsEnabled: settings.notificationsEnabled,
      notificationTime: settings.notificationTime,
      fertileDays: settings.fertileDays,
      ovulationDate: settings.ovulationDate,
      locale: settings.locale,
    );
    await hiveService.saveSettings(model);
  }
}