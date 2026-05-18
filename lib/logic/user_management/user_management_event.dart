abstract class UserManagementEvent {}

class LoadUsersRequested extends UserManagementEvent {}

class UpdateUserStatusRequested extends UserManagementEvent {
  final String userId;
  final String status;
  UpdateUserStatusRequested({required this.userId, required this.status});
}

class UpdateUserRoleRequested extends UserManagementEvent {
  final String userId;
  final String role;
  UpdateUserRoleRequested({required this.userId, required this.role});
}

class CreateUserRequested extends UserManagementEvent {
  final String nama;
  final String email;
  final String password;
  final String role;
  CreateUserRequested({
    required this.nama,
    required this.email,
    required this.password,
    required this.role,
  });
}