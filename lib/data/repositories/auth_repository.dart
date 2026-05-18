import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _supabase = Supabase.instance.client;

  // LOGIN
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) throw Exception('Login gagal');

      print('Auth berhasil: ${response.user!.id}');

      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', response.user!.id)
          .maybeSingle();

      print('Profile: $profile');

      if (profile == null) throw Exception('Profile tidak ditemukan');

      return UserModel.fromJson(profile);
    } catch (e) {
      print('Login Error: $e');
      rethrow;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  // CEK SESSION (auto-login)
  Future<UserModel?> getCurrentUser() async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) return null;

      print('Session ada: ${session.user.id}');

      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', session.user.id)
          .maybeSingle();

      print('Profile session: $profile');

      if (profile == null) return null;

      return UserModel.fromJson(profile);
    } catch (e) {
      print('GetCurrentUser Error: $e');
      return null;
    }
  }
}