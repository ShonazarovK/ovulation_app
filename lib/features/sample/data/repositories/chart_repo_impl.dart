import '../../../../hive_service.dart';
import '../../domain/repositories/chart_repository.dart';
import '../models/symptom_model.dart';
import '../models/user_settings_model.dart';

class ChartRepositoryImpl implements ChartRepository {
  final HiveService hiveService;

  ChartRepositoryImpl({required this.hiveService});

  @override
  Future<UserSettingsModel?> getUserSettings() async {
    return hiveService.getSettings();
  }

  @override
  Future<List<SymptomModel>> getSymptoms(DateTime start, DateTime end) async {
    return hiveService.getSymptoms(start, end);
  }

  @override
  Future<Map<String, dynamic>> getOvulationData() async {
    return hiveService.getOvulationData();
  }
}