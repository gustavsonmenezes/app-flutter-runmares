import 'package:runmares/features/elevation/domain/elevation_info.dart';
import 'package:runmares/features/recording/domain/track_point.dart';

abstract interface class IElevationRepository {
  Future<ElevationInfo?> getElevationInfo(List<TrackPoint> points);
}
