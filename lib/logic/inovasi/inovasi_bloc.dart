import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/inovasi_repository.dart';
import 'inovasi_event.dart';
import 'inovasi_state.dart';

class InovasiBloc extends Bloc<InovasiEvent, InovasiState> {
  final InovasiRepository _repository;

  InovasiBloc(this._repository) : super(InovasiInitial()) {
    on<LoadInovasi>(_onLoad);
    on<SubmitInovasi>(_onSubmit);
    on<UpdateStatusInovasi>(_onUpdateStatus);
    on<DeleteInovasi>(_onDelete);
  }

  Future<void> _onLoad(LoadInovasi e, Emitter<InovasiState> emit) async {
    emit(InovasiLoading());
    try {
      final list = await _repository.getInovasiList();
      emit(InovasiLoaded(list));
    } catch (e) {
      emit(InovasiError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onSubmit(SubmitInovasi e, Emitter<InovasiState> emit) async {
    emit(InovasiLoading());
    try {
      await _repository.createInovasi(
        judul: e.judul,
        deskripsi: e.deskripsi,
        kategoriId: e.kategoriId,
        fotoPath: e.fotoPath,
      );
      emit(InovasiActionSuccess('Inovasi berhasil diajukan'));
    } catch (e) {
      emit(InovasiError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onUpdateStatus(
    UpdateStatusInovasi e,
    Emitter<InovasiState> emit,
  ) async {
    try {
      await _repository.updateStatus(id: e.id, status: e.status);
      emit(InovasiActionSuccess('Status berhasil diubah'));
    } catch (err) {
      emit(InovasiError(err.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onDelete(DeleteInovasi e, Emitter<InovasiState> emit) async {
    try {
      await _repository.deleteInovasi(e.id);
      emit(InovasiActionSuccess('Inovasi berhasil dihapus'));
    } catch (err) {
      emit(InovasiError(err.toString().replaceAll('Exception: ', '')));
    }
  }
}