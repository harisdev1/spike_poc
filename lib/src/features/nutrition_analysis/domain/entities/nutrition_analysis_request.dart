import 'package:equatable/equatable.dart';

import '../enums/analysis_mode.dart';

class NutritionAnalysisRequest extends Equatable {
  const NutritionAnalysisRequest({
    this.base64Body,
    this.bodyUrl,
    this.analysisMode = AnalysisMode.precise,
    this.countryCode = 'us',
    this.languageCode = 'en',
    this.includeDishDescription = false,
    this.includeIngredients = false,
    this.includeNutriScore = false,
    this.includeNutritionFields,
    this.waitOnProcess = false,
    this.includeConsumedAtTimestamp = false,
    this.consumedAt,
    this.ignoreCache = false,
  }) : assert(
          base64Body != null || bodyUrl != null,
          'Either base64Body or bodyUrl must be provided.',
        );

  final String? base64Body;
  final String? bodyUrl;
  final AnalysisMode analysisMode;
  final String countryCode;
  final String languageCode;
  final bool includeDishDescription;
  final bool includeIngredients;
  final bool includeNutriScore;
  final List<String>? includeNutritionFields;
  final bool waitOnProcess;
  final bool includeConsumedAtTimestamp;
  final DateTime? consumedAt;
  final bool ignoreCache;

  Map<String, dynamic> toJson() {
    return {
      if (base64Body != null) 'body': base64Body,
      if (bodyUrl != null) 'body_url': bodyUrl,
      'analysis_mode': analysisMode.value,
      'country_code': countryCode,
      'language_code': languageCode,
      'include_dish_description': includeDishDescription,
      'include_ingredients': includeIngredients,
      'include_nutri_score': includeNutriScore,
      if (includeNutritionFields != null && includeNutritionFields!.isNotEmpty)
        'include_nutrition_fields': includeNutritionFields,
      'wait_on_process': waitOnProcess,
      if (includeConsumedAtTimestamp && consumedAt != null)
        'consumed_at': consumedAt!.toUtc().toIso8601String(),
      'ignore_cache': ignoreCache,
    };
  }

  @override
  List<Object?> get props => [
        base64Body,
        bodyUrl,
        analysisMode,
        countryCode,
        languageCode,
        includeDishDescription,
        includeIngredients,
        includeNutriScore,
        includeNutritionFields,
        waitOnProcess,
        includeConsumedAtTimestamp,
        consumedAt,
        ignoreCache,
      ];
}

