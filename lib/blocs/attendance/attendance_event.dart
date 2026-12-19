part of 'attendance_bloc.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadAttendance extends AttendanceEvent {}

class AddAttendance extends AttendanceEvent {
  final Attendance attendance;

  const AddAttendance(this.attendance);

  @override
  List<Object?> get props => [attendance];
}

class LoadAttendanceByMeeting extends AttendanceEvent {
  final String meetingId;

  const LoadAttendanceByMeeting(this.meetingId);

  @override
  List<Object?> get props => [meetingId];
}

class LoadAttendanceByMember extends AttendanceEvent {
  final String memberId;

  const LoadAttendanceByMember(this.memberId);

  @override
  List<Object?> get props => [memberId];
}

class RemoveAttendanceForWeek extends AttendanceEvent {
  final String memberId;
  final DateTime friday;

  const RemoveAttendanceForWeek({
    required this.memberId,
    required this.friday,
  });

  @override
  List<Object?> get props => [memberId, friday];
}
