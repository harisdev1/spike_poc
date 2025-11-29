import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecases/base_use_case.dart';
import '../../../../core/errors/api_exceptions.dart';
import '../repositories/nutrition_repository.dart';

class UploadFoodImageParams {
  const UploadFoodImageParams(this.imageFile);

  final File imageFile;
}

@lazySingleton
class UploadFoodImageUseCase
    implements BaseUseCase<String, UploadFoodImageParams> {
  const UploadFoodImageUseCase(this._repository);

  final NutritionRepository _repository;

  @override
  Future<Either<Failure, String>> call(UploadFoodImageParams params) async {
    try {
      final recordId = await _repository.uploadFoodImage(params.imageFile);
      return Right(recordId);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(
        UnknownException(message: 'Unexpected error: $e'),
      );
    }
  }
}
