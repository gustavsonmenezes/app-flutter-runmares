import 'package:runmares/features/elevation/domain/elevation_info.dart';
import 'package:runmares/features/elevation/domain/elevation_repository.dart';
import 'package:runmares/features/recording/domain/track_point.dart';

class GetElevationInfoUseCase {
  const GetElevationInfoUseCase(this._repository);

  final IElevationRepository _repository;

  Future<ElevationInfo?> call(List<TrackPoint> points) {
    return _repository.getElevationInfo(points);
  }
}
