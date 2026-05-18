import 'dart:io';

abstract class ProfileEvent {}

class UpdateProfileRequested extends ProfileEvent {
  final String userId;
  final String nama;
  final File? fotoFile;

  UpdateProfileRequested({
    required this.userId,
    required this.nama,
    this.fotoFile,
  });
}

class ChangePasswordRequested extends ProfileEvent {
  final String newPassword;
  ChangePasswordRequested(this.newPassword);
}

class ProfileReset extends ProfileEvent {}