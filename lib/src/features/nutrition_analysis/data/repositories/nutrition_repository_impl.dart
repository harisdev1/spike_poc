import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../domain/entities/nutrition_record.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../datasources/nutrition_remote_data_source.dart';

@LazySingleton(as: NutritionRepository)
class NutritionRepositoryImpl implements NutritionRepository {
  const NutritionRepositoryImpl(this._remoteDataSource);

  final NutritionRemoteDataSource _remoteDataSource;

  @override
  Future<String> uploadFoodImage(File imageFile) {
    return _remoteDataSource.uploadFoodImage(imageFile);
  }

  @override
  Future<List<NutritionRecord>> getNutritionRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  }) async {
    final models = await _remoteDataSource.fetchRecords(
      fromTimestamp: fromTimestamp,
      toTimestamp: toTimestamp,
    );
    // NutritionRecordModel extends NutritionRecord, so we can return directly
    return models;
  }
}
