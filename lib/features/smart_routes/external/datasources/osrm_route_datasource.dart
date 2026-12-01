import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:runmares/features/smart_routes/data/datasources/i_smart_route_datasource.dart';

class OsrmRouteDatasource implements ISmartRouteDatasource {
  OsrmRouteDatasource([http.Client? httpClient])
      : _client = httpClient ?? http.Client();

  final http.Client _client;

  @override
  Future<List<LatLng>> fetchLoopRoute({
    required double startLat,
    required double startLon,
    required double targetDistanceKm,
    required double angleDegrees,
  }) async {
    final radiusKm = targetDistanceKm / (2 * pi);
    final angleRad = angleDegrees * pi / 180;

    // Converte o raio aproximado em variação de latitude e longitude
    final deltaLat = (radiusKm / 111.0);
    final deltaLon = (radiusKm / (111.0 * cos(startLat * pi / 180)));

    final way1Lat = startLat + deltaLat * cos(angleRad);
    final way1Lon = startLon + deltaLon * sin(angleRad);

    final way2Lat = startLat + deltaLat * cos(angleRad + pi / 2);
    final way2Lon = startLon + deltaLon * sin(angleRad + pi / 2);

    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/foot/$startLon,$startLat;$way1Lon,$way1Lat;$way2Lon,$way2Lat;$startLon,$startLat?overview=full&geometries=geojson',
    );

    try {
      final response = await _client.get(
        url,
        headers: {'User-Agent': 'RunMares/1.0 (br.com.runmares.runmares)'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        return _fallbackSyntheticLoop(startLat, startLon, radiusKm, angleRad);
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = data['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) {
        return _fallbackSyntheticLoop(startLat, startLon, radiusKm, angleRad);
      }

      final geometry = routes.first['geometry'] as Map<String, dynamic>?;
      final coords = geometry?['coordinates'] as List<dynamic>?;
      if (coords == null || coords.isEmpty) {
        return _fallbackSyntheticLoop(startLat, startLon, radiusKm, angleRad);
      }

      final points = <LatLng>[];
      for (final item in coords) {
        final pair = item as List<dynamic>;
        final lon = (pair[0] as num).toDouble();
        final lat = (pair[1] as num).toDouble();
        points.add(LatLng(lat, lon));
      }

      return points;
    } catch (_) {
      return _fallbackSyntheticLoop(startLat, startLon, radiusKm, angleRad);
    }
  }

  List<LatLng> _fallbackSyntheticLoop(
    double startLat,
    double startLon,
    double radiusKm,
    double angleOffsetRad,
  ) {
    final points = <LatLng>[];
    const steps = 16;
    final deltaLat = radiusKm / 111.0;
    final deltaLon = radiusKm / (111.0 * cos(startLat * pi / 180));

    final centerLat = startLat + deltaLat * cos(angleOffsetRad);
    final centerLon = startLon + deltaLon * sin(angleOffsetRad);

    for (var i = 0; i <= steps; i++) {
      final t = (i / steps) * 2 * pi;
      final lat = centerLat + deltaLat * cos(t);
      final lon = centerLon + deltaLon * sin(t);
      points.add(LatLng(lat, lon));
    }
    return points;
  }
}
