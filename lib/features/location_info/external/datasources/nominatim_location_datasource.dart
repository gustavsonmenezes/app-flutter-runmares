import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:runmares/features/location_info/domain/location_address.dart';

class NominatimLocationDatasource {
  NominatimLocationDatasource([http.Client? httpClient])
      : _client = httpClient ?? http.Client();

  final http.Client _client;
  final Map<String, LocationAddress> _cache = {};

  Future<LocationAddress?> getAddress({
    required double latitude,
    required double longitude,
  }) async {
    final cacheKey =
        '${latitude.toStringAsFixed(3)},${longitude.toStringAsFixed(3)}';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$latitude&lon=$longitude',
    );

    try {
      final response = await _client.get(
        url,
        headers: {'User-Agent': 'RunMares/1.0 (br.com.runmares.runmares)'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final addressData = data['address'] as Map<String, dynamic>?;

      final neighborhood = addressData?['suburb'] ??
          addressData?['neighbourhood'] ??
          addressData?['quarter'] ??
          addressData?['park'] ??
          addressData?['residential'];

      final city = addressData?['city'] ??
          addressData?['town'] ??
          addressData?['village'] ??
          addressData?['municipality'];

      final state = addressData?['state'];
      final displayName = data['display_name'] as String?;

      final address = LocationAddress(
        neighborhood: neighborhood?.toString(),
        city: city?.toString(),
        state: state?.toString(),
        displayName: displayName,
      );

      _cache[cacheKey] = address;
      return address;
    } catch (_) {
      return null;
    }
  }
}
