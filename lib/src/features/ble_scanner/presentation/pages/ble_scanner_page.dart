import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_texts.dart';
import '../bloc/ble_scan_cubit.dart';
import '../widgets/ble_device_tile.dart';

class BleScannerPage extends StatelessWidget {
  const BleScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTexts.bleScannerTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<BleScanCubit>().startScan(),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<BleScanCubit, BleScanState>(
          listener: (context, state) {
            final error = state.errorMessage;
            if (error != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error)),
              );
            }
          },
          builder: (context, state) {
            if (state.devices.isEmpty && !state.isScanning) {
              return _EmptyBleView(
                onTap: () => context.read<BleScanCubit>().startScan(),
              );
            }

            return Column(
              children: [
                if (state.isScanning)
                  const LinearProgressIndicator(minHeight: 4),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async =>
                        context.read<BleScanCubit>().startScan(),
                    child: ListView.builder(
                      itemCount: state.devices.length,
                      itemBuilder: (context, index) {
                        final device = state.devices[index];
                        return BleDeviceTile(device: device);
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<BleScanCubit, BleScanState>(
          builder: (context, state) {
            return ElevatedButton.icon(
              onPressed: state.isScanning
                  ? () => context.read<BleScanCubit>().stopScan()
                  : () => context.read<BleScanCubit>().startScan(),
              icon: Icon(state.isScanning
                  ? Icons.stop
                  : Icons.play_arrow),
              label: Text(
                state.isScanning
                    ? AppTexts.bleStopScan
                    : AppTexts.bleStartScan,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyBleView extends StatelessWidget {
  const _EmptyBleView({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bluetooth_searching, size: 64),
            const SizedBox(height: 16),
            Text(
              AppTexts.bleNoDevices,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onTap,
              child: const Text(AppTexts.bleStartScan),
            ),
          ],
        ),
      ),
    );
  }
}

