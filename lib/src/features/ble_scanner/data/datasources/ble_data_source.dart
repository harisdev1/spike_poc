import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/api_exceptions.dart';
import '../../domain/entities/ble_device.dart';
import '../models/ble_device_model.dart';

abstract class BleDataSource {
  Stream<List<BleDevice>> watchScanResults();

  Stream<bool> watchIsScanning();

  Future<void> startScan();

  Future<void> stopScan();
}

@LazySingleton(as: BleDataSource)
class BleDataSourceImpl implements BleDataSource {
  BleDataSourceImpl();

  @override
  Future<void> startScan() async {
    try {
      if (await FlutterBluePlus.isScanning.first) {
        await FlutterBluePlus.stopScan();
      }
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
    } on Exception catch (error) {
      throw UnknownException(message: 'Failed to start BLE scan: $error');
    }
  }

  @override
  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } on Exception catch (error) {
      throw UnknownException(message: 'Failed to stop BLE scan: $error');
    }
  }

  @override
  Stream<List<BleDevice>> watchScanResults() {
    return FlutterBluePlus.scanResults.map(
      (results) => results
          .map(BleDeviceModel.fromScanResult)
          .map((model) => model.toEntity())
          .toList(),
    );
  }

  @override
  Stream<bool> watchIsScanning() {
    return FlutterBluePlus.isScanning;
  }
}

