import 'package:flutter/material.dart';

import '../../domain/entities/ble_device.dart';

class BleDeviceTile extends StatelessWidget {
  const BleDeviceTile({required this.device, super.key});

  final BleDevice device;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.bluetooth),
        title: Text(device.name.isNotEmpty ? device.name : 'Unknown device'),
        subtitle: Text('${device.id}\nRSSI: ${device.rssi} dBm'),
        isThreeLine: true,
        trailing: Icon(
          device.connectable ? Icons.link : Icons.link_off,
          color: device.connectable
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).disabledColor,
        ),
      ),
    );
  }
}

