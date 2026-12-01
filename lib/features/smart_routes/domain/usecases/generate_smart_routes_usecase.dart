import 'package:runmares/features/smart_routes/domain/smart_route.dart';
import 'package:runmares/features/smart_routes/domain/smart_route_repository.dart';

class GenerateSmartRoutesUseCase {
  const GenerateSmartRoutesUseCase(this._repository);

  final ISmartRouteRepository _repository;

  Future<List<SmartRoute>> call({
    required double startLatitude,
    required double startLongitude,
    required double targetDistanceKm,
    bool isNightMode = false,
  }) {
    return _repository.generateSmartRoutes(
      startLatitude: startLatitude,
      startLongitude: startLongitude,
      targetDistanceKm: targetDistanceKm,
      isNightMode: isNightMode,
    );
  }
}
