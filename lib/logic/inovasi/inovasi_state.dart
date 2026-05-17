import 'package:equatable/equatable.dart';
import '../../data/models/inovasi_model.dart';

abstract class InovasiState extends Equatable {
  @override
  List<Object?> get props => [];
}

class InovasiInitial extends InovasiState {}
class InovasiLoading extends InovasiState {}

class InovasiLoaded extends InovasiState {
  final List<InovasiModel> inovasiList;
  InovasiLoaded(this.inovasiList);
  @override
  List<Object?> get props => [inovasiList];
}

class InovasiError extends InovasiState {
  final String message;
  InovasiError(this.message);
  @override
  List<Object?> get props => [message];
}

class InovasiActionSuccess extends InovasiState {
  final String message;
  InovasiActionSuccess(this.message);
  @override
  List<Object?> get props => [message];
}