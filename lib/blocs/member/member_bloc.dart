import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/member.dart';
import '../../services/hive_service.dart';

part 'member_event.dart';
part 'member_state.dart';

class MemberBloc extends Bloc<MemberEvent, MemberState> {
  MemberBloc() : super(MemberInitial()) {
    on<LoadMembers>(_onLoadMembers);
    on<AddMember>(_onAddMember);
    on<UpdateMember>(_onUpdateMember);
    on<DeleteMember>(_onDeleteMember);
    on<DeleteAllMembers>(_onDeleteAllMembers);
    on<SearchMembers>(_onSearchMembers);
  }

  Future<void> _onLoadMembers(
      LoadMembers event, Emitter<MemberState> emit) async {
    emit(MemberLoading());
    try {
      final members = HiveService.membersBox.values.toList();
      emit(MemberLoaded(members: members));
    } catch (e) {
      emit(MemberError(message: e.toString()));
    }
  }

  Future<void> _onAddMember(AddMember event, Emitter<MemberState> emit) async {
    try {
      await HiveService.membersBox.put(event.member.id, event.member);
      final members = HiveService.membersBox.values.toList();
      emit(MemberLoaded(members: members));
    } catch (e) {
      emit(MemberError(message: e.toString()));
    }
  }

  Future<void> _onUpdateMember(
      UpdateMember event, Emitter<MemberState> emit) async {
    try {
      await event.member.save();
      final members = HiveService.membersBox.values.toList();
      emit(MemberLoaded(members: members));
    } catch (e) {
      emit(MemberError(message: e.toString()));
    }
  }

  Future<void> _onDeleteMember(
      DeleteMember event, Emitter<MemberState> emit) async {
    try {
      await HiveService.membersBox.delete(event.memberId);
      final attendanceKeys = HiveService.attendanceBox.keys.where((key) {
        final a = HiveService.attendanceBox.get(key);
        return a != null && a.memberId == event.memberId;
      }).toList();
      for (final key in attendanceKeys) {
        await HiveService.attendanceBox.delete(key);
      }
      final members = HiveService.membersBox.values.toList();
      emit(MemberLoaded(members: members));
    } catch (e) {
      emit(MemberError(message: e.toString()));
    }
  }

  Future<void> _onDeleteAllMembers(
      DeleteAllMembers event, Emitter<MemberState> emit) async {
    try {
      await HiveService.membersBox.clear();
      await HiveService.attendanceBox.clear();
      emit(const MemberLoaded(members: []));
    } catch (e) {
      emit(MemberError(message: e.toString()));
    }
  }

  Future<void> _onSearchMembers(
      SearchMembers event, Emitter<MemberState> emit) async {
    if (state is MemberLoaded) {
      final currentState = state as MemberLoaded;
      final filteredMembers = currentState.members.where((member) {
        final query = event.query.toLowerCase();
        return member.firstName.toLowerCase().contains(query) ||
            member.lastName.toLowerCase().contains(query) ||
            member.code.toLowerCase().contains(query) ||
            (member.phone?.contains(query) ?? false);
      }).toList();
      emit(MemberLoaded(members: filteredMembers));
    }
  }
}
