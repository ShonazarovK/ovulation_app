import 'package:hive/hive.dart';
import '../../domain/entities/symptom_entity.dart';

part 'symptom_model.g.dart';

@HiveType(typeId: 1)
class SymptomModel {
  @HiveField(0)
  final int? id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final double bbt;

  @HiveField(3)
  final String cervicalMucus;

  @HiveField(4)
  final bool hasIntercourse;

  @HiveField(5)
  final bool hasSpotting;

  @HiveField(6)
  final String? notes;

  SymptomModel({
    this.id,
    required this.date,
    required this.bbt,
    required this.cervicalMucus,
    required this.hasIntercourse,
    required this.hasSpotting,
    this.notes,
  });

  factory SymptomModel.fromEntity(SymptomEntity entity) => SymptomModel(
    id: entity.id,
    date: entity.date,
    bbt: entity.bbt,
    cervicalMucus: entity.cervicalMucus,
    hasIntercourse: entity.hasIntercourse,
    hasSpotting: entity.hasSpotting,
    notes: entity.notes,
  );

  SymptomEntity toEntity() => SymptomEntity(
    id: id,
    date: date,
    bbt: bbt,
    cervicalMucus: cervicalMucus,
    hasIntercourse: hasIntercourse,
    hasSpotting: hasSpotting,
    notes: notes,
  );
}