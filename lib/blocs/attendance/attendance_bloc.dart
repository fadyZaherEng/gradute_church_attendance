import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/attendance.dart';
import '../../services/hive_service.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc() : super(AttendanceInitial()) {
    on<LoadAttendance>(_onLoadAttendance);
    on<AddAttendance>(_onAddAttendance);
    on<LoadAttendanceByMeeting>(_onLoadAttendanceByMeeting);
    on<LoadAttendanceByMember>(_onLoadAttendanceByMember);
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
      await HiveService.attendanceBox
          .put(event.attendance.id, event.attendance);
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
