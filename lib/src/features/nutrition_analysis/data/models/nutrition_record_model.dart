import '../../domain/entities/ingredient.dart';
import '../../domain/entities/nutrition_record.dart';
import '../../domain/enums/nutrition_record_status.dart';
import 'ingredient_model.dart';

class NutritionRecordModel extends NutritionRecord {
  const NutritionRecordModel({
    required super.recordId,
    required super.status,
    required super.uploadedAt,
    super.modifiedAt,
    super.consumedAt,
    super.dishName,
    super.dishNameTranslated,
    super.dishDescription,
    super.dishDescriptionTranslated,
    super.nutriScore,
    super.servingSize,
    super.unit,
    super.nutritionalFields = const {},
    super.ingredients = const [],
    super.failureReason,
  });

  factory NutritionRecordModel.fromJson(Map<String, dynamic> json) {
    return NutritionRecordModel(
      recordId: json['record_id']?.toString() ?? '',
      status: nutritionStatusFromString(json['status']?.toString() ?? ''),
      uploadedAt:
          DateTime.tryParse(json['uploaded_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      modifiedAt: _parseDate(json['modified_at']),
      consumedAt: _parseDate(json['consumed_at']),
      dishName: json['dish_name'] as String?,
      dishNameTranslated: json['dish_name_translated'] as String?,
      dishDescription: json['dish_description'] as String?,
      dishDescriptionTranslated: json['dish_description_translated'] as String?,
      nutriScore: json['nutri_score'] as String?,
      servingSize: _toDouble(json['serving_size']),
      unit: json['unit'] as String?,
      nutritionalFields: _mapNumericFields(
        json['nutritional_fields'] as Map<String, dynamic>?,
      ),
      ingredients: _mapIngredients(json['ingredients']),
      failureReason: json['failure_reason'] as String?,
    );
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString())?.toUtc();
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static Map<String, num> _mapNumericFields(Map<String, dynamic>? raw) {
    if (raw == null) return const {};
    return raw.map((key, value) {
      final parsed = value is num ? value : num.tryParse(value.toString()) ?? 0;
      return MapEntry(key, parsed);
    });
  }

  static List<Ingredient> _mapIngredients(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(IngredientModel.fromJson)
          .toList();
    }
    return const [];
  }
}
