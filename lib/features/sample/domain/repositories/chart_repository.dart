import '../../data/models/symptom_model.dart';
import '../../data/models/user_settings_model.dart';

abstract class ChartRepository {
  Future<UserSettingsModel?> getUserSettings();
  Future<List<SymptomModel>> getSymptoms(DateTime start, DateTime end);
  Future<Map<String, dynamic>> getOvulationData();
}