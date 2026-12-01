import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:runmares/features/smart_routes/external/datasources/osrm_route_datasource.dart';

void main() {
  group('OsrmRouteDatasource', () {
    test('parses OSRM route geometry correctly', () async {
      final mockClient = MockClient((request) async {
        final responseData = {
          'routes': [
            {
              'geometry': {
                'coordinates': [
                  [-46.657, -23.587],
                  [-46.658, -23.588],
                  [-46.659, -23.589],
                ],
              },
            },
          ],
        };
        return http.Response(jsonEncode(responseData), 200);
      });

      final datasource = OsrmRouteDatasource(mockClient);
      final points = await datasource.fetchLoopRoute(
        startLat: -23.587,
        startLon: -46.657,
        targetDistanceKm: 5.0,
        angleDegrees: 45.0,
      );

      expect(points, hasLength(3));
      expect(points.first.latitude, -23.587);
      expect(points.first.longitude, -46.657);
    });

    test('falls back to synthetic loop on server error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final datasource = OsrmRouteDatasource(mockClient);
      final points = await datasource.fetchLoopRoute(
        startLat: -23.587,
        startLon: -46.657,
        targetDistanceKm: 5.0,
        angleDegrees: 45.0,
      );

      expect(points.length, greaterThan(10));
    });
  });
}
