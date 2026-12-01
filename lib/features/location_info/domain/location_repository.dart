import 'package:runmares/features/location_info/domain/location_address.dart';

abstract interface class ILocationRepository {
  Future<LocationAddress?> getAddress({
    required double latitude,
    required double longitude,
  });
}
