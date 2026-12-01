import 'package:http/http.dart' as http;
import 'package:runmares/features/elevation/domain/elevation_info.dart';
import 'package:runmares/features/elevation/domain/elevation_repository.dart';
import 'package:runmares/features/elevation/external/datasources/open_elevation_datasource.dart';
import 'package:runmares/features/recording/domain/track_point.dart';

class OpenElevationService implements IElevationRepository {
  OpenElevationService([http.Client? httpClient])
      : _datasource = OpenElevationDatasource(httpClient);

  final OpenElevationDatasource _datasource;

  @override
  Future<ElevationInfo?> getElevationInfo(List<TrackPoint> points) {
    return _datasource.getElevationInfo(points);
  }
}
