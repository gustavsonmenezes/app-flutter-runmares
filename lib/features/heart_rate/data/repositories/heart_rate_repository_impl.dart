import 'package:runmares/features/heart_rate/data/datasources/i_health_connect_datasource.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_repository.dart';
import 'package:runmares/features/heart_rate/external/datasources/health_connect_datasource.dart';

class HeartRateRepositoryImpl implements IHeartRateRepository {
  HeartRateRepositoryImpl([IHealthConnectDatasource? datasource])
      : _datasource = datasource ?? const HealthConnectDatasource();

  final IHealthConnectDatasource _datasource;

  @override
  Future<HeartRateInfo?> getHeartRateInfo({
    required DateTime startedAt,
    required Duration duration,
  }) {
    return _datasource.fetchHeartRateInfo(
      startedAt: startedAt,
      duration: duration,
    );
  }
}
