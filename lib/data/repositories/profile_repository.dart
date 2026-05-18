import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class ProfileRepository {
  final _supabase = Supabase.instance.client;

  // UPDATE profile (nama & foto)
  Future<UserModel> updateProfile({
    required String userId,
    required String nama,
    String? foto,
  }) async {
    try {
      final data = <String, dynamic>{'nama': nama};
      if (foto != null) data['foto'] = foto;

      final response = await _supabase
          .from('profiles')
          .update(data)
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      print('UpdateProfile Error: $e');
      rethrow;
    }
  }

  // UPLOAD foto ke Supabase Storage
  Future<String> uploadFoto({
    required String userId,
    required File file,
  }) async {
    try {
      final ext = file.path.split('.').last;
      final path = '$userId/avatar.$ext';

      await _supabase.storage.from('profile-photos').upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );

      final url = _supabase.storage.from('profile-photos').getPublicUrl(path);
      // Cache buster supaya foto baru langsung tampil
      return '$url?t=${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      print('UploadFoto Error: $e');
      rethrow;
    }
  }

  // CHANGE password
  Future<void> changePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      print('ChangePassword Error: $e');
      rethrow;
    }
  }
}