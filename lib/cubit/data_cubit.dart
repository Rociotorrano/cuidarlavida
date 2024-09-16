import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part '../cubit/data_state.dart';

class DataCubit extends Cubit<DataCubitState> {
  DataCubit() : super(const DataCubitState());

  void guardarDni(String dni) {
    emit(state.copyWith(dni: dni));
  }

  void borrarDni() {
    emit(state.copyWith(dni: null));
  }
}
