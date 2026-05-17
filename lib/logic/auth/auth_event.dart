import 'package:equatable/equatable.dart';

// Event = aksi yang bisa dikirim ke AuthBloc
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// User menekan tombol login
class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  LoginSubmitted({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

// App pertama kali dibuka → cek apakah sudah login
class AppStarted extends AuthEvent {}

// User menekan tombol logout
class LogoutRequested extends AuthEvent {}

class RegisterSubmitted extends AuthEvent {
  final String nama;
  final String email;
  final String password;
  final String role;

  RegisterSubmitted({
    required this.nama,
    required this.email,
    required this.password,
    this.role = 'ketua_umum',
  });

  @override
  List<Object?> get props => [nama, email, password, role];
}