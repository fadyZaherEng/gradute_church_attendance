import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/meeting.dart';
import '../../services/hive_service.dart';

part 'meeting_event.dart';
part 'meeting_state.dart';

class MeetingBloc extends Bloc<MeetingEvent, MeetingState> {
  MeetingBloc() : super(MeetingInitial()) {
    on<LoadMeetings>(_onLoadMeetings);
    on<AddMeeting>(_onAddMeeting);
    on<UpdateMeeting>(_onUpdateMeeting);
    on<DeleteMeeting>(_onDeleteMeeting);
  }

  Future<void> _onLoadMeetings(
      LoadMeetings event, Emitter<MeetingState> emit) async {
    emit(MeetingLoading());
    try {
      final meetings = HiveService.meetingsBox.values.toList();
      emit(MeetingLoaded(meetings: meetings));
    } catch (e) {
      emit(MeetingError(message: e.toString()));
    }
  }

  Future<void> _onAddMeeting(
      AddMeeting event, Emitter<MeetingState> emit) async {
    try {
      await HiveService.meetingsBox.put(event.meeting.id, event.meeting);
      final meetings = HiveService.meetingsBox.values.toList();
      emit(MeetingLoaded(meetings: meetings));
    } catch (e) {
      emit(MeetingError(message: e.toString()));
    }
  }

  Future<void> _onUpdateMeeting(
      UpdateMeeting event, Emitter<MeetingState> emit) async {
    try {
      await event.meeting.save();
      final meetings = HiveService.meetingsBox.values.toList();
      emit(MeetingLoaded(meetings: meetings));
    } catch (e) {
      emit(MeetingError(message: e.toString()));
    }
  }

  Future<void> _onDeleteMeeting(
      DeleteMeeting event, Emitter<MeetingState> emit) async {
    try {
      await HiveService.meetingsBox.delete(event.meetingId);
      final meetings = HiveService.meetingsBox.values.toList();
      emit(MeetingLoaded(meetings: meetings));
    } catch (e) {
      emit(MeetingError(message: e.toString()));
    }
  }
}
