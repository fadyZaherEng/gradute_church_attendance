part of 'meeting_bloc.dart';

abstract class MeetingEvent extends Equatable {
  const MeetingEvent();

  @override
  List<Object?> get props => [];
}

class LoadMeetings extends MeetingEvent {}

class AddMeeting extends MeetingEvent {
  final Meeting meeting;

  const AddMeeting(this.meeting);

  @override
  List<Object?> get props => [meeting];
}

class UpdateMeeting extends MeetingEvent {
  final Meeting meeting;

  const UpdateMeeting(this.meeting);

  @override
  List<Object?> get props => [meeting];
}

class DeleteMeeting extends MeetingEvent {
  final String meetingId;

  const DeleteMeeting(this.meetingId);

  @override
  List<Object?> get props => [meetingId];
}
