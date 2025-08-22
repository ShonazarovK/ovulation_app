import 'package:hive/hive.dart';

import '../../features/sample/data/models/symptom_model.dart';

class SymptomModelAdapter extends TypeAdapter<SymptomModel> {
  @override
  final int typeId = 0;

  @override
  SymptomModel read(BinaryReader reader) {
    return SymptomModel(
      id: reader.readInt(),
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      bbt: reader.readDouble(),
      cervicalMucus: reader.readString(),
      hasIntercourse: reader.readBool(),
      hasSpotting: reader.readBool(),
      notes: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, SymptomModel obj) {
    writer
      ..writeInt(obj.id ?? -1)
      ..writeInt(obj.date.millisecondsSinceEpoch)
      ..writeDouble(obj.bbt)
      ..writeString(obj.cervicalMucus)
      ..writeBool(obj.hasIntercourse)
      ..writeBool(obj.hasSpotting)
      ..writeString(obj.notes ?? '');
  }
}