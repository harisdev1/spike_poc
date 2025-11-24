import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/endpoints/api_endpoints.dart';
import '../../domain/entities/nutrition_analysis_request.dart';
import '../models/nutrition_record_model.dart';

abstract class NutritionRemoteDataSource {
  Future<List<NutritionRecordModel>> fetchRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  });

  Future<NutritionRecordModel> analyzeFoodImage(
    NutritionAnalysisRequest request,
  );
}

@LazySingleton(as: NutritionRemoteDataSource)
class NutritionRemoteDataSourceImpl implements NutritionRemoteDataSource {
  NutritionRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<NutritionRecordModel>> fetchRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  }) async {
    try {
      // Default to last 30 days if not specified
      final from = fromTimestamp ?? DateTime.now().subtract(const Duration(days: 30));
      final to = toTimestamp ?? DateTime.now();

      final response = await _dio.get(
        ApiEndpoints.nutritionRecords,
        queryParameters: {
          'from_timestamp': from.toUtc().toIso8601String(),
          'to_timestamp': to.toUtc().toIso8601String(),
        },
      );
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(NutritionRecordModel.fromJson)
            .toList();
      }
      throw const ApiException(
        message: 'Unexpected response shape when fetching records.',
      );
    } on DioException catch (error) {
      throw ApiException(
        message: error.message ?? 'Failed to fetch nutrition records.',
        statusCode: error.response?.statusCode,
        details: error.response?.data,
      );
    }
  }

  @override
  Future<NutritionRecordModel> analyzeFoodImage(
    NutritionAnalysisRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.nutritionRecords,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return NutritionRecordModel.fromJson(data);
      }
      throw const ApiException(
        message: 'Unexpected response while analyzing the food image.',
      );
    } on DioException catch (error) {
      throw ApiException(
        message: error.message ?? 'Failed to analyze the food image.',
        statusCode: error.response?.statusCode,
        details: error.response?.data,
      );
    }
  }
}

