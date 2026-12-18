part of 'admin_bloc.dart';

abstract class AdminEvent extends Equatable {
  const AdminEvent();

  @override
  List<Object?> get props => [];
}

class LoadAdmins extends AdminEvent {}

class AddAdmin extends AdminEvent {
  final Admin admin;

  const AddAdmin(this.admin);

  @override
  List<Object?> get props => [admin];
}

class UpdateAdmin extends AdminEvent {
  final Admin admin;

  const UpdateAdmin(this.admin);

  @override
  List<Object?> get props => [admin];
}

class DeleteAdmin extends AdminEvent {
  final String adminId;

  const DeleteAdmin(this.adminId);

  @override
  List<Object?> get props => [adminId];
}

class ToggleAdminStatus extends AdminEvent {
  final String adminId;

  const ToggleAdminStatus(this.adminId);

  @override
  List<Object?> get props => [adminId];
}
