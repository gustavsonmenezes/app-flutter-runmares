import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:runmares/features/elevation/data/open_elevation_service.dart';
import 'package:runmares/features/recording/domain/track_point.dart';

void main() {
  group('OpenElevationService', () {
    test('calculates elevation gain correctly from API response', () async {
      final mockClient = MockClient((request) async {
        final responseData = {
          'results': [
            {'latitude': -23.55, 'longitude': -46.63, 'elevation': 750.0},
            {'latitude': -23.551, 'longitude': -46.631, 'elevation': 765.0},
            {'latitude': -23.552, 'longitude': -46.632, 'elevation': 760.0},
            {'latitude': -23.553, 'longitude': -46.633, 'elevation': 780.0},
          ],
        };
        return http.Response(jsonEncode(responseData), 200);
      });

      final service = OpenElevationService(mockClient);
      final points = [
        TrackPoint(
          latitude: -23.55,
          longitude: -46.63,
          accuracyMeters: 5,
          timestamp: DateTime.now(),
        ),
        TrackPoint(
          latitude: -23.551,
          longitude: -46.631,
          accuracyMeters: 5,
          timestamp: DateTime.now(),
        ),
        TrackPoint(
          latitude: -23.552,
          longitude: -46.632,
          accuracyMeters: 5,
          timestamp: DateTime.now(),
        ),
        TrackPoint(
          latitude: -23.553,
          longitude: -46.633,
          accuracyMeters: 5,
          timestamp: DateTime.now(),
        ),
      ];

      final info = await service.getElevationInfo(points);

      expect(info, isNotNull);
      expect(info!.elevationGainMeters, 35.0); // +15m + +20m = 35m
      expect(info.maxElevationMeters, 780.0);
      expect(info.minElevationMeters, 750.0);
      expect(info.profileElevations, hasLength(4));
    });
  });
}
