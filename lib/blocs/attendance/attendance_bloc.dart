import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/attendance.dart';
import '../../services/hive_service.dart';
import '../../utils/meeting_date_utils.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc() : super(AttendanceInitial()) {
    on<LoadAttendance>(_onLoadAttendance);
    on<AddAttendance>(_onAddAttendance);
    on<LoadAttendanceByMeeting>(_onLoadAttendanceByMeeting);
    on<LoadAttendanceByMember>(_onLoadAttendanceByMember);
    on<RemoveAttendanceForWeek>(_onRemoveAttendanceForWeek);
  }

  static bool isCheckedInOnDate(String memberId, DateTime date) {
    return HiveService.attendanceBox.values.any(
      (a) =>
          a.memberId == memberId &&
          MeetingDateUtils.isSameMeetingWeek(a.checkInTime, date),
    );
  }

  Future<void> _onLoadAttendance(
      LoadAttendance event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    try {
      final attendanceList = HiveService.attendanceBox.values.toList();
      emit(AttendanceLoaded(attendanceList: attendanceList));
    } catch (e) {
      emit(AttendanceError(message: e.toString()));
    }
  }

  Future<void> _onAddAttendance(
      AddAttendance event, Emitter<AttendanceState> emit) async {
    try {
      final alreadyCheckedIn = isCheckedInOnDate(
        event.attendance.memberId,
        event.attendance.checkInTime,
      );
      if (!alreadyCheckedIn) {
        await HiveService.attendanceBox
            .put(event.attendance.id, event.attendance);
      }
      final attendanceList = HiveService.attendanceBox.values.toList();
      emit(AttendanceLoaded(attendanceList: attendanceList));
    } catch (e) {
      emit(AttendanceError(message: e.toString()));
    }
  }

  Future<void> _onRemoveAttendanceForWeek(
      RemoveAttendanceForWeek event, Emitter<AttendanceState> emit) async {
    try {
      final keysToDelete = HiveService.attendanceBox.keys.where((key) {
        final a = HiveService.attendanceBox.get(key);
        if (a == null) return false;
        return a.memberId == event.memberId &&
            MeetingDateUtils.isSameMeetingWeek(a.checkInTime, event.friday);
      }).toList();

      for (final key in keysToDelete) {
        await HiveService.attendanceBox.delete(key);
      }

      final attendanceList = HiveService.attendanceBox.values.toList();
      emit(AttendanceLoaded(attendanceList: attendanceList));
    } catch (e) {
      emit(AttendanceError(message: e.toString()));
    }
  }

  Future<void> _onLoadAttendanceByMeeting(
      LoadAttendanceByMeeting event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    try {
      final attendanceList = HiveService.attendanceBox.values
          .where((a) => a.meetingId == event.meetingId)
          .toList();
      emit(AttendanceLoaded(attendanceList: attendanceList));
    } catch (e) {
      emit(AttendanceError(message: e.toString()));
    }
  }

  Future<void> _onLoadAttendanceByMember(
      LoadAttendanceByMember event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    try {
      final attendanceList = HiveService.attendanceBox.values
          .where((a) => a.memberId == event.memberId)
          .toList();
      emit(AttendanceLoaded(attendanceList: attendanceList));
    } catch (e) {
      emit(AttendanceError(message: e.toString()));
    }
  }
}
