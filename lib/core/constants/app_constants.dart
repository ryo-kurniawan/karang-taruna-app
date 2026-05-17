class AppConstants {
  // Base URL API
  static const String baseUrl =
      'https://takarangtaruna-production.up.railway.app';

  // Prefix URL untuk gambar (path relatif dari API digabung ke sini)
  // Contoh: 'uploads/kucink.jpg' → baseUrl + '/' + 'uploads/kucink.jpg'
  static String imageUrl(String path) => '$baseUrl/$path';

  // Key untuk shared_preferences
  static const String keyToken = 'auth_token';
  static const String keyRole = 'user_role';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';

  // Role yang ada di sistem
  static const String roleKetuaUmum = 'ketua_umum';
  static const String roleKetuaDivisi = 'ketua_divisi';
}