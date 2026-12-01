import 'package:runmares/features/location_info/domain/location_address.dart';
import 'package:runmares/features/location_info/domain/location_repository.dart';

class GetLocationAddressUseCase {
  const GetLocationAddressUseCase(this._repository);

  final ILocationRepository _repository;

  Future<LocationAddress?> call({
    required double latitude,
    required double longitude,
  }) {
    return _repository.getAddress(latitude: latitude, longitude: longitude);
  }
}
