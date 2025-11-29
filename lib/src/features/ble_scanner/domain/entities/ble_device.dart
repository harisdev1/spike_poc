import 'package:equatable/equatable.dart';

class BleDevice extends Equatable {
  const BleDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.connectable,
  });

  final String id;
  final String name;
  final int rssi;
  final bool connectable;

  @override
  List<Object?> get props => [id, name, rssi, connectable];
}

