import 'package:latlong2/latlong.dart';

class SmartRoute {
  const SmartRoute({
    required this.id,
    required this.title,
    required this.distanceMeters,
    required this.safetyScore,
    required this.greeneryScore,
    required this.waypoints,
    required this.summaryLabel,
    this.isNightOptimized = false,
  });

  final String id;
  final String title;
  final double distanceMeters;
  final int safetyScore;
  final int greeneryScore;
  final List<LatLng> waypoints;
  final String summaryLabel;
  final bool isNightOptimized;

  double get distanceKm => distanceMeters / 1000;
}
