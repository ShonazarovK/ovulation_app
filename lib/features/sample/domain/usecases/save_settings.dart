
import '../entities/user_settings.dart';
import '../repositories/settings_repository.dart';


abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

class SaveSettingsUseCase implements UseCase<void, UserSettings> {
  final SettingsRepository repository;

  SaveSettingsUseCase({required this.repository});

  @override
  Future<void> call(UserSettings params) async {
    return await repository.saveSettings(params);
  }
}