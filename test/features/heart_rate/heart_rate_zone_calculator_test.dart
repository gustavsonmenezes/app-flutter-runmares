import 'package:flutter_test/flutter_test.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_zone.dart';

void main() {
  group('HeartRateZone', () {
    test('classifies BPM into correct Heart Rate Zone for age 25', () {
      expect(HeartRateZone.fromBpm(110, age: 25), HeartRateZone.zone1);
      expect(HeartRateZone.fromBpm(130, age: 25), HeartRateZone.zone2);
      expect(HeartRateZone.fromBpm(150, age: 25), HeartRateZone.zone3);
      expect(HeartRateZone.fromBpm(170, age: 25), HeartRateZone.zone4);
      expect(HeartRateZone.fromBpm(190, age: 25), HeartRateZone.zone5);
    });

    test('calculates correct zone distribution percentage', () {
      final samples = [110, 130, 130, 150, 190];
      final dist = HeartRateZone.calculateZoneDistribution(samples, age: 25);

      expect(dist[HeartRateZone.zone1], closeTo(0.20, 0.01));
      expect(dist[HeartRateZone.zone2], closeTo(0.40, 0.01));
      expect(dist[HeartRateZone.zone3], closeTo(0.20, 0.01));
      expect(dist[HeartRateZone.zone5], closeTo(0.20, 0.01));
    });
  });
}
