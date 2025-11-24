import 'package:injectable/injectable.dart';

import '../../domain/entities/nutrition_analysis_request.dart';
import '../../domain/entities/nutrition_record.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../datasources/nutrition_remote_data_source.dart';

@LazySingleton(as: NutritionRepository)
class NutritionRepositoryImpl implements NutritionRepository {
  const NutritionRepositoryImpl(this._remoteDataSource);

  final NutritionRemoteDataSource _remoteDataSource;

  @override
  Future<NutritionRecord> analyzeFoodImage(
    NutritionAnalysisRequest request,
  ) {
    return _remoteDataSource.analyzeFoodImage(request);
  }

  @override
  Future<List<NutritionRecord>> getNutritionRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  }) {
    return _remoteDataSource.fetchRecords(
      fromTimestamp: fromTimestamp,
      toTimestamp: toTimestamp,
    );
  }
}

