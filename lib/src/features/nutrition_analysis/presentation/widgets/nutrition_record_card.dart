import 'package:flutter/material.dart';
import 'dart:ui';

import '../../../../core/constants/app_texts.dart';
import '../../domain/entities/nutrition_record.dart';
import '../../domain/enums/nutrition_record_status.dart';

class NutritionRecordCard extends StatelessWidget {
  const NutritionRecordCard({required this.record, super.key});

  final NutritionRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = _statusColor(record.status, theme);
    final fallbackId =
        record.recordId.length >= 6
            ? record.recordId.substring(0, 6)
            : record.recordId;
    final title =
        record.dishNameTranslated ?? record.dishName ?? 'Record $fallbackId';

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(isDark ? 0.05 : 0.15),
                Colors.white.withOpacity(isDark ? 0.02 : 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(isDark ? 0.1 : 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _GlassStatusChip(
                    label: record.status.name.toUpperCase(),
                    color: backgroundColor,
                  ),
                ],
              ),
              if (record.dishDescriptionTranslated != null ||
                  record.dishDescription != null) ...[
                const SizedBox(height: 12),
                Text(
                  record.dishDescriptionTranslated ?? record.dishDescription!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
              if (record.nutriScore != null) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _GlassChip(
                      label: 'Nutri-Score ${record.nutriScore}',
                      icon: Icons.star_rounded,
                      color: Colors.amber,
                    ),
                    if (record.servingSize != null && record.unit != null)
                      _GlassChip(
                        label:
                            '${record.servingSize?.toStringAsFixed(0)} ${record.unit}',
                        icon: Icons.dining_rounded,
                        color: Colors.blueAccent,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              _NutrientRow(nutritionalFields: record.nutritionalFields),
              if (record.isFailed && record.failureReason != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.red.withOpacity(0.1),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          record.failureReason!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (record.ingredients.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  '${AppTexts.ingredientLabel} (${record.ingredients.length})',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      record.ingredients
                          .take(4)
                          .map(
                            (ingredient) => _GlassChip(
                              label:
                                  ingredient.nameTranslated ?? ingredient.name,
                              icon: Icons.eco_rounded,
                              color: Colors.greenAccent,
                            ),
                          )
                          .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(NutritionRecordStatus status, ThemeData theme) {
    switch (status) {
      case NutritionRecordStatus.completed:
        return Colors.greenAccent;
      case NutritionRecordStatus.failed:
        return Colors.redAccent;
      case NutritionRecordStatus.processing:
        return Colors.orangeAccent;
      case NutritionRecordStatus.pending:
      default:
        return Colors.blueAccent;
    }
  }
}

// Glass Chip for status or nutrient tags
class _GlassChip extends StatelessWidget {
  const _GlassChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          child: Wrap(
            // mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassStatusChip extends StatelessWidget {
  const _GlassStatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _GlassChip(label: label, icon: Icons.circle, color: color);
  }
}

// Nutrient Row
class _NutrientRow extends StatelessWidget {
  const _NutrientRow({required this.nutritionalFields});

  final Map<String, num> nutritionalFields;

  @override
  Widget build(BuildContext context) {
    if (nutritionalFields.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withOpacity(0.05),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.info_outline, size: 20, color: Colors.white54),
            SizedBox(width: 8),
            Text(
              'No nutritional data',
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          nutritionalFields.entries.map((e) {
            return _GlassChip(
              label: '${e.key}: ${e.value}',
              icon: Icons.fitness_center,
              color: Colors.tealAccent,
            );
          }).toList(),
    );
  }
}
