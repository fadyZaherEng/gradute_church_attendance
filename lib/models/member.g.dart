// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MemberAdapter extends TypeAdapter<Member> {
  @override
  final int typeId = 0;

  @override
  Member read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Member(
      id: fields[0] as String,
      firstName: fields[1] as String,
      lastName: fields[2] as String,
      code: fields[3] as String,
      phone: fields[4] as String?,
      type: fields[5] as MemberType,
      group: fields[6] as String?,
      createdAt: fields[7] as DateTime,
      dateOfBirth: fields[8] as DateTime?,
      college: fields[9] as String?,
      academicYear: fields[10] as String?,
      specialization: fields[11] as String?,
      occupation: fields[12] as String?,
      photoPath: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Member obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.code)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.type)
      ..writeByte(6)
      ..write(obj.group)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.dateOfBirth)
      ..writeByte(9)
      ..write(obj.college)
      ..writeByte(10)
      ..write(obj.academicYear)
      ..writeByte(11)
      ..write(obj.specialization)
      ..writeByte(12)
      ..write(obj.occupation)
      ..writeByte(13)
      ..write(obj.photoPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemberAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MemberTypeAdapter extends TypeAdapter<MemberType> {
  @override
  final int typeId = 1;

  @override
  MemberType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return MemberType.universityStudent;
      case 1:
        return MemberType.graduate;
      default:
        return MemberType.universityStudent;
    }
  }

  @override
  void write(BinaryWriter writer, MemberType obj) {
    switch (obj) {
      case MemberType.universityStudent:
        writer.writeByte(0);
        break;
      case MemberType.graduate:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemberTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
