import 'package:runmares/features/smart_routes/domain/smart_route.dart';

abstract interface class ISmartRouteRepository {
  Future<List<SmartRoute>> generateSmartRoutes({
    required double startLatitude,
    required double startLongitude,
    required double targetDistanceKm,
    bool isNightMode = false,
  });
}
