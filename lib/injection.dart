import 'package:get_it/get_it.dart';


import 'features/sample/data/datasources/local/symptom_local_data_source.dart';
import 'features/sample/data/repositories/chart_repo_impl.dart';
import 'features/sample/data/repositories/settings_repository_impl.dart';
import 'features/sample/data/repositories/symptom_repository_impl.dart';
import 'features/sample/domain/repositories/chart_repository.dart';
import 'features/sample/domain/repositories/settings_repository.dart';
import 'features/sample/domain/repositories/symptom_repository.dart';
import 'features/sample/domain/usecases/get_settings.dart';
import 'features/sample/domain/usecases/get_symptoms_usecase.dart';
import 'features/sample/domain/usecases/log_symptom_usecase.dart';
import 'features/sample/domain/usecases/save_settings.dart';
import 'features/sample/presentation/bloc/chart/chart_bloc.dart';
import 'features/sample/presentation/bloc/settings/settings_bloc.dart';
import 'features/sample/presentation/bloc/symptom/symptom_bloc.dart';
import 'hive_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Hive Service
  getIt.registerSingleton<HiveService>(HiveService());

  // Settings Repositories
  getIt.registerSingleton<SettingsRepository>(
    SettingsRepositoryImpl(hiveService: getIt<HiveService>()),
  );

  // Settings Use Cases
  getIt.registerSingleton<GetSettingsUseCase>(
    GetSettingsUseCase(repository: getIt<SettingsRepository>()),
  );

  getIt.registerSingleton<SaveSettingsUseCase>(
    SaveSettingsUseCase(repository: getIt<SettingsRepository>()),
  );

  // Symptoms Data Source
  getIt.registerLazySingleton<SymptomLocalDataSource>(
        () => SymptomLocalDataSourceImpl(hiveService: getIt<HiveService>()),
  );

  // Symptoms Repository
  getIt.registerLazySingleton<SymptomRepository>(
        () => SymptomRepositoryImpl(localDataSource: getIt<SymptomLocalDataSource>()),
  );
  getIt.registerLazySingleton<ChartRepository>(
        () => ChartRepositoryImpl(hiveService: getIt<HiveService>()),
  );


  // Symptoms Use Cases
  getIt.registerLazySingleton(() => LogSymptomUseCase(getIt<SymptomRepository>()));
  getIt.registerLazySingleton(() => GetSymptomsUseCase(getIt<SymptomRepository>()));

  // BLoCs
  getIt.registerFactory<SettingsBloc>(
          () => SettingsBloc(
        saveSettingsUseCase: getIt<SaveSettingsUseCase>(),
        settingsRepository: getIt<SettingsRepository>(),
        getSettingsUseCase: getIt<GetSettingsUseCase>(),
      )
  );
  getIt.registerFactory<ChartBloc>(
        () => ChartBloc(repository: getIt<ChartRepository>()),
  );
  getIt.registerFactory<SymptomBloc>(
        () => SymptomBloc(
      logSymptomUseCase: getIt<LogSymptomUseCase>(),
      getSymptomsUseCase: getIt<GetSymptomsUseCase>(),

    ),

  );
}