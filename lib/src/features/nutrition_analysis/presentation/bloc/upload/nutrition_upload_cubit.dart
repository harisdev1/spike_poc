import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/nutrition_analysis_request.dart';
import '../../../domain/entities/nutrition_record.dart';
import '../../../domain/usecases/analyze_food_image.dart';

part 'nutrition_upload_state.dart';

@injectable
class NutritionUploadCubit extends Cubit<NutritionUploadState> {
  NutritionUploadCubit({required this.analyzeFoodImageUseCase})
      : super(const NutritionUploadState());

  final AnalyzeFoodImageUseCase analyzeFoodImageUseCase;

  Future<void> submit(NutritionAnalysisRequest request) async {
    emit(state.copyWith(status: UploadStatus.submitting, errorMessage: null));
    try {
      final record = await analyzeFoodImageUseCase(request);
      emit(
        state.copyWith(
          status: UploadStatus.success,
          record: record,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void reset() {
    emit(const NutritionUploadState());
  }
}

