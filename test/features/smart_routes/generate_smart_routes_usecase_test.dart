import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:runmares/features/smart_routes/domain/smart_route.dart';
import 'package:runmares/features/smart_routes/domain/smart_route_repository.dart';
import 'package:runmares/features/smart_routes/domain/usecases/generate_smart_routes_usecase.dart';

class FakeSmartRouteRepository implements ISmartRouteRepository {
  @override
  Future<List<SmartRoute>> generateSmartRoutes({
    required double startLatitude,
    required double startLongitude,
    required double targetDistanceKm,
    bool isNightMode = false,
  }) async {
    return [
      SmartRoute(
        id: '1',
        title: 'Circuito Teste',
        distanceMeters: targetDistanceKm * 1000,
        safetyScore: 98,
        greeneryScore: 90,
        waypoints: const [LatLng(-23.55, -46.63), LatLng(-23.56, -46.64)],
        summaryLabel: 'Circuito Seguro',
        isNightOptimized: isNightMode,
      ),
    ];
  }
}

void main() {
  group('GenerateSmartRoutesUseCase', () {
    test('returns generated smart routes from repository', () async {
      final repository = FakeSmartRouteRepository();
      final useCase = GenerateSmartRoutesUseCase(repository);

      final routes = await useCase(
        startLatitude: -23.55,
        startLongitude: -46.63,
        targetDistanceKm: 5.0,
      );

      expect(routes, hasLength(1));
      expect(routes.first.title, 'Circuito Teste');
      expect(routes.first.safetyScore, 98);
      expect(routes.first.distanceKm, 5.0);
    });
  });
}
