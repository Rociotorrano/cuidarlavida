part of 'data_cubit.dart';

class DataCubitState extends Equatable {
  final String? dni;

  const DataCubitState({
    this.dni,
  });

  DataCubitState copyWith({
    String? dni,
  }) =>
      DataCubitState(
        dni: dni ?? this.dni,
      );

  @override
  List<Object?> get props => [dni];
}
