import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';

abstract interface class IHealthConnectDatasource {
  Future<HeartRateInfo?> fetchHeartRateInfo({
    required DateTime startedAt,
    required Duration duration,
  });
}
