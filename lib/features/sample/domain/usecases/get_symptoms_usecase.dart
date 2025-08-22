
import '../entities/symptom_entity.dart';
import '../repositories/symptom_repository.dart';

class GetSymptomsUseCase {
  final SymptomRepository repository;

  GetSymptomsUseCase(this.repository);

  Future<List<SymptomEntity>> call(DateTime start, DateTime end) {
    return repository.getSymptoms(start, end);
  }
}