import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecases/base_use_case.dart';
import '../../../../core/errors/api_exceptions.dart';
import '../entities/nutrition_record.dart';
import '../repositories/nutrition_repository.dart';

@lazySingleton
class GetNutritionRecordsUseCase
    implements BaseUseCase<List<NutritionRecord>, GetNutritionRecordsParams> {
  const GetNutritionRecordsUseCase(this._repository);

  final NutritionRepository _repository;

  @override
  Future<Either<Failure, List<NutritionRecord>>> call(
    GetNutritionRecordsParams params,
  ) async {
    try {
      final records = await _repository.getNutritionRecords(
        fromTimestamp: params.fromTimestamp,
        toTimestamp: params.toTimestamp,
      );
      return Right(records);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(
        UnknownException(message: 'Unexpected error: $e'),
      );
    }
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
