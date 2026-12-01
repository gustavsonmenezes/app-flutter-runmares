import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:runmares/features/location_info/data/nominatim_geocoding_service.dart';

void main() {
  group('NominatimGeocodingService', () {
    test('parses reverse geocoding address correctly', () async {
      final mockClient = MockClient((request) async {
        final responseData = {
          'display_name': 'Parque Ibirapuera, São Paulo, Brasil',
          'address': {
            'park': 'Parque Ibirapuera',
            'city': 'São Paulo',
            'state': 'São Paulo',
          },
        };
        return http.Response(jsonEncode(responseData), 200);
      });

      final service = NominatimGeocodingService(mockClient);
      final address = await service.getAddress(
        latitude: -23.587,
        longitude: -46.657,
      );

      expect(address, isNotNull);
      expect(address!.shortLocationLabel, 'Parque Ibirapuera, São Paulo');
    });

    test('returns null on server error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final service = NominatimGeocodingService(mockClient);
      final address = await service.getAddress(
        latitude: -23.587,
        longitude: -46.657,
      );

      expect(address, isNull);
    });
  });
}
