import 'package:runmares/features/history/domain/activity_summary.dart';
import 'package:runmares/features/statistics/domain/period_statistics.dart';
import 'package:runmares/features/statistics/domain/statistics_calculator.dart';
import 'package:runmares/features/weekly_goal/domain/weekly_goal_info.dart';

class CalculateWeeklyGoalUseCase {
  const CalculateWeeklyGoalUseCase();

  WeeklyGoalInfo call({
    required List<ActivitySummary> activities,
    required double targetKm,
    required DateTime now,
  }) {
    final stats = StatisticsCalculator.calculate(
      activities: activities,
      period: StatisticsPeriod.week,
      now: now,
    );

    final currentKm = stats.totalDistanceMeters / 1000;
    return WeeklyGoalInfo(
      currentKm: currentKm,
      targetKm: targetKm,
    );
  }
}
