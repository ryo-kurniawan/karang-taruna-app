import 'package:equatable/equatable.dart';

// State = kondisi aplikasi yang ditampilkan ke UI
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

// Pertama kali app dibuka, belum tahu status login
class AuthInitial extends AuthState {}

// Sedang proses login / cek token
class AuthLoading extends AuthState {}

// Sudah berhasil login — bawa info role untuk routing
class AuthAuthenticated extends AuthState {
  final String role;
  final String userName;
  AuthAuthenticated({required this.role, required this.userName});
  @override
  List<Object?> get props => [role, userName];
}

// Belum login / sudah logout
class AuthUnauthenticated extends AuthState {}

// Login gagal
class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
  @override
  List<Object?> get props => [message];
}

class RegisterSuccess extends AuthState {
  final String message;
  RegisterSuccess(this.message);
  @override
  List<Object?> get props => [message];
}