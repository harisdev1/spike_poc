import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:spike_poc/src/core/constants/app_errors.dart';
import 'package:spike_poc/src/core/usecases/base_use_case.dart';
import 'package:spike_poc/src/core/utils/permission_service.dart';

import '../../domain/entities/ble_device.dart';
import '../../domain/usecases/start_ble_scan_use_case.dart';
import '../../domain/usecases/stop_ble_scan_use_case.dart';
import '../../domain/usecases/watch_ble_devices_use_case.dart';
import '../../domain/usecases/watch_ble_status_use_case.dart';

part 'ble_scan_state.dart';

@injectable
class BleScanCubit extends Cubit<BleScanState> {
  BleScanCubit({
    required this.startBleScanUseCase,
    required this.stopBleScanUseCase,
    required this.watchBleDevicesUseCase,
    required this.watchBleStatusUseCase,
    required this.permissionService,
  }) : super(const BleScanState()) {
    _observeDevices();
    _observeStatus();
    Future.microtask(startScan);
  }

  final StartBleScanUseCase startBleScanUseCase;
  final StopBleScanUseCase stopBleScanUseCase;
  final WatchBleDevicesUseCase watchBleDevicesUseCase;
  final WatchBleStatusUseCase watchBleStatusUseCase;
  final PermissionService permissionService;

  StreamSubscription<List<BleDevice>>? _devicesSub;
  StreamSubscription<bool>? _statusSub;

  Future<void> startScan() async {
    emit(state.copyWith(errorMessage: null));
    final hasPermission = await permissionService.ensureBlePermissions();
    if (!hasPermission) {
      emit(
        state.copyWith(errorMessage: AppErrors.blePermissionDenied),
      );
      return;
    }
    
    final result = await startBleScanUseCase(const NoParams());
    result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
      (_) {
        // Success - scan started
      },
    );
  }

  Future<void> stopScan() async {
    final result = await stopBleScanUseCase(const NoParams());
    result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
      (_) {
        // Success - scan stopped
      },
    );
  }

  void _observeDevices() async {
    final devicesStream = await watchBleDevicesUseCase(const NoParams());
    _devicesSub = devicesStream.listen(
      (devices) => emit(
        state.copyWith(
          devices: devices,
          errorMessage: state.errorMessage,
        ),
      ),
      onError: (error) =>
          emit(state.copyWith(errorMessage: error.toString())),
    );
  }

  void _observeStatus() async {
    final statusStream = await watchBleStatusUseCase(const NoParams());
    _statusSub = statusStream.listen(
      (isScanning) => emit(state.copyWith(isScanning: isScanning)),
      onError: (error) =>
          emit(state.copyWith(errorMessage: error.toString())),
    );
  }

  @override
  Future<void> close() {
    _devicesSub?.cancel();
    _statusSub?.cancel();
    return super.close();
  }
}
