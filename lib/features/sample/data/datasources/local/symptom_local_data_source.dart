
import '../../../../../hive_service.dart';
import '../../models/symptom_model.dart';

abstract class SymptomLocalDataSource {
  Future<void> saveSymptom(SymptomModel model);
  Future<List<SymptomModel>> getSymptoms(DateTime start, DateTime end);
}

class SymptomLocalDataSourceImpl implements SymptomLocalDataSource {
  final HiveService hiveService;

  SymptomLocalDataSourceImpl({required this.hiveService});

  @override
  Future<void> saveSymptom(SymptomModel model) async {
    await hiveService.saveSymptom(model);
  }

  @override
  Future<List<SymptomModel>> getSymptoms(DateTime start, DateTime end) async {
    return await hiveService.getSymptoms(start, end);
  }
}