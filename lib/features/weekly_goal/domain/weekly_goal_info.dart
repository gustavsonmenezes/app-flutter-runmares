class WeeklyGoalInfo {
  const WeeklyGoalInfo({
    required this.currentKm,
    required this.targetKm,
  });

  final double currentKm;
  final double targetKm;

  double get progressPercentage =>
      targetKm <= 0 ? 0.0 : (currentKm / targetKm).clamp(0.0, 1.0);

  double get remainingKm =>
      (targetKm - currentKm) > 0 ? (targetKm - currentKm) : 0.0;

  bool get isGoalReached => currentKm >= targetKm;
}
