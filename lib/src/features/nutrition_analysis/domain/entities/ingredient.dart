import 'package:equatable/equatable.dart';

class Ingredient extends Equatable {
  const Ingredient({
    required this.name,
    this.nameTranslated,
    this.servingSize,
    this.unit,
    this.nutritionalFields = const {},
  });

  final String name;
  final String? nameTranslated;
  final double? servingSize;
  final String? unit;
  final Map<String, num> nutritionalFields;

  @override
  List<Object?> get props => [
        name,
        nameTranslated,
        servingSize,
        unit,
        nutritionalFields,
      ];
}

