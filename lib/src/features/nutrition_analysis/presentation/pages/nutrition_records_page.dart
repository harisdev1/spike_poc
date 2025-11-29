import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spike_poc/src/features/ble_scanner/presentation/bloc/ble_scan_cubit.dart';
import 'package:spike_poc/src/features/ble_scanner/presentation/pages/ble_scanner_page.dart';
import 'package:spike_poc/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:spike_poc/src/features/auth/presentation/bloc/auth_event.dart';
import 'dart:ui';

import '../../../../core/constants/app_errors.dart';
import '../../../../core/constants/app_texts.dart';
import '../../../../di/injection.dart';
import '../../domain/entities/nutrition_record.dart';
import '../bloc/records/nutrition_records_cubit.dart';
import '../bloc/upload/nutrition_upload_cubit.dart';
import '../widgets/nutrition_record_card.dart';
import 'analyze_food_page.dart';

class NutritionRecordsPage extends StatefulWidget {
  const NutritionRecordsPage({super.key});

  @override
  State<NutritionRecordsPage> createState() => _NutritionRecordsPageState();
}

class _NutritionRecordsPageState extends State<NutritionRecordsPage> {
  @override
  void initState() {
    super.initState();
    // Automatically fetch records when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NutritionRecordsCubit>().fetchRecords();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors:
                      isDark
                          ? [
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.1),
                          ]
                          : [
                            Colors.white.withOpacity(0.7),
                            Colors.white.withOpacity(0.4),
                          ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color:
                        isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          AppTexts.recordsTitle,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        actions: [
          // _glassIconButton(
          //   context: context,
          //   isDark: isDark,
          //   icon: Icons.bluetooth_searching,
          //   tooltip: AppTexts.openBleScanner,
          //   onPressed: _openBleScanner,
          // ),
          const SizedBox(width: 8),
          _glassIconButton(
            context: context,
            isDark: isDark,
            icon: Icons.refresh_rounded,
            tooltip: AppTexts.retry,
            onPressed:
                () => context.read<NutritionRecordsCubit>().fetchRecords(),
          ),
          const SizedBox(width: 8),
          _glassIconButton(
            context: context,
            isDark: isDark,
            icon: Icons.logout_rounded,
            tooltip: AppTexts.logout,
            onPressed: _handleLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          // gradient: LinearGradient(
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          //   colors:
          //       isDark
          //           ? [
          //             const Color(0xFF0A0E27),
          //             const Color(0xFF1A1F3A),
          //             const Color(0xFF0A0E27),
          //           ]
          //           : [
          //             const Color(0xFFE8F5FF),
          //             const Color(0xFFF0F8FF),
          //             const Color(0xFFE0F0FF),
          //           ],
          // ),
        ),
        child: SafeArea(
          child: BlocBuilder<NutritionRecordsCubit, NutritionRecordsState>(
            builder: (context, state) {
              switch (state.status) {
                case RecordsStatus.loading:
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors:
                              isDark
                                  ? [
                                    Colors.white.withOpacity(0.1),
                                    Colors.white.withOpacity(0.05),
                                  ]
                                  : [
                                    Colors.white.withOpacity(0.6),
                                    Colors.white.withOpacity(0.3),
                                  ],
                        ),
                        border: Border.all(
                          color:
                              isDark
                                  ? Colors.white.withOpacity(0.2)
                                  : Colors.white.withOpacity(0.4),
                        ),
                      ),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? Colors.white : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                case RecordsStatus.failure:
                  return _ErrorView(
                    message: state.errorMessage ?? AppErrors.recordsLoadFailed,
                    onRetry:
                        () =>
                            context
                                .read<NutritionRecordsCubit>()
                                .fetchRecords(),
                    isDark: isDark,
                  );
                case RecordsStatus.success:
                  if (state.records.isEmpty) {
                    return _EmptyState(isDark: isDark);
                  }
                  return RefreshIndicator(
                    onRefresh:
                        () =>
                            context
                                .read<NutritionRecordsCubit>()
                                .fetchRecords(),
                    backgroundColor:
                        isDark ? const Color(0xFF1A1F3A) : Colors.white,
                    color: isDark ? Colors.white : theme.colorScheme.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.records.length,
                      itemBuilder: (context, index) {
                        final record = state.records[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: NutritionRecordCard(record: record),
                        );
                      },
                    ),
                  );
                case RecordsStatus.initial:
                  // Show loading while initial fetch is happening
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors:
                              isDark
                                  ? [
                                    Colors.white.withOpacity(0.1),
                                    Colors.white.withOpacity(0.05),
                                  ]
                                  : [
                                    Colors.white.withOpacity(0.6),
                                    Colors.white.withOpacity(0.3),
                                  ],
                        ),
                        border: Border.all(
                          color:
                              isDark
                                  ? Colors.white.withOpacity(0.2)
                                  : Colors.white.withOpacity(0.4),
                        ),
                      ),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? Colors.white : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
              }
            },
          ),
        ),
      ),
      floatingActionButton: _floatingButton(isDark, theme),
    );
  }

  Widget _floatingButton(bool isDark, ThemeData theme) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDark
                  ? [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ]
                  : [
                    Colors.white.withOpacity(0.3),
                    Colors.white.withOpacity(0.15),
                  ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(isDark ? 0.2 : 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color:
                isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: FloatingActionButton.extended(
            onPressed: _openAnalyzePage,
            backgroundColor: Colors.transparent,
            elevation: 0,
            icon: const Icon(
              Icons.add_a_photo_rounded,
              color: Colors.greenAccent,
            ),
            label: Text(
              AppTexts.analyzeButton,
              style: TextStyle(
                color: isDark ? Colors.greenAccent : Colors.green.shade900,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassIconButton({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required VoidCallback onPressed,
    String? tooltip,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors:
              isDark
                  ? [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ]
                  : [
                    Colors.white.withOpacity(0.5),
                    Colors.white.withOpacity(0.2),
                  ],
        ),
        border: Border.all(
          color:
              isDark
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.4),
        ),
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: isDark ? Colors.white : Colors.black87),
        onPressed: onPressed,
      ),
    );
  }

  Future<void> _openAnalyzePage() async {
    final record = await Navigator.of(context).push(
      MaterialPageRoute<NutritionRecord?>(
        builder:
            (_) => BlocProvider(
              create: (_) => sl<NutritionUploadCubit>(),
              child: const AnalyzeFoodPage(),
            ),
      ),
    );

    if (!mounted || record == null) return;
    if (!context.mounted) return;
    await context.read<NutritionRecordsCubit>().fetchRecords();
    if (!mounted) return;
    _showResultDialog(record);
  }

  Future<void> _showResultDialog(NutritionRecord record) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors:
                      isDark
                          ? [
                            const Color(0xFF1A1F3A).withOpacity(0.95),
                            const Color(0xFF0A0E27).withOpacity(0.95),
                          ]
                          : [
                            Colors.white.withOpacity(0.95),
                            Colors.white.withOpacity(0.85),
                          ],
                ),
                border: Border.all(
                  color:
                      isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                theme.colorScheme.primary.withOpacity(0.3),
                                theme.colorScheme.primary.withOpacity(0.1),
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            record.dishNameTranslated ??
                                record.dishName ??
                                'Analysis result',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color:
                            isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.black.withOpacity(0.03),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Status: ${record.status.name}',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (record.dishDescription != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        record.dishDescription!,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                    if (record.nutriScore != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber.withOpacity(0.2),
                              Colors.amber.withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber),
                            const SizedBox(width: 8),
                            Text(
                              'Nutri-Score: ${record.nutriScore}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (record.nutritionalFields.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Key nutrients (per 100g/ml):',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...record.nutritionalFields.entries
                          .take(4)
                          .map(
                            (entry) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      color:
                                          isDark
                                              ? Colors.white70
                                              : Colors.black54,
                                    ),
                                  ),
                                  Text(
                                    '${entry.value}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          isDark
                                              ? Colors.white
                                              : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                    if (record.failureReason != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.red.withOpacity(0.1),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Failure reason: ${record.failureReason}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary
                              .withOpacity(0.1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openBleScanner() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider(
              create: (_) => sl<BleScanCubit>(),
              child: const BleScannerPage(),
            ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Logout'),
              ),
            ],
          ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.isDark,
  });

  final String message;
  final VoidCallback onRetry;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors:
                  isDark
                      ? [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.02),
                      ]
                      : [
                        Colors.white.withOpacity(0.7),
                        Colors.white.withOpacity(0.4),
                      ],
            ),
            border: Border.all(
              color:
                  isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withOpacity(0.1),
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  AppTexts.retry,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors:
                  isDark
                      ? [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.02),
                      ]
                      : [
                        Colors.white.withOpacity(0.7),
                        Colors.white.withOpacity(0.4),
                      ],
            ),
            border: Border.all(
              color:
                  isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors:
                        isDark
                            ? [
                              Colors.white.withOpacity(0.1),
                              Colors.white.withOpacity(0.05),
                            ]
                            : [
                              Colors.white.withOpacity(0.6),
                              Colors.white.withOpacity(0.3),
                            ],
                  ),
                ),
                child: Icon(
                  Icons.no_food_rounded,
                  size: 64,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppTexts.emptyRecordsTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Start by analyzing your first meal',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
