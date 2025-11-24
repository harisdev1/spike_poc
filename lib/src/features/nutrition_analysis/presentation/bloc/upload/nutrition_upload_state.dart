part of 'nutrition_upload_cubit.dart';

enum UploadStatus { idle, submitting, success, failure }

class NutritionUploadState extends Equatable {
  const NutritionUploadState({
    this.status = UploadStatus.idle,
    this.record,
    this.errorMessage,
  });

  final UploadStatus status;
  final NutritionRecord? record;
  final String? errorMessage;

  NutritionUploadState copyWith({
    UploadStatus? status,
    NutritionRecord? record,
    String? errorMessage,
  }) {
    return NutritionUploadState(
      status: status ?? this.status,
      record: record ?? this.record,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, record, errorMessage];
}

