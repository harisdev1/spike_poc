import '../entities/nutrition_analysis_request.dart';
import '../entities/nutrition_record.dart';

abstract class NutritionRepository {
  Future<List<NutritionRecord>> getNutritionRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  });

  Future<NutritionRecord> analyzeFoodImage(
    NutritionAnalysisRequest request,
  );
}

