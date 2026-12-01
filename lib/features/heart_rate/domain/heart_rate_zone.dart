import 'package:flutter/material.dart';

enum HeartRateZone {
  zone1(
    label: 'Zona 1 (Aquecimento)',
    percentageLabel: '50% - 60%',
    color: Color(0xFF10B981),
  ),
  zone2(
    label: 'Zona 2 (Queima de Gordura)',
    percentageLabel: '60% - 70%',
    color: Color(0xFF3B82F6),
  ),
  zone3(
    label: 'Zona 3 (Aeróbica)',
    percentageLabel: '70% - 80%',
    color: Color(0xFFF59E0B),
  ),
  zone4(
    label: 'Zona 4 (Limiar Anaeróbico)',
    percentageLabel: '80% - 90%',
    color: Color(0xFFF97316),
  ),
  zone5(
    label: 'Zona 5 (Esforço Máximo)',
    percentageLabel: '90% - 100%',
    color: Color(0xFFEF4444),
  );

  const HeartRateZone({
    required this.label,
    required this.percentageLabel,
    required this.color,
  });

  final String label;
  final String percentageLabel;
  final Color color;

  static HeartRateZone fromBpm(int bpm, {int age = 25}) {
    final maxHr = 220 - age;
    final percentage = bpm / maxHr;

    if (percentage < 0.60) return HeartRateZone.zone1;
    if (percentage < 0.70) return HeartRateZone.zone2;
    if (percentage < 0.80) return HeartRateZone.zone3;
    if (percentage < 0.90) return HeartRateZone.zone4;
    return HeartRateZone.zone5;
  }

  static Map<HeartRateZone, double> calculateZoneDistribution(
    List<int> samples, {
    int age = 25,
  }) {
    if (samples.isEmpty) {
      return {for (final z in HeartRateZone.values) z: 0.0};
    }

    final counts = <HeartRateZone, int>{
      for (final z in HeartRateZone.values) z: 0,
    };

    for (final bpm in samples) {
      final zone = fromBpm(bpm, age: age);
      counts[zone] = (counts[zone] ?? 0) + 1;
    }

    final total = samples.length;
    return {
      for (final z in HeartRateZone.values) z: (counts[z] ?? 0) / total,
    };
  }
}
