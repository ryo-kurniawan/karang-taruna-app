class KategoriModel {
  final int id;
  final String nama;

  KategoriModel({required this.id, required this.nama});

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      // API pakai 'ID' kapital untuk kategori
      id: json['ID'] ?? json['id'] ?? 0,
      nama: json['Nama'] ?? json['nama'] ?? '',
    );
  }
}