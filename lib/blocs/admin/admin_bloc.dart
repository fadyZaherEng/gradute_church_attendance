import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/admin.dart';
import '../../services/hive_service.dart';

part 'admin_event.dart';
part 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  AdminBloc() : super(AdminInitial()) {
    on<LoadAdmins>(_onLoadAdmins);
    on<AddAdmin>(_onAddAdmin);
    on<UpdateAdmin>(_onUpdateAdmin);
    on<DeleteAdmin>(_onDeleteAdmin);
    on<ToggleAdminStatus>(_onToggleAdminStatus);
  }

  Future<void> _onLoadAdmins(LoadAdmins event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final admins = HiveService.adminsBox.values.toList();
      emit(AdminLoaded(admins: admins));
    } catch (e) {
      emit(AdminError(message: e.toString()));
    }
  }

  Future<void> _onAddAdmin(AddAdmin event, Emitter<AdminState> emit) async {
    try {
      await HiveService.adminsBox.put(event.admin.id, event.admin);
      final admins = HiveService.adminsBox.values.toList();
      emit(AdminLoaded(admins: admins));
    } catch (e) {
      emit(AdminError(message: e.toString()));
    }
  }

  Future<void> _onUpdateAdmin(
      UpdateAdmin event, Emitter<AdminState> emit) async {
    try {
      await event.admin.save();
      final admins = HiveService.adminsBox.values.toList();
      emit(AdminLoaded(admins: admins));
    } catch (e) {
      emit(AdminError(message: e.toString()));
    }
  }

  Future<void> _onDeleteAdmin(
      DeleteAdmin event, Emitter<AdminState> emit) async {
    try {
      await HiveService.adminsBox.delete(event.adminId);
      final admins = HiveService.adminsBox.values.toList();
      emit(AdminLoaded(admins: admins));
    } catch (e) {
      emit(AdminError(message: e.toString()));
    }
  }

  Future<void> _onToggleAdminStatus(
      ToggleAdminStatus event, Emitter<AdminState> emit) async {
    try {
      final admin = HiveService.adminsBox.get(event.adminId);
      if (admin != null) {
        admin.isActive = !admin.isActive;
        await admin.save();
        final admins = HiveService.adminsBox.values.toList();
        emit(AdminLoaded(admins: admins));
      }
    } catch (e) {
      emit(AdminError(message: e.toString()));
    }
  }
}
