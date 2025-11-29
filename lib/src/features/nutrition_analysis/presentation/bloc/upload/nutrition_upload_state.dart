import 'package:equatable/equatable.dart';

import '../../../domain/entities/nutrition_record.dart';

enum UploadStatus {
  initial,
  uploading,
  uploaded,
  pending,
  processing,
  success,
  failure,
}

class NutritionUploadState extends Equatable {
  const NutritionUploadState({
    this.status = UploadStatus.initial,
    this.recordId,
    this.record,
    this.progress = 0,
    this.errorMessage,
    this.message,
  });

  final UploadStatus status;
  final String? recordId;
  final NutritionRecord? record;
  final int progress; // 0-100
  final String? errorMessage;
  final String? message; // Status message from SSE

  NutritionUploadState copyWith({
    UploadStatus? status,
    String? recordId,
    NutritionRecord? record,
    int? progress,
    String? errorMessage,
    String? message,
    bool clearError = false,
  }) {
    return NutritionUploadState(
      status: status ?? this.status,
      recordId: recordId ?? this.recordId,
      record: record ?? this.record,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, recordId, record, progress, errorMessage, message];
}
