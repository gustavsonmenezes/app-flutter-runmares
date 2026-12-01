import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:runmares/app/router/app_routes.dart';
import 'package:runmares/app/theme/app_colors.dart';
import 'package:runmares/core/constants/app_spacing.dart';
import 'package:runmares/core/formatters/distance_unit.dart';
import 'package:runmares/core/formatters/metric_formatters.dart';
import 'package:runmares/features/auth/presentation/providers/current_user_provider.dart';
import 'package:runmares/features/history/data/activity_repository_provider.dart';
import 'package:runmares/features/history/domain/activity_summary.dart';
import 'package:runmares/features/history/presentation/providers/history_providers.dart';
import 'package:runmares/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:runmares/features/recording/data/recording_draft_repository_provider.dart';
import 'package:runmares/features/recording/domain/recording_draft.dart';
import 'package:runmares/features/recording/domain/recording_status.dart';
import 'package:runmares/features/recording/presentation/controllers/recording_controller.dart';
import 'package:runmares/features/recording/presentation/extensions/activity_type_presentation.dart';
import 'package:runmares/features/settings/presentation/providers/settings_providers.dart';
import 'package:runmares/features/statistics/domain/period_statistics.dart';
import 'package:runmares/features/statistics/domain/statistics_calculator.dart';
import 'package:runmares/features/statistics/presentation/providers/statistics_clock_provider.dart';
import 'package:runmares/features/statistics/presentation/widgets/statistics_view.dart';
import 'package:runmares/features/sync/presentation/providers/sync_providers.dart';
import 'package:runmares/features/weekly_goal/domain/usecases/calculate_weekly_goal_usecase.dart';
import 'package:runmares/features/weekly_goal/presenter/widgets/weekly_goal_ring_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerRecovery());
  }

  bool get _isRecordingIdle =>
      ref.read(recordingControllerProvider).status == RecordingStatus.idle;

  Future<void> _offerRecovery() async {
    final user = ref.read(currentUserProvider);
    if (!mounted || user == null || !_isRecordingIdle) return;

    final drafts = ref.read(recordingDraftRepositoryProvider);
    final activities = ref.read(activityRepositoryProvider);
    final sync = ref.read(activitySyncServiceProvider);
    final unit = ref.read(distanceUnitProvider);
    final messenger = ScaffoldMessenger.of(context);

    final draft = await drafts.find(user.uid);
    if (draft == null || !mounted || !_isRecordingIdle) return;

    if (!draft.hasPoints) {
      await drafts.discard(user.uid);
      return;
    }

    final shouldSave = await _askToSave(draft, unit);
    if (shouldSave != true) {
      await drafts.discard(user.uid);
      return;
    }

    try {
      await activities.save(draft.toRecordedActivity());
      await drafts.discard(user.uid);
      unawaited(sync.syncPending(user.uid));
      messenger.showSnackBar(
        const SnackBar(content: Text('Atividade recuperada e salva.')),
      );
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar a atividade interrompida.'),
        ),
      );
    }
  }

  Future<bool?> _askToSave(RecordingDraft draft, DistanceUnit unit) {
    final distance = MetricFormatters.distance(draft.distanceMeters, unit);

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Atividade interrompida'),
        content: Text(
          '${draft.type.label} de ${MetricFormatters.dateTime(draft.startedAt)}'
          ' · $distance ${unit.label}\n\n'
          'Ela não foi finalizada. Deseja salvar o que foi registrado?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Descartar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(currentUserProvider)?.email;
    final activities = ref.watch(activitySummariesProvider);
    final now = ref.watch(statisticsClockProvider)();
    final unit = ref.watch(distanceUnitProvider);
    final weeklyGoalKm = ref.watch(weeklyGoalKmProvider);
    final textTheme = Theme.of(context).textTheme;
    final name = email?.split('@').first;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.directions_run, color: AppColors.primary),
            SizedBox(width: 8),
            Text('RunMares', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name == null || name.isEmpty ? 'Olá!' : 'Olá, $name',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pronto para o treino de hoje?',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.itemGap * 1.5),
            _StartActivityHeroCard(
              onTap: () => context.push(AppRoutes.recording),
            ),
            const SizedBox(height: 12),
            _SmartRouteHeroCard(
              onTap: () => context.push('/smart_routes'),
            ),
            const SizedBox(height: AppSpacing.screenPadding),
            ...activities.when<List<Widget>>(
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (error, stackTrace) => const [
                Text(
                  'Não foi possível carregar as atividades.',
                  textAlign: TextAlign.center,
                ),
              ],
              data: (items) {
                final weeklyGoalInfo = const CalculateWeeklyGoalUseCase()(
                  activities: items,
                  targetKm: weeklyGoalKm,
                  now: now,
                );

                return [
                  WeeklyGoalRingCard(info: weeklyGoalInfo),
                  const SizedBox(height: AppSpacing.screenPadding),
                  Text(
                    'Esta semana',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.itemGap),
                  StatisticsView(
                    statistics: StatisticsCalculator.calculate(
                      activities: items,
                      period: StatisticsPeriod.week,
                      now: now,
                    ),
                    unit: unit,
                  ),
                  const SizedBox(height: AppSpacing.screenPadding),
                  _RecentActivities(items: items, unit: unit),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StartActivityHeroCard extends StatelessWidget {
  const _StartActivityHeroCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryStrong],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Iniciar atividade',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Gravar corrida, caminhada ou treino',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmartRouteHeroCard extends StatelessWidget {
  const _SmartRouteHeroCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gerar Rota Inteligente & Segura',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Circuito circular com nota de segurança',
                        style: TextStyle(
                          color: AppColors.textSecondaryDark,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentActivities extends StatelessWidget {
  const _RecentActivities({required this.items, required this.unit});

  final List<ActivitySummary> items;
  final DistanceUnit unit;

  static const int _visibleCount = 3;

  @override
  Widget build(BuildContext context) {
    final recent = items.take(_visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Últimas atividades',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (items.isNotEmpty)
              TextButton(
                onPressed: () => context.go(AppRoutes.history),
                child: const Text('Ver histórico'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.itemGap),
        if (recent.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Você ainda não registrou nenhuma atividade.',
              textAlign: TextAlign.center,
            ),
          )
        else ...[
          for (final summary in recent)
            ActivityListTile(
              summary: summary,
              unit: unit,
              onTap: () => context.push(
                AppRoutes.activityDetails(summary.id.toString()),
              ),
            ),
        ],
      ],
    );
  }
}
