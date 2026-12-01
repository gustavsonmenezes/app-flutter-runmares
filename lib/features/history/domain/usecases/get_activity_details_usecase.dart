import 'package:runmares/features/history/domain/activity_details.dart';
import 'package:runmares/features/history/domain/activity_repository.dart';

class GetActivityDetailsUseCase {
  const GetActivityDetailsUseCase(this._repository);

  final ActivityRepository _repository;

  Future<ActivityDetails?> call(int id, {required String userId}) {
    return _repository.findDetails(id, userId: userId);
  }
}
