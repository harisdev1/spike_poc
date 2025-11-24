import 'package:equatable/equatable.dart';

import '../enums/nutrition_record_status.dart';
import 'ingredient.dart';

class NutritionRecord extends Equatable {
  const NutritionRecord({
    required this.recordId,
    required this.status,
    required this.uploadedAt,
    this.modifiedAt,
    this.consumedAt,
    this.dishName,
    this.dishNameTranslated,
    this.dishDescription,
    this.dishDescriptionTranslated,
    this.nutriScore,
    this.servingSize,
    this.unit,
    this.nutritionalFields = const {},
    this.ingredients = const [],
    this.failureReason,
  });

  final String recordId;
  final NutritionRecordStatus status;
  final DateTime uploadedAt;
  final DateTime? modifiedAt;
  final DateTime? consumedAt;
  final String? dishName;
  final String? dishNameTranslated;
  final String? dishDescription;
  final String? dishDescriptionTranslated;
  final String? nutriScore;
  final double? servingSize;
  final String? unit;
  final Map<String, num> nutritionalFields;
  final List<Ingredient> ingredients;
  final String? failureReason;

  bool get isCompleted => status == NutritionRecordStatus.completed;
  bool get isFailed => status == NutritionRecordStatus.failed;

  @override
  List<Object?> get props => [
        recordId,
        status,
        uploadedAt,
        modifiedAt,
        consumedAt,
        dishName,
        dishNameTranslated,
        dishDescription,
        dishDescriptionTranslated,
        nutriScore,
        servingSize,
        unit,
        nutritionalFields,
        ingredients,
        failureReason,
      ];
}

