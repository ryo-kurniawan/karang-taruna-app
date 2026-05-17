import 'package:dio/dio.dart';
import '../models/inovasi_model.dart';
import '../services/dio_service.dart';

class InovasiRepository {
  // GET /inovasi — public, tidak perlu login
  Future<List<InovasiModel>> getInovasiList() async {
    try {
      final dio = await DioService.getInstance();
      final response = await dio.get('/inovasi');
      final List data = response.data['data'] ?? [];
      return data.map((e) => InovasiModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal memuat inovasi');
    }
  }

  // POST /inovasi — perlu login (ketua_divisi)
  Future<void> createInovasi({
    required String judul,
    required String deskripsi,
    required int kategoriId,
    String? fotoPath, // path file foto lokal (opsional)
  }) async {
    try {
      final dio = await DioService.getInstance();

      // Jika ada foto, pakai multipart/form-data
      if (fotoPath != null) {
        final formData = FormData.fromMap({
          'judul': judul,
          'deskripsi': deskripsi,
          'kategori_id': kategoriId,
          'foto': await MultipartFile.fromFile(fotoPath),
        });
        await dio.post('/inovasi', data: formData);
      } else {
        await dio.post('/inovasi', data: {
          'judul': judul,
          'deskripsi': deskripsi,
          'kategori_id': kategoriId,
        });
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal membuat inovasi');
    }
  }

  // PUT /inovasi/:id/status — ketua_umum saja
  Future<void> updateStatus({
    required int id,
    required String status, // 'approved' atau 'rejected'
  }) async {
    try {
      final dio = await DioService.getInstance();
      await dio.put('/inovasi/$id/status', data: {'status': status});
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal update status');
    }
  }

  // DELETE /inovasi/:id
  Future<void> deleteInovasi(int id) async {
    try {
      final dio = await DioService.getInstance();
      await dio.delete('/inovasi/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal hapus inovasi');
    }
  }
}