import 'user_model.dart';
import 'kategori_model.dart';
import 'foto_inovasi_model.dart';

class InovasiModel {
  final int id;
  final int userId;
  final int kategoriId;
  final String judul;
  final String deskripsi;
  final String tanggalDiajukan;
  final String status; // 'pending' | 'approved' | 'rejected'
  final UserModel? user;
  final KategoriModel? kategori;
  final List<FotoInovasiModel> fotoInovasi;

  InovasiModel({
    required this.id,
    required this.userId,
    required this.kategoriId,
    required this.judul,
    required this.deskripsi,
    required this.tanggalDiajukan,
    required this.status,
    this.user,
    this.kategori,
    required this.fotoInovasi,
  });

  factory InovasiModel.fromJson(Map<String, dynamic> json) {
    return InovasiModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      kategoriId: json['kategori_id'] ?? 0,
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      tanggalDiajukan: json['tanggal_diajukan'] ?? '',
      status: json['status'] ?? 'pending',
      user: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : null,
      kategori: json['kategori'] != null
          ? KategoriModel.fromJson(json['kategori'])
          : null,
      fotoInovasi: (json['foto_inovasi'] as List? ?? [])
          .map((e) => FotoInovasiModel.fromJson(e))
          .toList(),
    );
  }
}