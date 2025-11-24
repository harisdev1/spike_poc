import 'package:injectable/injectable.dart';

import '../entities/nutrition_analysis_request.dart';
import '../entities/nutrition_record.dart';
import '../repositories/nutrition_repository.dart';
import 'base_use_case.dart';

@lazySingleton
class AnalyzeFoodImageUseCase
    implements BaseUseCase<NutritionRecord, NutritionAnalysisRequest> {
  const AnalyzeFoodImageUseCase(this._repository);

  final NutritionRepository _repository;

  @override
  Future<NutritionRecord> call(NutritionAnalysisRequest request) {
    return _repository.analyzeFoodImage(request);
  }
}

