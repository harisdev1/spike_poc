import 'package:injectable/injectable.dart';

import '../../../../core/usecases/base_use_case.dart';
import '../repositories/ble_repository.dart';

/// Use case for watching BLE scan status stream
/// Note: This doesn't use Either since streams handle errors via onError
@lazySingleton
class WatchBleStatusUseCase {
  const WatchBleStatusUseCase(this._repository);

  final BleRepository _repository;

  Future<Stream<bool>> call(NoParams params) {
    return Future.value(_repository.watchIsScanning());
  }
}
