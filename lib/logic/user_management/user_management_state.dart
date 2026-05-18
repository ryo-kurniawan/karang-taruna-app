import 'package:equatable/equatable.dart';
import '../../data/models/user_model.dart';

abstract class UserManagementState extends Equatable {
  const UserManagementState();

  @override
  List<Object?> get props => [];
}

class UserManagementInitial extends UserManagementState {}

class UserManagementLoading extends UserManagementState {}

class UserManagementLoaded extends UserManagementState {
  final List<UserModel> users;
  const UserManagementLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

// Untuk feedback aksi sukses (snackbar)
class UserManagementActionSuccess extends UserManagementState {
  final List<UserModel> users;
  final String message;
  const UserManagementActionSuccess({
    required this.users,
    required this.message,
  });

  @override
  List<Object?> get props => [users, message];
}

class UserManagementFailure extends UserManagementState {
  final String message;
  const UserManagementFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class UserManagementCreating extends UserManagementState {}