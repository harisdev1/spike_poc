import 'package:injectable/injectable.dart';

import '../../../../core/usecases/base_use_case.dart';
import '../../domain/entities/ble_device.dart';
import '../repositories/ble_repository.dart';

/// Use case for watching BLE scan results stream
/// Note: This doesn't use Either since streams handle errors via onError
@lazySingleton
class WatchBleDevicesUseCase {
  const WatchBleDevicesUseCase(this._repository);

  final BleRepository _repository;

  Future<Stream<List<BleDevice>>> call(NoParams params) {
    return Future.value(_repository.watchScanResults());
  }
}
