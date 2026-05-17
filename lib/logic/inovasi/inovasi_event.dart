import 'package:equatable/equatable.dart';

abstract class InovasiEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// Muat daftar inovasi
class LoadInovasi extends InovasiEvent {}

// Submit inovasi baru
class SubmitInovasi extends InovasiEvent {
  final String judul;
  final String deskripsi;
  final int kategoriId;
  final String? fotoPath;
  SubmitInovasi({
    required this.judul,
    required this.deskripsi,
    required this.kategoriId,
    this.fotoPath,
  });
  @override
  List<Object?> get props => [judul, deskripsi, kategoriId, fotoPath];
}

// Approve atau reject inovasi (ketua_umum)
class UpdateStatusInovasi extends InovasiEvent {
  final int id;
  final String status;
  UpdateStatusInovasi({required this.id, required this.status});
  @override
  List<Object?> get props => [id, status];
}

// Hapus inovasi
class DeleteInovasi extends InovasiEvent {
  final int id;
  DeleteInovasi(this.id);
  @override
  List<Object?> get props => [id];
}