import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<LogoutRequested>(_onLogout);
    on<CheckSessionRequested>(_onCheckSession);
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    // 1. Set state ke Loading terlebih dahulu agar UI tahu proses sedang berjalan
    emit(AuthLoading());

    try {
      // 2. Jalankan proses logout Supabase
      await _authRepository.logout();
    } catch (e) {
      print('Gagal menghapus sesi di server: $e');
      // Tetap lanjutkan logout lokal walaupun koneksi server bermasalah
    } finally {
      // 3. KUNCI PERBAIKAN: Pastikan state Unauthenticated terpancar
      // untuk memicu redirect GoRouter ke halaman login
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onCheckSession(
      CheckSessionRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }
}
