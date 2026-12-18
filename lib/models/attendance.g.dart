// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AttendanceAdapter extends TypeAdapter<Attendance> {
  @override
  final int typeId = 3;

  @override
  Attendance read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Attendance(
      id: fields[0] as String,
      memberId: fields[1] as String,
      meetingId: fields[2] as String,
      checkInTime: fields[3] as DateTime,
      method: fields[4] as AttendanceMethod,
    );
  }

  @override
  void write(BinaryWriter writer, Attendance obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.memberId)
      ..writeByte(2)
      ..write(obj.meetingId)
      ..writeByte(3)
      ..write(obj.checkInTime)
      ..writeByte(4)
      ..write(obj.method);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AttendanceMethodAdapter extends TypeAdapter<AttendanceMethod> {
  @override
  final int typeId = 4;

  @override
  AttendanceMethod read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AttendanceMethod.qrCode;
      case 1:
        return AttendanceMethod.manual;
      default:
        return AttendanceMethod.qrCode;
    }
  }

  @override
  void write(BinaryWriter writer, AttendanceMethod obj) {
    switch (obj) {
      case AttendanceMethod.qrCode:
        writer.writeByte(0);
        break;
      case AttendanceMethod.manual:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceMethodAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
