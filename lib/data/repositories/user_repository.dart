import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../services/dio_service.dart';

class UserRepository {
  // GET /users — ketua_umum: list semua ketua divisi
  Future<List<UserModel>> getUsers() async {
    try {
      final dio = await DioService.getInstance();
      final response = await dio.get('/users');
      final List data = response.data['data'] ?? [];
      return data.map((e) => UserModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal memuat pengguna');
    }
  }

  // POST /users — ketua_umum: buat akun ketua_divisi baru
  Future<void> createUser({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final dio = await DioService.getInstance();
      await dio.post('/users', data: {
        'nama': nama,
        'email': email,
        'password': password,
        'role': 'ketua_divisi',
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal membuat pengguna');
    }
  }

  // GET /profile — profil sendiri
  Future<UserModel> getProfile() async {
    try {
      final dio = await DioService.getInstance();
      final response = await dio.get('/profile');
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal memuat profil');
    }
  }
}