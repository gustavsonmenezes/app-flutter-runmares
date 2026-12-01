import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:runmares/app/theme/app_colors.dart';
import 'package:runmares/features/settings/presentation/providers/settings_providers.dart';
import 'package:runmares/features/weekly_goal/domain/weekly_goal_info.dart';

class WeeklyGoalRingCard extends ConsumerWidget {
  const WeeklyGoalRingCard({required this.info, super.key});

  final WeeklyGoalInfo info;

  void _showEditGoalBottomSheet(BuildContext context, WidgetRef ref) {
    final controller = ref.read(settingsProvider.notifier);

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        var tempGoal = info.targetKm;
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ajustar Meta Semanal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(bottomSheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.remove_rounded),
                        onPressed: tempGoal > 5.0
                            ? () => setState(
                                () => tempGoal = (tempGoal - 5).clamp(5.0, 100.0),
                              )
                            : null,
                      ),
                      const SizedBox(width: 20),
                      Text(
                        '${tempGoal.round()} km',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 20),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.add_rounded),
                        onPressed: tempGoal < 100.0
                            ? () => setState(
                                () => tempGoal = (tempGoal + 5).clamp(5.0, 100.0),
                              )
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: tempGoal,
                    min: 5.0,
                    max: 100.0,
                    divisions: 19,
                    activeColor: AppColors.primary,
                    label: '${tempGoal.round()} km',
                    onChanged: (val) => setState(() => tempGoal = val),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      controller.selectWeeklyGoalKm(tempGoal);
                      Navigator.of(bottomSheetContext).pop();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Salvar Nova Meta',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final percentage = (info.progressPercentage * 100).round();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showEditGoalBottomSheet(context, ref),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: info.progressPercentage,
                        strokeWidth: 9,
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.15,
                        ),
                        color: AppColors.primary,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$percentage%',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.flag_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'META SEMANAL',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: info.currentKm.toStringAsFixed(1),
                            style: const TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(
                            text: ' / ${info.targetKm.toStringAsFixed(0)} km',
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info.isGoalReached
                          ? '🎉 Parabéns! Meta semanal concluída!'
                          : 'Faltam ${info.remainingKm.toStringAsFixed(1)} km para atingir a meta',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
