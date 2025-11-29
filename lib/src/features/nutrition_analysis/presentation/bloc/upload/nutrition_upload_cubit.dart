import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:spike_poc/src/core/services/nutrition_stream_service.dart';
import 'package:spike_poc/src/features/nutrition_analysis/presentation/bloc/upload/nutrition_upload_state.dart';

import '../../../data/models/nutrition_record_model.dart';
import '../../../domain/usecases/upload_food_image_use_case.dart';

@injectable
class NutritionUploadCubit extends Cubit<NutritionUploadState> {
  NutritionUploadCubit({
    required this.uploadFoodImageUseCase,
    required this.streamService,
  }) : super(const NutritionUploadState());

  final UploadFoodImageUseCase uploadFoodImageUseCase;
  final NutritionStreamService streamService;
  StreamSubscription? _streamSubscription;

  /// Opens the SSE stream (should be called when screen initializes)
  void openStream() {
    _listenToStream();
  }

  /// Closes the SSE stream (should be called when screen disposes)
  void closeStream() {
    _streamSubscription?.cancel();
    streamService.close();
  }

  Future<void> uploadImage(File imageFile) async {
    // Stream should already be open from initState
    emit(state.copyWith(status: UploadStatus.uploading, errorMessage: null));
    
    final result = await uploadFoodImageUseCase(
      UploadFoodImageParams(imageFile),
    );
    
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: UploadStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (recordId) {
        // Update state with recordId - stream is already listening and will filter by it
        emit(state.copyWith(status: UploadStatus.uploaded, recordId: recordId));
      },
    );
  }

  void _listenToStream() {
    // Cancel existing subscription if any
    _streamSubscription?.cancel();
    
    // Open stream and start listening (even before we have recordId)
    _streamSubscription = streamService.openStream().listen(
      (event) {
        // Handle 'connected' event - just acknowledge, no state change needed
        if (event.type == 'connected') {
          // Connection established, waiting for updates
          return;
        }

        // Handle 'nutrition_update' events - only process if recordId matches
        if (event.type == 'nutrition_update') {
          final currentRecordId = state.recordId;
          
          // If we have a recordId, filter by it. Otherwise, accept all events
          // (This allows us to open stream before upload completes)
          if (currentRecordId != null && 
              currentRecordId.isNotEmpty && 
              event.recordId != null && 
              event.recordId != currentRecordId) {
            // This event is for a different record, ignore it
            return;
          }
          
          // If we don't have recordId yet, we can't process this event
          // (This will be filtered once we get recordId from upload response)
          if (currentRecordId == null || currentRecordId.isEmpty) {
            return;
          }

          if (event.status == 'pending') {
            emit(
              state.copyWith(
                status: UploadStatus.pending,
                progress: event.progress ?? 0,
                message: event.message,
              ),
            );
          } else if (event.status == 'processing') {
            emit(
              state.copyWith(
                status: UploadStatus.processing,
                progress: event.progress ?? 0,
                message: event.message,
              ),
            );
          } else if (event.status == 'completed' && event.record != null) {
            try {
              // The record from SSE has 'recordId' but NutritionRecordModel expects 'record_id'
              // Also need to add 'status' and 'uploaded_at' fields
              final recordJson = Map<String, dynamic>.from(event.record!);

              // Map recordId to record_id for the model
              if (recordJson.containsKey('recordId')) {
                recordJson['record_id'] = recordJson['recordId'];
              }

              // Add status and uploaded_at if not present
              recordJson['status'] = 'completed';
              if (!recordJson.containsKey('uploaded_at')) {
                recordJson['uploaded_at'] =
                    DateTime.now().toUtc().toIso8601String();
              }

              final nutritionRecord = NutritionRecordModel.fromJson(recordJson);
              emit(
                state.copyWith(
                  status: UploadStatus.success,
                  progress: 100,
                  record: nutritionRecord,
                  message: event.message,
                ),
              );
            } catch (e) {
              emit(
                state.copyWith(
                  status: UploadStatus.success,
                  progress: 100,
                  errorMessage: 'Failed to parse nutrition record: $e',
                ),
              );
            }
            _streamSubscription?.cancel();
          } else if (event.status == 'failed') {
            emit(
              state.copyWith(
                status: UploadStatus.failure,
                errorMessage: event.message ?? 'Analysis failed',
              ),
            );
            _streamSubscription?.cancel();
          }
        }
      },
      onError: (error) {
        emit(
          state.copyWith(
            status: UploadStatus.failure,
            errorMessage: error.toString(),
          ),
        );
      },
    );
  }

  void reset() {
    _streamSubscription?.cancel();
    emit(const NutritionUploadState());
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    streamService.close();
    return super.close();
  }
}
