import '../repositories/symptom_repository.dart';
import '../entities/symptom_entity.dart';

class LogSymptomUseCase {
  final SymptomRepository repository;

  LogSymptomUseCase(this.repository);

  Future<void> call(SymptomEntity symptom) {
    return repository.logSymptom(symptom);
  }
}