class Place {
  const Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.distanceM,
  });

  final String id;
  final String name;
  final String? address;
  final double latitude;
  final double longitude;

  /// Hanya terisi dari hasil pencarian terdekat.
  final double? distanceM;

  factory Place.fromMap(Map<String, dynamic> m) => Place(
        id: m['id'] as String,
        name: m['name'] as String,
        address: m['address'] as String?,
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
        distanceM: (m['distance_m'] as num?)?.toDouble(),
      );
}