class ElevationInfo {
  const ElevationInfo({
    required this.elevationGainMeters,
    required this.maxElevationMeters,
    required this.minElevationMeters,
    required this.profileElevations,
  });

  final double elevationGainMeters;
  final double maxElevationMeters;
  final double minElevationMeters;
  final List<double> profileElevations;
}
