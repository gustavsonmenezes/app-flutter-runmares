import 'package:http/http.dart' as http;
import 'package:runmares/features/location_info/domain/location_address.dart';
import 'package:runmares/features/location_info/domain/location_repository.dart';
import 'package:runmares/features/location_info/external/datasources/nominatim_location_datasource.dart';

class NominatimGeocodingService implements ILocationRepository {
  NominatimGeocodingService([http.Client? httpClient])
      : _datasource = NominatimLocationDatasource(httpClient);

  final NominatimLocationDatasource _datasource;

  @override
  Future<LocationAddress?> getAddress({
    required double latitude,
    required double longitude,
  }) {
    return _datasource.getAddress(latitude: latitude, longitude: longitude);
  }
}
