class UserModel {
  final int id;
  final String nama;
  final String email;
  final String foto;
  final String role;
  final String status;

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.foto,
    required this.role,
    required this.status,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      foto: json['foto'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'foto': foto,
      'role': role,
      'status': status,
    };
  }
}