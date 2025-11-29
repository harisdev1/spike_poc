import 'package:injectable/injectable.dart';

import '../../domain/entities/ble_device.dart';
import '../../domain/repositories/ble_repository.dart';
import '../datasources/ble_data_source.dart';

@LazySingleton(as: BleRepository)
class BleRepositoryImpl implements BleRepository {
  const BleRepositoryImpl(this._dataSource);

  final BleDataSource _dataSource;

  @override
  Future<void> startScan() => _dataSource.startScan();

  @override
  Future<void> stopScan() => _dataSource.stopScan();

  @override
  Stream<bool> watchIsScanning() => _dataSource.watchIsScanning();

  @override
  Stream<List<BleDevice>> watchScanResults() =>
      _dataSource.watchScanResults();
}

