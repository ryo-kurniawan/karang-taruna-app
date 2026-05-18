import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileBloc(this._profileRepository) : super(ProfileInitial()) {
    on<UpdateProfileRequested>(_onUpdate);
    on<ChangePasswordRequested>(_onChangePassword);
    on<ProfileReset>((_, emit) => emit(ProfileInitial()));
  }

  Future<void> _onUpdate(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      String? fotoUrl;
      if (event.fotoFile != null) {
        fotoUrl = await _profileRepository.uploadFoto(
          userId: event.userId,
          file: event.fotoFile!,
        );
      }

      final updated = await _profileRepository.updateProfile(
        userId: event.userId,
        nama: event.nama,
        foto: fotoUrl,
      );

      emit(ProfileUpdateSuccess(updated));
    } catch (e) {
      emit(ProfileFailure(e.toString()));
    }
  }

  Future<void> _onChangePassword(
    ChangePasswordRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      await _profileRepository.changePassword(event.newPassword);
      emit(ProfilePasswordChanged());
    } catch (e) {
      emit(ProfileFailure(e.toString()));
    }
  }
}