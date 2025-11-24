import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../entities/nutrition_record.dart';
import '../repositories/nutrition_repository.dart';
import 'base_use_case.dart';

@lazySingleton
class GetNutritionRecordsUseCase
    implements BaseUseCase<List<NutritionRecord>, GetNutritionRecordsParams> {
  const GetNutritionRecordsUseCase(this._repository);

  final NutritionRepository _repository;

  @override
  Future<List<NutritionRecord>> call(GetNutritionRecordsParams params) {
    return _repository.getNutritionRecords(
      fromTimestamp: params.fromTimestamp,
      toTimestamp: params.toTimestamp,
    );
  }
}

class GetNutritionRecordsParams extends Equatable {
  const GetNutritionRecordsParams({
    this.fromTimestamp,
    this.toTimestamp,
  });

  final DateTime? fromTimestamp;
  final DateTime? toTimestamp;

  @override
  List<Object?> get props => [fromTimestamp, toTimestamp];
}

