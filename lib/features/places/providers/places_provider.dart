import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/supabase_client.dart';
import '../../../services/location_service.dart';
import '../data/place_model.dart';
import '../data/place_repository.dart';

final locationServiceProvider = Provider((ref) => LocationService());

final placeRepositoryProvider = Provider(
  (ref) => PlaceRepository(ref.watch(supabaseProvider)),
);

class NearbyResult {
  const NearbyResult({
    required this.position,
    required this.address,
    required this.places,
  });
  final Position position;
  final String? address;
  final List<Place> places;
}

/// Ambil GPS lalu cari alamat + tempat tersimpan di sekitar (paralel).
final nearbyPlacesProvider =
    FutureProvider.autoDispose<NearbyResult>((ref) async {
  final location = ref.watch(locationServiceProvider);
  final repo = ref.watch(placeRepositoryProvider);

  final pos = await location.getCurrentPosition();

  final results = await Future.wait<Object?>([
    location.reverseGeocode(pos.latitude, pos.longitude),
    repo.nearby(
      lat: pos.latitude,
      lng: pos.longitude,
      radiusM: AppConstants.nearbyRadiusMeters,
    ),
  ]);

  return NearbyResult(
    position: pos,
    address: results[0] as String?,
    places: results[1] as List<Place>,
  );
});