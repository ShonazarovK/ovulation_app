class SymptomEntity {
  final int? id;
  final DateTime date;
  final double bbt; 
  final String cervicalMucus;
  final bool hasIntercourse;
  final bool hasSpotting;
  final String? notes;

  SymptomEntity({
    this.id,
    required this.date,
    required this.bbt,
    required this.cervicalMucus,
    required this.hasIntercourse,
    required this.hasSpotting,
    this.notes,
  });
}