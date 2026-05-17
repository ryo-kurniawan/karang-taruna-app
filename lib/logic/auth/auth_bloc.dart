import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/utils/token_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../data/services/dio_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  // Dipanggil saat app pertama dibuka (dari SplashScreen)
  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(seconds: 2)); // durasi splash screen
    final isLoggedIn = await TokenStorage.isLoggedIn();
    if (isLoggedIn) {
      final role = await TokenStorage.getRole() ?? '';
      final name = await TokenStorage.getUserName() ?? '';
      emit(AuthAuthenticated(role: role, userName: name));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  // Dipanggil saat user pencet tombol Login
  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      // Simpan token dan data user ke SharedPreferences
      await TokenStorage.saveSession(
        token: result.token,
        role: result.user.role,
        userId: result.user.id,
        userName: result.user.nama,
      );
      emit(AuthAuthenticated(
        role: result.user.role,
        userName: result.user.nama,
      ));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  // Dipanggil saat user pencet tombol Logout
  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await TokenStorage.clearSession();
    DioService.reset(); // reset dio agar token lama tidak terpakai
    emit(AuthUnauthenticated());
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.registerKetua(
        nama: event.nama,
        email: event.email,
        password: event.password,
        role: event.role,
      );
      emit(RegisterSuccess(
        'Akun berhasil dibuat! Silakan login dengan email dan password yang didaftarkan.',
      ));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }
}