class HeartRateInfo {
  const HeartRateInfo({
    required this.avgBpm,
    required this.maxBpm,
    required this.minBpm,
    required this.bpmSamples,
  });

  final int avgBpm;
  final int maxBpm;
  final int minBpm;
  final List<int> bpmSamples;
}
