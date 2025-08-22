
import 'package:equatable/equatable.dart';

import '../../../domain/entities/symptom_entity.dart';


abstract class SymptomEvent extends Equatable {
  const SymptomEvent();

  @override
  List<Object> get props => [];
}

class LogSymptomEvent extends SymptomEvent {
  final SymptomEntity symptom;

  const LogSymptomEvent(this.symptom);

  @override
  List<Object> get props => [symptom];
}

class LoadSymptomsEvent extends SymptomEvent {
  final DateTime start;
  final DateTime end;

  const LoadSymptomsEvent({required this.start, required this.end});

  @override
  List<Object> get props => [start, end];
}

class ResetSymptomStateEvent extends SymptomEvent {}