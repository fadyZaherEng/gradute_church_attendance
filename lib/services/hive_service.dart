import 'package:hive_flutter/hive_flutter.dart';

import '../models/attendance.dart';
import '../models/meeting.dart';
import '../models/member.dart';
import '../models/admin.dart';

class HiveService {
  static const String _membersBoxName = 'members';
  static const String _meetingsBoxName = 'meetings';
  static const String _attendanceBoxName = 'attendance';
  static const String _adminsBoxName = 'admins';
  static const String _settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(MemberAdapter());
    Hive.registerAdapter(MemberTypeAdapter());
    Hive.registerAdapter(MeetingAdapter());
    Hive.registerAdapter(AttendanceAdapter());
    Hive.registerAdapter(AttendanceMethodAdapter());
    Hive.registerAdapter(AdminAdapter());
    Hive.registerAdapter(AdminRoleAdapter());

    // Open boxes
    await Hive.openBox<Member>(_membersBoxName);
    await Hive.openBox<Meeting>(_meetingsBoxName);
    await Hive.openBox<Attendance>(_attendanceBoxName);
    await Hive.openBox<Admin>(_adminsBoxName);
    await Hive.openBox(_settingsBoxName);
  }

  static Box<Member> get membersBox => Hive.box<Member>(_membersBoxName);
  static Box<Meeting> get meetingsBox => Hive.box<Meeting>(_meetingsBoxName);
  static Box<Attendance> get attendanceBox =>
      Hive.box<Attendance>(_attendanceBoxName);
  static Box<Admin> get adminsBox => Hive.box<Admin>(_adminsBoxName);
  static Box get settingsBox => Hive.box(_settingsBoxName);

  static Future<void> close() async {
    await Hive.close();
  }
}
