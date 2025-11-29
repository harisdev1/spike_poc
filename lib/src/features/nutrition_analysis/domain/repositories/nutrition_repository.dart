import 'dart:io';

import '../entities/nutrition_record.dart';

abstract class NutritionRepository {
  Future<List<NutritionRecord>> getNutritionRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  });

  Future<String> uploadFoodImage(File imageFile);
}
