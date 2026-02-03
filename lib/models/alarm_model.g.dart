// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AlarmAdapter extends TypeAdapter<Alarm> {
  @override
  final int typeId = 0;

  @override
  Alarm read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Alarm(
      id: fields[0] as int,
      hour: fields[1] as int,
      minute: fields[2] as int,
      label: fields[3] as String,
      enabled: fields[4] as bool,
      isLocationBased: fields[5] as bool,
      repeatDays: (fields[6] as List).cast<int>(),
      snoozeMinutes: fields[7] as int,
      destinationLabel: fields[8] as String? ?? '',
      arrivalHour: fields[9] as int? ?? 0,
      arrivalMinute: fields[10] as int? ?? 0,
      estimatedTravelMinutes: fields[11] as int? ?? 0,
      trafficDelayMinutes: fields[12] as int? ?? 0,
      bufferMinutes: fields[13] as int? ?? 0,
      trafficAware: fields[14] as bool? ?? true,
      destinationLatitude: fields[15] as double?,
      destinationLongitude: fields[16] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, Alarm obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.hour)
      ..writeByte(2)
      ..write(obj.minute)
      ..writeByte(3)
      ..write(obj.label)
      ..writeByte(4)
      ..write(obj.enabled)
      ..writeByte(5)
      ..write(obj.isLocationBased)
      ..writeByte(6)
      ..write(obj.repeatDays)
      ..writeByte(7)
      ..write(obj.snoozeMinutes)
      ..writeByte(8)
      ..write(obj.destinationLabel)
      ..writeByte(9)
      ..write(obj.arrivalHour)
      ..writeByte(10)
      ..write(obj.arrivalMinute)
      ..writeByte(11)
      ..write(obj.estimatedTravelMinutes)
      ..writeByte(12)
      ..write(obj.trafficDelayMinutes)
      ..writeByte(13)
      ..write(obj.bufferMinutes)
      ..writeByte(14)
      ..write(obj.trafficAware)
      ..writeByte(15)
      ..write(obj.destinationLatitude)
      ..writeByte(16)
      ..write(obj.destinationLongitude);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlarmAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
