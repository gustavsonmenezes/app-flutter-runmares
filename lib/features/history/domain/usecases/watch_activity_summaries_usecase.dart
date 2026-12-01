import 'package:runmares/features/history/domain/activity_repository.dart';
import 'package:runmares/features/history/domain/activity_summary.dart';

class WatchActivitySummariesUseCase {
  const WatchActivitySummariesUseCase(this._repository);

  final ActivityRepository _repository;

  Stream<List<ActivitySummary>> call(String userId) {
    return _repository.watchSummaries(userId);
  }
}
