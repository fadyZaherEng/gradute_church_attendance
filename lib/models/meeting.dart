import 'package:hive/hive.dart';

part 'meeting.g.dart';

@HiveType(typeId: 2)
class Meeting extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  DateTime createdAt;

  Meeting({
    required this.id,
    required this.name,
    required this.date,
    required this.createdAt,
  });
}
