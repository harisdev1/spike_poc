import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:spike_poc/src/features/nutrition_analysis/domain/entities/nutrition_record.dart';

import '../../../domain/usecases/get_nutrition_records.dart';

part 'nutrition_records_state.dart';

@injectable
class NutritionRecordsCubit extends Cubit<NutritionRecordsState> {
  NutritionRecordsCubit({required this.getNutritionRecordsUseCase})
    : super(const NutritionRecordsState());

  final GetNutritionRecordsUseCase getNutritionRecordsUseCase;

  Future<void> fetchRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  }) async {
    emit(state.copyWith(status: RecordsStatus.loading, errorMessage: null));
    try {
      final records = await getNutritionRecordsUseCase(
        GetNutritionRecordsParams(
          fromTimestamp: fromTimestamp,
          toTimestamp: toTimestamp,
        ),
      );
      emit(
        state.copyWith(
          status: RecordsStatus.success,
          records: records,
          errorMessage: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: RecordsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
