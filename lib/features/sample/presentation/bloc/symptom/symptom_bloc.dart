import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:evulation_tracker_app/features/sample/presentation/bloc/symptom/symptom_event.dart';
import 'package:evulation_tracker_app/features/sample/presentation/bloc/symptom/symptom_state.dart';

import '../../../domain/usecases/get_symptoms_usecase.dart';
import '../../../domain/usecases/log_symptom_usecase.dart';


class SymptomBloc extends Bloc<SymptomEvent, SymptomState> {
  final LogSymptomUseCase logSymptomUseCase;
  final GetSymptomsUseCase getSymptomsUseCase;
  StreamSubscription? _symptomsSubscription;

  SymptomBloc({
    required this.logSymptomUseCase,
    required this.getSymptomsUseCase,
  }) : super(SymptomInitial()) {
    on<LogSymptomEvent>(_onLogSymptom);
    on<LoadSymptomsEvent>(_onLoadSymptoms);
    on<ResetSymptomStateEvent>(_onResetState);
  }

  Future<void> _onLogSymptom(
      LogSymptomEvent event,
      Emitter<SymptomState> emit,
      ) async {
    emit(SymptomLoading());
    try {
      await logSymptomUseCase(event.symptom);
      emit(SymptomLogged());

      // Auto-reload symptoms after logging
      add(LoadSymptomsEvent(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now().add(const Duration(days: 1)),
      ));
    } catch (e) {
      emit(SymptomError('Failed to log symptom: ${e.toString()}'));
    }
  }

  Future<void> _onLoadSymptoms(
      LoadSymptomsEvent event,
      Emitter<SymptomState> emit,
      ) async {
    emit(SymptomLoading());
    try {
      final symptoms = await getSymptomsUseCase(event.start, event.end);
      emit(SymptomsLoaded(symptoms));
    } catch (e) {
      emit(SymptomError('Failed to load symptoms: ${e.toString()}'));
    }
  }

  void _onResetState(
      ResetSymptomStateEvent event,
      Emitter<SymptomState> emit,
      ) {
    emit(SymptomInitial());
  }

  @override
  Future<void> close() {
    _symptomsSubscription?.cancel();
    return super.close();
  }
}