import 'package:hive/hive.dart';

part 'member.g.dart';

@HiveType(typeId: 0)
class Member extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String firstName;

  @HiveField(2)
  String lastName;

  @HiveField(3)
  String code;

  @HiveField(4)
  String? phone;

  @HiveField(5)
  MemberType type;

  @HiveField(6)
  String? group; // For university students: الفرقة

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  DateTime? dateOfBirth;

  @HiveField(9)
  String? college; // For university students: الكلية

  @HiveField(10)
  String? academicYear; // For university students: السنة الدراسية

  @HiveField(11)
  String? specialization; // For graduates: التخصص

  @HiveField(12)
  String? occupation; // For graduates: الوظيفة

  @HiveField(13)
  String? photoPath;

  Member({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.code,
    this.phone,
    required this.type,
    this.group,
    required this.createdAt,
    this.dateOfBirth,
    this.college,
    this.academicYear,
    this.specialization,
    this.occupation,
    this.photoPath,
  });

  String get fullName => '$firstName $lastName';
}

@HiveType(typeId: 1)
enum MemberType {
  @HiveField(0)
  universityStudent,

  @HiveField(1)
  graduate,
}
