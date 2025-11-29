import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/api_exceptions.dart';
import '../../../../core/network/endpoints/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/nutrition_record_model.dart';

abstract class NutritionRemoteDataSource {
  Future<List<NutritionRecordModel>> fetchRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  });

  Future<String> uploadFoodImage(File imageFile);
}

@LazySingleton(as: NutritionRemoteDataSource)
class NutritionRemoteDataSourceImpl implements NutritionRemoteDataSource {
  NutritionRemoteDataSourceImpl(this._dio);

  final Dio _dio;
  
  // Old API base URL for nutrition records
  static const String _oldApiBaseUrl = 'https://app-api.spikeapi.com/v3';

  @override
  Future<List<NutritionRecordModel>> fetchRecords({
    DateTime? fromTimestamp,
    DateTime? toTimestamp,
  }) {
    return ApiErrorHandler.executeGuarded(() async {
      // Default to last 30 days if not specified
      final from = fromTimestamp ?? DateTime.now().subtract(const Duration(days: 30));
      final to = toTimestamp ?? DateTime.now();

      // Use old API base URL for nutrition records
      final fullUrl = '$_oldApiBaseUrl${ApiEndpoints.nutritionRecords}';
      final response = await _dio.getUri(
        Uri.parse(fullUrl).replace(
          queryParameters: {
            'from_timestamp': from.toUtc().toIso8601String(),
            'to_timestamp': to.toUtc().toIso8601String(),
          },
        ),
      );
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(NutritionRecordModel.fromJson)
            .toList();
      }
      throw ParsingException(
        message: 'Unexpected response shape when fetching records.',
        requestOptions: response.requestOptions,
      );
    });
  }

  @override
  Future<String> uploadFoodImage(File imageFile) {
    return ApiErrorHandler.executeGuarded(() async {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      });

      final response = await _dio.post(
        ApiEndpoints.nutritionUpload,
        data: formData,
        // Don't set Content-Type manually - Dio sets it automatically with boundary for multipart
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        // Handle wrapped response: {status: true, code: 200, data: {recordId: ...}, message: ...}
        if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
          final dataObj = data['data'] as Map<String, dynamic>;
          return dataObj['recordId']?.toString() ?? 
                 dataObj['record_id']?.toString() ?? 
                 '';
        }
        
        // Fallback to direct response structure
        return data['recordId']?.toString() ?? 
               data['record_id']?.toString() ?? 
               data['id']?.toString() ?? 
               '';
      }
      throw ParsingException(
        message: 'Unexpected response format from upload endpoint.',
        requestOptions: response.requestOptions,
      );
    });
  }
}
