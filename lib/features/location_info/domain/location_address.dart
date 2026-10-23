class LocationAddress {
  const LocationAddress({
    this.neighborhood,
    this.city,
    this.state,
    this.displayName,
  });

  final String? neighborhood;
  final String? city;
  final String? state;
  final String? displayName;

  String get shortLocationLabel {
    if (neighborhood != null && city != null) {
      return '$neighborhood, $city';
    }
    if (city != null && state != null) {
      return '$city - $state';
    }
    if (city != null) return city!;
    if (neighborhood != null) return neighborhood!;
    return displayName ?? 'Localização registrada';
  }
}
