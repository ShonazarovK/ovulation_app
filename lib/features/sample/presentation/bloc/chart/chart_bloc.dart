import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/chart_repository.dart';
import 'chart_event.dart';
import 'chart_state.dart';




class ChartBloc extends Bloc<ChartEvent, ChartState> {
  final ChartRepository repository;

  ChartBloc({required this.repository}) : super(ChartInitial()) {
    on<LoadChartData>(_onLoadChartData);
  }

  Future<void> _onLoadChartData(
      LoadChartData event,
      Emitter<ChartState> emit,
      ) async {
    emit(ChartLoading());
    try {
      final settings = await repository.getUserSettings();
      final symptoms = await repository.getSymptoms(
        event.startDate,
        event.endDate,
      );
      final ovulationData = await repository.getOvulationData();

      emit(ChartLoaded(
        settings: settings,
        symptoms: symptoms,
        ovulationData: ovulationData,
      ));
    } catch (e) {
      emit(ChartError(e.toString()));
    }
  }
}