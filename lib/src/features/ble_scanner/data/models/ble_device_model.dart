import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../domain/entities/ble_device.dart';

class BleDeviceModel {
  BleDeviceModel({
    required this.id,
    required this.name,
    required this.rssi,
    required this.connectable,
  });

  final String id;
  final String name;
  final int rssi;
  final bool connectable;

  factory BleDeviceModel.fromScanResult(ScanResult result) {
    final device = result.device;
    return BleDeviceModel(
      id: device.remoteId.str,
      name: device.platformName.isNotEmpty
          ? device.platformName
          : device.advName,
      rssi: result.rssi,
      connectable: result.advertisementData.connectable,
    );
  }

  BleDevice toEntity() => BleDevice(
        id: id,
        name: name.isEmpty ? 'Unknown' : name,
        rssi: rssi,
        connectable: connectable,
      );
}

