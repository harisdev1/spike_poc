import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    
    final result = await getNutritionRecordsUseCase(
      GetNutritionRecordsParams(
        fromTimestamp: fromTimestamp,
        toTimestamp: toTimestamp,
      ),
    );
    
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: RecordsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (records) {
        emit(
          state.copyWith(
            status: RecordsStatus.success,
            records: records,
            errorMessage: null,
          ),
        );
      },
    );
  }
}
