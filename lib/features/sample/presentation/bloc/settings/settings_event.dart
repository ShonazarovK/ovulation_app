import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {}

class SaveSettingsEvent extends SettingsEvent {}

class UpdateCycleLengthEvent extends SettingsEvent {
  final int cycleLength;
  const UpdateCycleLengthEvent(this.cycleLength);
  @override
  List<Object> get props => [cycleLength];
}

class UpdatePeriodLengthEvent extends SettingsEvent {
  final int periodLength;

  const UpdatePeriodLengthEvent(this.periodLength);

  @override
  List<Object> get props => [periodLength];
}

class UpdateLastPeriodDateEvent extends SettingsEvent {
  final DateTime date;
  const UpdateLastPeriodDateEvent(this.date);
  @override
  List<Object> get props => [date];
}

class UpdateNotificationSettingsEvent extends SettingsEvent {
  final bool enabled;
  final TimeOfDay time;
  const UpdateNotificationSettingsEvent(this.enabled, this.time);
  @override
  List<Object> get props => [enabled, time];
}