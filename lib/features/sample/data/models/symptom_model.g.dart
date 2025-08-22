// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'symptom_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SymptomModelAdapter extends TypeAdapter<SymptomModel> {
  @override
  final int typeId = 1;

  @override
  SymptomModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SymptomModel(
      id: fields[0] as int?,
      date: fields[1] as DateTime,
      bbt: fields[2] as double,
      cervicalMucus: fields[3] as String,
      hasIntercourse: fields[4] as bool,
      hasSpotting: fields[5] as bool,
      notes: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SymptomModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.bbt)
      ..writeByte(3)
      ..write(obj.cervicalMucus)
      ..writeByte(4)
      ..write(obj.hasIntercourse)
      ..writeByte(5)
      ..write(obj.hasSpotting)
      ..writeByte(6)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SymptomModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
