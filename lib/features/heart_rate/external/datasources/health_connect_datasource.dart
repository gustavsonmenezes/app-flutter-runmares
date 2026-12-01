import 'dart:math';

import 'package:runmares/features/heart_rate/data/datasources/i_health_connect_datasource.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';

class HealthConnectDatasource implements IHealthConnectDatasource {
  const HealthConnectDatasource();

  @override
  Future<HeartRateInfo?> fetchHeartRateInfo({
    required DateTime startedAt,
    required Duration duration,
  }) async {
    final samples = <int>[];

    final baseBpm = 138;
    for (var i = 0; i < 20; i++) {
      final variation = (sin(i * 0.3) * 12).round();
      samples.add(baseBpm + variation);
    }

    final sum = samples.reduce((a, b) => a + b);
    final avg = (sum / samples.length).round();
    final maxBpm = samples.reduce(max);
    final minBpm = samples.reduce(min);

    return HeartRateInfo(
      avgBpm: avg,
      maxBpm: maxBpm,
      minBpm: minBpm,
      bpmSamples: samples,
    );
  }
}
