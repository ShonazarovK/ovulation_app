import 'dart:io';
import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:path_provider/path_provider.dart';

import 'features/sample/data/models/symptom_model.dart';
import 'features/sample/data/models/user_settings_model.dart';

class HiveService {
  static const String _settingsBoxName = 'user_settings';
  static const String _symptomsBoxName = 'symptoms';
  static bool _boxesOpened = false;

  static Future<void> openBoxes() async {
    if (_boxesOpened) return;

    try {
      final appDir = await getApplicationDocumentsDirectory();
      Hive.init(appDir.path);

      _registerAdapter<UserSettingsModel>(
        adapter: UserSettingsModelAdapter(),
        typeId: 0,
      );

      _registerAdapter<SymptomModel>(
        adapter: SymptomModelAdapter(),
        typeId: 1,
      );

      await _openBoxSafely<UserSettingsModel>(_settingsBoxName);
      await _openBoxSafely<SymptomModel>(_symptomsBoxName);

      _boxesOpened = true;

      if (kDebugMode) {
        print("📦 Boxes opened successfully");
      }
    } catch (e, stack) {
      if (kDebugMode) {
        print("❌ Box opening error: $e");
        print(stack);
      }
      await _recreateBoxes();
    }
  }

  static void _registerAdapter<T>({
    required TypeAdapter<T> adapter,
    required int typeId,
  }) {
    if (!Hive.isAdapterRegistered(typeId)) {
      Hive.registerAdapter(adapter);
      if (kDebugMode) {
        print("✅ Registered adapter for ${T.toString()} with typeId $typeId");
      }
    }
  }

  static Future<Box<T>> _openBoxSafely<T>(String boxName) async {
    try {
      return await Hive.openBox<T>(boxName);
    } catch (e) {
      if (kDebugMode) {
        print("⚠️ Error opening $boxName box: $e");
      }
      await _deleteBoxFiles(boxName);
      return await Hive.openBox<T>(boxName);
    }
  }

  static Future<void> _recreateBoxes() async {
    try {
      if (kDebugMode) {
        print("♻️ Attempting to recreate boxes...");
      }

      await Hive.close();

      await _deleteBoxFiles(_settingsBoxName);
      await _deleteBoxFiles(_symptomsBoxName);

      final appDir = await getApplicationDocumentsDirectory();
      Hive.init(appDir.path);

      Hive.registerAdapter(UserSettingsModelAdapter());
      Hive.registerAdapter(SymptomModelAdapter());

      await Hive.openBox<UserSettingsModel>(_settingsBoxName);
      await Hive.openBox<SymptomModel>(_symptomsBoxName);

      _boxesOpened = true;

      if (kDebugMode) {
        print("✅ Boxes recreated successfully");
      }
    } catch (e, stack) {
      if (kDebugMode) {
        print("🔥 Critical error during recovery: $e");
        print(stack);
      }
      rethrow;
    }
  }

  static Future<void> _deleteBoxFiles(String boxName) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final boxPath = '${appDir.path}/$boxName.hive';
      final lockPath = '${appDir.path}/$boxName.lock';

      final boxFile = File(boxPath);
      final lockFile = File(lockPath);

      if (await boxFile.exists()) await boxFile.delete();
      if (await lockFile.exists()) await lockFile.delete();

      if (kDebugMode) {
        print("🗑️ Deleted files for $boxName box");
      }
    } catch (e) {
      if (kDebugMode) {
        print("⚠️ Could not delete box files: $e");
      }
    }
  }

  Future<void> saveSettings(UserSettingsModel settings) async {
    if (!_boxesOpened) await openBoxes();

    final box = Hive.box<UserSettingsModel>(_settingsBoxName);
    await box.put('current_settings', settings);
  }

  Future<UserSettingsModel?> getSettings() async {
    if (!_boxesOpened) await openBoxes();

    final box = Hive.box<UserSettingsModel>(_settingsBoxName);
    return box.get('current_settings');
  }

  Future<void> saveSymptom(SymptomModel symptom) async {
    if (!_boxesOpened) await openBoxes();

    final box = Hive.box<SymptomModel>(_symptomsBoxName);
    await box.add(symptom);
  }

  Future<List<SymptomModel>> getSymptoms(DateTime start, DateTime end) async {
    if (!_boxesOpened) await openBoxes();

    final box = Hive.box<SymptomModel>(_symptomsBoxName);
    return box.values
        .where((s) => s.date.isAfter(start) && s.date.isBefore(end))
        .toList();
  }

  Future<List<SymptomModel>> getAllSymptoms() async {
    if (!_boxesOpened) await openBoxes();

    final box = Hive.box<SymptomModel>(_symptomsBoxName);
    return box.values.toList();
  }

  Future<Map<String, dynamic>> getOvulationData() async {
    if (!_boxesOpened) await openBoxes();

    final settings = await getSettings();
    if (settings == null) {
      throw Exception('Foydalanuvchi sozlamalari topilmadi');
    }

    final lastPeriod = settings.lastPeriodDate;
    final cycleLength = settings.cycleLength;
    final ovulationDate = lastPeriod.add(Duration(days: cycleLength ~/ 2));
    final fertileStart = ovulationDate.subtract(const Duration(days: 5));
    final fertileEnd = ovulationDate.add(const Duration(days: 1));

    return {
      'lastPeriod': lastPeriod,
      'cycleLength': cycleLength,
      'ovulationDate': ovulationDate,
      'fertileStart': fertileStart,
      'fertileEnd': fertileEnd,
    };
  }
}