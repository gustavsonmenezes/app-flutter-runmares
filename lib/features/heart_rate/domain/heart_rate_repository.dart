import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';

abstract interface class IHeartRateRepository {
  Future<HeartRateInfo?> getHeartRateInfo({
    required DateTime startedAt,
    required Duration duration,
  });
}
