import 'package:flutter_test/flutter_test.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_repository.dart';
import 'package:runmares/features/heart_rate/domain/usecases/get_heart_rate_usecase.dart';

class FakeHeartRateRepository implements IHeartRateRepository {
  @override
  Future<HeartRateInfo?> getHeartRateInfo({
    required DateTime startedAt,
    required Duration duration,
  }) async {
    return const HeartRateInfo(
      avgBpm: 142,
      maxBpm: 165,
      minBpm: 120,
      bpmSamples: [120, 140, 142, 165],
    );
  }
}

void main() {
  group('GetHeartRateUseCase', () {
    test('returns heart rate info from repository', () async {
      final repository = FakeHeartRateRepository();
      final useCase = GetHeartRateUseCase(repository);

      final info = await useCase(
        startedAt: DateTime.now(),
        duration: const Duration(minutes: 30),
      );

      expect(info, isNotNull);
      expect(info!.avgBpm, 142);
      expect(info.maxBpm, 165);
      expect(info.bpmSamples, hasLength(4));
    });
  });
}
