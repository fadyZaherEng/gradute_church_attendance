import 'package:hive/hive.dart';

part 'admin.g.dart';

@HiveType(typeId: 5)
class Admin extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String username;

  @HiveField(2)
  String password;

  @HiveField(3)
  String name;

  @HiveField(4)
  AdminRole role;

  @HiveField(5)
  List<String> permissions;

  @HiveField(6)
  bool isActive;

  @HiveField(7)
  DateTime createdAt;

  Admin({
    required this.id,
    required this.username,
    required this.password,
    required this.name,
    required this.role,
    required this.permissions,
    this.isActive = true,
    required this.createdAt,
  });
}

@HiveType(typeId: 6)
enum AdminRole {
  @HiveField(0)
  superAdmin,

  @HiveField(1)
  receptionist,

  @HiveField(2)
  dataEntry,
}
