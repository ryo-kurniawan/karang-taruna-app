import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import 'user_management_event.dart';
import 'user_management_state.dart';

class UserManagementBloc
    extends Bloc<UserManagementEvent, UserManagementState> {
  final UserRepository _repo;
  List<UserModel> _cache = [];

  UserManagementBloc(this._repo) : super(UserManagementInitial()) {
    on<LoadUsersRequested>(_onLoad);
    on<UpdateUserStatusRequested>(_onUpdateStatus);
    on<UpdateUserRoleRequested>(_onUpdateRole);
    on<CreateUserRequested>(_onCreate); // ← WAJIB ADA
  }

  Future<void> _onLoad(
    LoadUsersRequested event,
    Emitter<UserManagementState> emit,
  ) async {
    emit(UserManagementLoading());
    try {
      _cache = await _repo.getAllUsers();
      emit(UserManagementLoaded(_cache));
    } catch (e) {
      emit(UserManagementFailure(e.toString()));
    }
  }

  Future<void> _onUpdateStatus(
    UpdateUserStatusRequested event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      final updated = await _repo.updateUserStatus(
        userId: event.userId,
        status: event.status,
      );
      _cache = _cache.map((u) => u.id == updated.id ? updated : u).toList();

      final msg = event.status == 'active'
          ? '${updated.nama} berhasil diaktifkan'
          : '${updated.nama} berhasil dinonaktifkan';
      emit(UserManagementActionSuccess(users: _cache, message: msg));
      emit(UserManagementLoaded(_cache));
    } catch (e) {
      emit(UserManagementFailure(e.toString()));
      emit(UserManagementLoaded(_cache));
    }
  }

  Future<void> _onUpdateRole(
    UpdateUserRoleRequested event,
    Emitter<UserManagementState> emit,
  ) async {
    try {
      final updated = await _repo.updateUserRole(
        userId: event.userId,
        role: event.role,
      );
      _cache = _cache.map((u) => u.id == updated.id ? updated : u).toList();

      emit(UserManagementActionSuccess(
        users: _cache,
        message: 'Role ${updated.nama} berhasil diubah',
      ));
      emit(UserManagementLoaded(_cache));
    } catch (e) {
      emit(UserManagementFailure(e.toString()));
      emit(UserManagementLoaded(_cache));
    }
  }

  Future<void> _onCreate(
    CreateUserRequested event,
    Emitter<UserManagementState> emit,
  ) async {
    emit(UserManagementCreating());
    try {
      final newUser = await _repo.createUser(
        nama: event.nama,
        email: event.email,
        password: event.password,
        role: event.role,
      );
      _cache = [..._cache, newUser]
        ..sort((a, b) => a.nama.compareTo(b.nama));

      emit(UserManagementActionSuccess(
        users: _cache,
        message: '${newUser.nama} berhasil ditambahkan',
      ));
      emit(UserManagementLoaded(_cache));
    } catch (e) {
      emit(UserManagementFailure(e.toString()));
      emit(UserManagementLoaded(_cache));
    }
  }
}