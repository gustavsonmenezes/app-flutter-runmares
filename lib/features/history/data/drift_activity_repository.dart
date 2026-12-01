import 'package:runmares/features/history/data/datasources/i_local_activity_datasource.dart';
import 'package:runmares/features/history/domain/activity_details.dart';
import 'package:runmares/features/history/domain/activity_repository.dart';
import 'package:runmares/features/history/domain/activity_summary.dart';
import 'package:runmares/features/history/domain/pending_activity.dart';
import 'package:runmares/features/history/domain/recorded_activity.dart';

class DriftActivityRepository implements ActivityRepository {
  const DriftActivityRepository(this._datasource);

  final ILocalActivityDatasource _datasource;

  @override
  Future<int> save(RecordedActivity activity) => _datasource.save(activity);

  @override
  Stream<List<ActivitySummary>> watchSummaries(String userId) =>
      _datasource.watchSummaries(userId);

  @override
  Future<ActivityDetails?> findDetails(int id, {required String userId}) =>
      _datasource.findDetails(id, userId: userId);

  @override
  Future<List<PendingActivity>> findPending(String userId) =>
      _datasource.findPending(userId);

  @override
  Future<void> markSynced(int id, DateTime syncedAt) =>
      _datasource.markSynced(id, syncedAt);
}
