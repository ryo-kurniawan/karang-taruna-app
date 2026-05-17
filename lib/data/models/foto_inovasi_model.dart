class FotoInovasiModel {
  final int id;
  final int inovasiId;
  final String fileUrl;

  FotoInovasiModel({
    required this.id,
    required this.inovasiId,
    required this.fileUrl,
  });

  factory FotoInovasiModel.fromJson(Map<String, dynamic> json) {
    return FotoInovasiModel(
      id: json['id'] ?? 0,
      inovasiId: json['inovasi_id'] ?? 0,
      fileUrl: json['file_url'] ?? '',
    );
  }
}