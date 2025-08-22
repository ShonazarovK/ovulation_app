import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:evulation_tracker_app/features/sample/presentation/bloc/settings/settings_event.dart';
import 'package:evulation_tracker_app/features/sample/presentation/bloc/settings/settings_state.dart';
import '../../../domain/entities/user_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../../../domain/usecases/get_settings.dart';
import '../../../domain/usecases/save_settings.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository settingsRepository;
  final SaveSettingsUseCase saveSettingsUseCase;
  final GetSettingsUseCase getSettingsUseCase;

  SettingsBloc({
    required this.settingsRepository,
    required this.saveSettingsUseCase,
    required this.getSettingsUseCase,
  }) : super(SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<SaveSettingsEvent>(_onSaveSettings);
    on<UpdateCycleLengthEvent>(_onUpdateCycleLength);
    on<UpdatePeriodLengthEvent>(_onUpdatePeriodLength);
    on<UpdateLastPeriodDateEvent>(_onUpdateLastPeriodDate);
    on<UpdateNotificationSettingsEvent>(_onUpdateNotificationSettings);
  }

  Future<void> _onLoadSettings(
      LoadSettingsEvent event,
      Emitter<SettingsState> emit,
      ) async {
    emit(SettingsLoading());
    try {
      final settings = await getSettingsUseCase.call();
      emit(SettingsLoaded(settings));
    } catch (e) {
      emit(SettingsError('Sozlamalarni yuklashda xatolik: ${e.toString()}'));
    }
  }

  Future<void> _onSaveSettings(
      SaveSettingsEvent event,
      Emitter<SettingsState> emit,
      ) async {
    if (state is! SettingsLoaded) return;

    final currentState = state as SettingsLoaded;
    emit(SettingsSaving(currentState.settings));

    try {
      await saveSettingsUseCase.call(currentState.settings);
      emit(SettingsSaved(currentState.settings));
    } catch (e) {
      emit(SettingsError('Sozlamalarni saqlashda xatolik: ${e.toString()}'));
    }
  }

  void _onUpdateCycleLength(
      UpdateCycleLengthEvent event,
      Emitter<SettingsState> emit,
      ) {
    if (state is! SettingsLoaded) return;

    final currentState = state as SettingsLoaded;
    final updatedSettings = currentState.settings.copyWith(
      cycleLength: event.cycleLength,
      fertileDays: _calculateFertileDays(
          currentState.settings,
          newCycleLength: event.cycleLength
      ),
      ovulationDate: _calculateOvulationDate(
          currentState.settings,
          newCycleLength: event.cycleLength
      ),
    );
    emit(SettingsLoaded(updatedSettings));
  }

  void _onUpdatePeriodLength(
      UpdatePeriodLengthEvent event,
      Emitter<SettingsState> emit,
      ) {
    if (state is! SettingsLoaded) return;

    final currentState = state as SettingsLoaded;
    emit(SettingsLoaded(
      currentState.settings.copyWith(periodLength: event.periodLength),
    ));
  }

  void _onUpdateLastPeriodDate(
      UpdateLastPeriodDateEvent event,
      Emitter<SettingsState> emit,
      ) {
    if (state is! SettingsLoaded) return;

    final currentState = state as SettingsLoaded;
    final updatedSettings = currentState.settings.copyWith(
      lastPeriodDate: event.date,
      fertileDays: _calculateFertileDays(
          currentState.settings,
          newLastPeriod: event.date
      ),
      ovulationDate: _calculateOvulationDate(
          currentState.settings,
          newLastPeriod: event.date
      ),
    );
    emit(SettingsLoaded(updatedSettings));
  }

  void _onUpdateNotificationSettings(
      UpdateNotificationSettingsEvent event,
      Emitter<SettingsState> emit,
      ) {
    if (state is! SettingsLoaded) return;

    final currentState = state as SettingsLoaded;
    emit(SettingsLoaded(
      currentState.settings.copyWith(
        notificationsEnabled: event.enabled,
        notificationTime: event.time,
      ),
    ));
  }

  List<DateTime> _calculateFertileDays(
      UserSettings settings, {
        int? newCycleLength,
        DateTime? newLastPeriod,
      }) {
    final cycleLength = newCycleLength ?? settings.cycleLength;
    final lastPeriod = newLastPeriod ?? settings.lastPeriodDate;
    final ovulationDate = lastPeriod.add(Duration(days: cycleLength - 14));

    return List.generate(7, (i) => ovulationDate.subtract(const Duration(days: 5)).add(Duration(days: i)));
  }

  DateTime _calculateOvulationDate(
      UserSettings settings, {
        int? newCycleLength,
        DateTime? newLastPeriod,
      }) {
    final cycleLength = newCycleLength ?? settings.cycleLength;
    final lastPeriod = newLastPeriod ?? settings.lastPeriodDate;
    return lastPeriod.add(Duration(days: cycleLength - 14));
  }
}