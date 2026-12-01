import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_repository.dart';

class GetHeartRateUseCase {
  const GetHeartRateUseCase(this._repository);

  final IHeartRateRepository _repository;

  Future<HeartRateInfo?> call({
    required DateTime startedAt,
    required Duration duration,
  }) {
    return _repository.getHeartRateInfo(
      startedAt: startedAt,
      duration: duration,
    );
  }
}
