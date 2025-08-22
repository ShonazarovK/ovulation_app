
import '../../domain/entities/symptom_entity.dart';
import '../../domain/repositories/symptom_repository.dart';
import '../datasources/local/symptom_local_data_source.dart';
import '../models/symptom_model.dart';

class SymptomRepositoryImpl implements SymptomRepository {
  final SymptomLocalDataSource localDataSource;

  SymptomRepositoryImpl({required this.localDataSource});

  @override
  Future<void> logSymptom(SymptomEntity symptom) async {
    await localDataSource.saveSymptom(SymptomModel.fromEntity(symptom));
  }

  @override
  Future<List<SymptomEntity>> getSymptoms(DateTime start, DateTime end) async {
    final models = await localDataSource.getSymptoms(start, end);
    return models.map((model) => model.toEntity()).toList();
  }
}