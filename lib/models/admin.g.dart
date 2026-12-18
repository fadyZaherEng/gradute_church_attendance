// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AdminAdapter extends TypeAdapter<Admin> {
  @override
  final int typeId = 5;

  @override
  Admin read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Admin(
      id: fields[0] as String,
      username: fields[1] as String,
      password: fields[2] as String,
      name: fields[3] as String,
      role: fields[4] as AdminRole,
      permissions: (fields[5] as List).cast<String>(),
      isActive: fields[6] as bool,
      createdAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Admin obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.username)
      ..writeByte(2)
      ..write(obj.password)
      ..writeByte(3)
      ..write(obj.name)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.permissions)
      ..writeByte(6)
      ..write(obj.isActive)
      ..writeByte(7)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AdminRoleAdapter extends TypeAdapter<AdminRole> {
  @override
  final int typeId = 6;

  @override
  AdminRole read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AdminRole.superAdmin;
      case 1:
        return AdminRole.receptionist;
      case 2:
        return AdminRole.dataEntry;
      default:
        return AdminRole.superAdmin;
    }
  }

  @override
  void write(BinaryWriter writer, AdminRole obj) {
    switch (obj) {
      case AdminRole.superAdmin:
        writer.writeByte(0);
        break;
      case AdminRole.receptionist:
        writer.writeByte(1);
        break;
      case AdminRole.dataEntry:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminRoleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
