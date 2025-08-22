import '../entities/symptom_entity.dart';

abstract class SymptomRepository {
  Future<void> logSymptom(SymptomEntity symptom);
  Future<List<SymptomEntity>> getSymptoms(DateTime start, DateTime end);
}