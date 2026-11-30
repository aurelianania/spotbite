import 'package:geolocator/geolocator.dart';

import 'reverse_geocoder.dart';

enum LocationFailure { serviceDisabled, denied, deniedForever }

class LocationException implements Exception {
  LocationException(this.failure);
  final LocationFailure failure;

  String get message => switch (failure) {
        LocationFailure.serviceDisabled =>
          'GPS belum aktif. Nyalakan lokasi di perangkat kamu.',
        LocationFailure.denied =>
          'Izin lokasi ditolak. Izinkan agar tempat sekitar bisa dicari.',
        LocationFailure.deniedForever =>
          'Izin lokasi ditolak permanen. Aktifkan lewat Pengaturan app.',
      };
}

class LocationService {
  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException(LocationFailure.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationException(LocationFailure.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(LocationFailure.deniedForever);
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// Koordinat -> alamat singkat. Null jika gagal atau tidak didukung
  /// (mis. di web), karena alamat hanya pelengkap.
  Future<String?> reverseGeocode(double lat, double lng) =>
      reverseGeocodeImpl(lat, lng);
}