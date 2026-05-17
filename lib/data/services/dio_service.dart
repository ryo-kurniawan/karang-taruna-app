import 'package:dio/dio.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/token_storage.dart';

// DioService: konfigurasi HTTP client terpusat
// Semua request API melalui class ini
class DioService {
  static Dio? _dio;

  // Singleton pattern — pastikan hanya ada 1 instance Dio
  static Future<Dio> getInstance() async {
    if (_dio != null) return _dio!;

    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Interceptor: otomatis tambahkan token JWT ke setiap request
    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          // Tangani error umum di satu tempat
          if (error.response?.statusCode == 401) {
            // Token expired / tidak valid → bisa trigger logout
          }
          return handler.next(error);
        },
      ),
    );

    return _dio!;
  }

  // Reset instance (dipakai saat logout)
  static void reset() {
    _dio = null;
  }
}