import 'package:runmares/features/history/domain/activity_repository.dart';
import 'package:runmares/features/history/domain/recorded_activity.dart';

class SaveActivityUseCase {
  const SaveActivityUseCase(this._repository);

  final ActivityRepository _repository;

  Future<int> call(RecordedActivity activity) {
    return _repository.save(activity);
  }
}
