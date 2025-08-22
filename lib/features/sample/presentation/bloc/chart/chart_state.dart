import 'package:equatable/equatable.dart';

import '../../../data/models/symptom_model.dart';
import '../../../data/models/user_settings_model.dart';

abstract class ChartState extends Equatable {
  const ChartState();

  @override
  List<Object> get props => [];
}

class ChartInitial extends ChartState {}

class ChartLoading extends ChartState {}

class ChartLoaded extends ChartState {
  final UserSettingsModel? settings;
  final List<SymptomModel> symptoms;
  final Map<String, dynamic> ovulationData;

  const ChartLoaded({
    required this.settings,
    required this.symptoms,
    required this.ovulationData,
  });

  @override
  List<Object> get props => [symptoms, ovulationData];
}

class ChartError extends ChartState {
  final String message;

  const ChartError(this.message);

  @override
  List<Object> get props => [message];
}