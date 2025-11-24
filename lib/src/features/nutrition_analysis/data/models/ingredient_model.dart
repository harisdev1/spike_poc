import '../../domain/entities/ingredient.dart';

class IngredientModel extends Ingredient {
  const IngredientModel({
    required super.name,
    super.nameTranslated,
    super.servingSize,
    super.unit,
    super.nutritionalFields = const {},
  });

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      name: json['name'] as String? ?? 'Unknown ingredient',
      nameTranslated: json['name_translated'] as String?,
      servingSize: _toDouble(json['serving_size']),
      unit: json['unit'] as String?,
      nutritionalFields: _mapNumericFields(
        json['nutritional_fields'] as Map<String, dynamic>?,
      ),
    );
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
}

