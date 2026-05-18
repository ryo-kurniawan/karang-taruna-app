import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class UserRepository {
  final _supabase = Supabase.instance.client;

  // GET semua user
  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .order('nama', ascending: true);

      return (response as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
    } catch (e) {
      print('GetAllUsers Error: $e');
      rethrow;
    }
  }

  // UPDATE status (aktifkan/nonaktifkan)
  Future<UserModel> updateUserStatus({
    required String userId,
    required String status,
  }) async {
    try {
      final response = await _supabase
          .from('profiles')
          .update({'status': status})
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      print('UpdateUserStatus Error: $e');
      rethrow;
    }
  }

  // UPDATE role
  Future<UserModel> updateUserRole({
    required String userId,
    required String role,
  }) async {
    try {
      final response = await _supabase
          .from('profiles')
          .update({'role': role})
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      print('UpdateUserRole Error: $e');
      rethrow;
    }
  }

  Future<UserModel> createUser({
    required String nama,
    required String email,
    required String password,
    required String role,
  }) async {
    // Simpan refresh token admin sebelum signUp
    final adminRefreshToken = _supabase.auth.currentSession?.refreshToken;
    if (adminRefreshToken == null) {
      throw Exception('Sesi admin tidak ditemukan, silakan login ulang');
    }

    try {
      // 1. Buat akun auth user baru (ini akan switch session)
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final newUser = authResponse.user;
      if (newUser == null) {
        throw Exception('Gagal membuat user baru');
      }

      // 2. Restore session admin SEBELUM lanjut insert profile
      await _supabase.auth.setSession(adminRefreshToken);

      // 3. Insert/upsert ke tabel profiles sebagai admin
      final response = await _supabase
          .from('profiles')
          .upsert({
            'id': newUser.id,
            'nama': nama,
            'email': email,
            'role': role,
            'status': 'active',
          })
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      // Pastikan session admin dipulihkan walaupun error
      try {
        await _supabase.auth.setSession(adminRefreshToken);
      } catch (_) {}
      print('CreateUser Error: $e');
      rethrow;
    }
  }
}
