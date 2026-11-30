import 'package:supabase_flutter/supabase_flutter.dart';

import 'place_model.dart';

class PlaceRepository {
  PlaceRepository(this._client);
  final SupabaseClient _client;

  /// Memanggil fungsi SQL `nearby_places` yang dibuat di langkah 1.
  Future<List<Place>> nearby({
    required double lat,
    required double lng,
    required int radiusM,
  }) async {
    final rows = await _client.rpc('nearby_places', params: {
      'lat': lat,
      'lng': lng,
      'radius_m': radiusM,
    }) as List;
    return rows
        .map((r) => Place.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  Future<Place> create({
    required String name,
    required double lat,
    required double lng,
    String? address,
  }) async {
    final row = await _client
        .from('places')
        .insert({
          'name': name.trim(),
          'address': address,
          'latitude': lat,
          'longitude': lng,
        })
        .select()
        .single();
    return Place.fromMap(row);
  }
}