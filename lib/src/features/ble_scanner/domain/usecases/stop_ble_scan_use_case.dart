import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecases/base_use_case.dart';
import '../../../../core/errors/api_exceptions.dart';
import '../repositories/ble_repository.dart';

@lazySingleton
class StopBleScanUseCase implements BaseUseCase<void, NoParams> {
  const StopBleScanUseCase(this._repository);

  final BleRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    try {
      await _repository.stopScan();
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
