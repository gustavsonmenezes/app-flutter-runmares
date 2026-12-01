import 'package:flutter_test/flutter_test.dart';
import 'package:runmares/features/history/domain/activity_summary.dart';
import 'package:runmares/features/recording/domain/activity_type.dart';
import 'package:runmares/features/weekly_goal/domain/usecases/calculate_weekly_goal_usecase.dart';

void main() {
  group('CalculateWeeklyGoalUseCase', () {
    test('calculates correct progress percentage and remaining km for current week', () {
      final now = DateTime(2026, 10, 14); // Quarta-feira
      final activities = [
        ActivitySummary(
          id: 1,
          type: ActivityType.running,
          startedAt: DateTime(2026, 10, 12, 8), // Segunda-feira
          duration: const Duration(minutes: 30),
          distanceMeters: 5000,
          isSynced: true,
        ),
        ActivitySummary(
          id: 2,
          type: ActivityType.running,
          startedAt: DateTime(2026, 10, 13, 8), // Terça-feira
          duration: const Duration(minutes: 40),
          distanceMeters: 7000,
          isSynced: true,
        ),
        ActivitySummary(
          id: 3,
          type: ActivityType.running,
          startedAt: DateTime(2026, 10, 1, 8), // Mês passado
          duration: const Duration(minutes: 50),
          distanceMeters: 10000,
          isSynced: true,
        ),
      ];

      const useCase = CalculateWeeklyGoalUseCase();
      final goalInfo = useCase(
        activities: activities,
        targetKm: 20.0,
        now: now,
      );

      expect(goalInfo.currentKm, 12.0); // 5km + 7km = 12km
      expect(goalInfo.targetKm, 20.0);
      expect(goalInfo.progressPercentage, 0.6); // 12 / 20 = 60%
      expect(goalInfo.remainingKm, 8.0); // 20 - 12 = 8km
      expect(goalInfo.isGoalReached, isFalse);
    });

    test('detects when weekly goal is reached or exceeded', () {
      final now = DateTime(2026, 10, 14);
      final activities = [
        ActivitySummary(
          id: 1,
          type: ActivityType.running,
          startedAt: DateTime(2026, 10, 12, 8),
          duration: const Duration(hours: 2),
          distanceMeters: 25000,
          isSynced: true,
        ),
      ];

      const useCase = CalculateWeeklyGoalUseCase();
      final goalInfo = useCase(
        activities: activities,
        targetKm: 20.0,
        now: now,
      );

      expect(goalInfo.currentKm, 25.0);
      expect(goalInfo.progressPercentage, 1.0); // Clamped at 100%
      expect(goalInfo.remainingKm, 0.0);
      expect(goalInfo.isGoalReached, isTrue);
    });
  });
}
