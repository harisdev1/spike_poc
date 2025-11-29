import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecases/base_use_case.dart';
import '../../../../core/errors/api_exceptions.dart';
import '../repositories/ble_repository.dart';

@lazySingleton
class StartBleScanUseCase implements BaseUseCase<void, NoParams> {
  const StartBleScanUseCase(this._repository);

  final BleRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    try {
      await _repository.startScan();
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(
        UnknownException(message: 'Unexpected error: $e'),
      );
    }
  }
}
