import '../entities/ble_device.dart';

abstract class BleRepository {
  Stream<List<BleDevice>> watchScanResults();

  Stream<bool> watchIsScanning();

  Future<void> startScan();

  Future<void> stopScan();
}

