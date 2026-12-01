import 'package:latlong2/latlong.dart';

abstract interface class ISmartRouteDatasource {
  Future<List<LatLng>> fetchLoopRoute({
    required double startLat,
    required double startLon,
    required double targetDistanceKm,
    required double angleDegrees,
  });
}
