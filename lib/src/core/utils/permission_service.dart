import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

@lazySingleton
class PermissionService {
  Future<bool> ensureBlePermissions() async {
    final permissions = <Permission>[
      if (Platform.isAndroid) ...[
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
        Permission.locationWhenInUse,
      ] else ...[
        Permission.bluetooth,
      ],
    ];

    final statuses = await permissions.request();
    return statuses.values.every(
      (status) => status == PermissionStatus.granted,
    );
  }
}

