import 'package:dio/dio.dart';
import '../models/auth_response_model.dart';
import '../services/dio_service.dart';

class AuthRepository {
  // Login: kirim email & password, terima token
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final dio = await DioService.getInstance();
      final response = await dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );
      return AuthResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Login gagal';
      throw Exception(message);
    }
  }

  Future<void> registerKetua({
    required String nama,
    required String email,
    required String password,
    String role = 'ketua_umum',
  }) async {
    try {
      final dio = await DioService.getInstance();
      await dio.post(
        '/register-ketua',
        data: {
          'nama': nama,
          'email': email,
          'password': password, // kirim, kalau backend ignore ya tidak apa
          'role': role,
          'status': 'aktif',
          'foto': '',
          'id': 0,
        },
      );
    } on DioException catch (e) {
      final message = e.response?.data?['message'] 
          ?? e.response?.data?['error']
          ?? 'Registrasi gagal';
      throw Exception(message);
    }
  }
}