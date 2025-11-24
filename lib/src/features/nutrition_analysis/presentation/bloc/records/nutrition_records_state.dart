part of 'nutrition_records_cubit.dart';

enum RecordsStatus { initial, loading, success, failure }

class NutritionRecordsState extends Equatable {
  const NutritionRecordsState({
    this.status = RecordsStatus.initial,
    this.records = const [],
    this.errorMessage,
  });

  final RecordsStatus status;
  final List<NutritionRecord> records;
  final String? errorMessage;

  NutritionRecordsState copyWith({
    RecordsStatus? status,
    List<NutritionRecord>? records,
    String? errorMessage,
  }) {
    return NutritionRecordsState(
      status: status ?? this.status,
      records: records ?? this.records,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, records, errorMessage];
}

