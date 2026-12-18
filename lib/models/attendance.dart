import 'package:hive/hive.dart';

part 'attendance.g.dart';

@HiveType(typeId: 3)
class Attendance extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String memberId;

  @HiveField(2)
  String meetingId;

  @HiveField(3)
  DateTime checkInTime;

  @HiveField(4)
  AttendanceMethod method;

  Attendance({
    required this.id,
    required this.memberId,
    required this.meetingId,
    required this.checkInTime,
    required this.method,
  });
}

@HiveType(typeId: 4)
enum AttendanceMethod {
  @HiveField(0)
  qrCode,

  @HiveField(1)
  manual,
}
