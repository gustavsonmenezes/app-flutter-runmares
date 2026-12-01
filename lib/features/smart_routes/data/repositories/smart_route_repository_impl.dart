import 'package:runmares/features/smart_routes/data/datasources/i_smart_route_datasource.dart';
import 'package:runmares/features/smart_routes/domain/smart_route.dart';
import 'package:runmares/features/smart_routes/domain/smart_route_repository.dart';
import 'package:runmares/features/smart_routes/external/datasources/osrm_route_datasource.dart';

class SmartRouteRepositoryImpl implements ISmartRouteRepository {
  SmartRouteRepositoryImpl([ISmartRouteDatasource? datasource])
      : _datasource = datasource ?? OsrmRouteDatasource();

  final ISmartRouteDatasource _datasource;

  @override
  Future<List<SmartRoute>> generateSmartRoutes({
    required double startLatitude,
    required double startLongitude,
    required double targetDistanceKm,
    bool isNightMode = false,
  }) async {
    final routes = <SmartRoute>[];

    final angles = isNightMode ? [0.0, 90.0] : [45.0, 180.0];
    final titles = isNightMode
        ? ['Circuito Avenida Iluminada', 'Circuito Calçadão Monitorado']
        : ['Circuito Parque & Áreas Verdes', 'Circuito Residencial Seguro'];

    final safetyScores = isNightMode ? [96, 92] : [98, 94];
    final greeneryScores = isNightMode ? [60, 75] : [95, 85];

    for (var i = 0; i < angles.length; i++) {
      final waypoints = await _datasource.fetchLoopRoute(
        startLat: startLatitude,
        startLon: startLongitude,
        targetDistanceKm: targetDistanceKm,
        angleDegrees: angles[i],
      );

      routes.add(
        SmartRoute(
          id: 'route_${i + 1}',
          title: titles[i],
          distanceMeters: targetDistanceKm * 1000,
          safetyScore: safetyScores[i],
          greeneryScore: greeneryScores[i],
          waypoints: waypoints,
          summaryLabel: isNightMode
              ? 'Iluminação LED Alta · Baixo Risco'
              : 'Sombra Abundante · Via de Pedestre',
          isNightOptimized: isNightMode,
        ),
      );
    }

    return routes;
  }
}
