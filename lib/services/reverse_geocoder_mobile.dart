import 'package:geocoding/geocoding.dart';

final Geocoding _geocoding = Geocoding();

Future<String?> reverseGeocodeImpl(double lat, double lng) async {
  try {
    final marks = await _geocoding.placemarkFromCoordinates(lat, lng);
    if (marks.isEmpty) return null;
    final p = marks.first;
    final parts = [p.street, p.subLocality, p.locality]
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return parts.isEmpty ? null : parts.join(', ');
  } catch (_) {
    return null;
  }
}