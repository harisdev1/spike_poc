part of 'ble_scan_cubit.dart';

class BleScanState extends Equatable {
  const BleScanState({
    this.devices = const [],
    this.isScanning = false,
    this.errorMessage,
  });

  final List<BleDevice> devices;
  final bool isScanning;
  final String? errorMessage;

  BleScanState copyWith({
    List<BleDevice>? devices,
    bool? isScanning,
    String? errorMessage,
  }) {
    return BleScanState(
      devices: devices ?? this.devices,
      isScanning: isScanning ?? this.isScanning,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [devices, isScanning, errorMessage];
}

