import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/utils/distance_formatter.dart';
import '../../../services/location_service.dart';
import '../data/place_model.dart';
import '../providers/places_provider.dart';

/// Pemakaian: final place = await showPlacePicker(context);
Future<Place?> showPlacePicker(BuildContext context) {
  return showModalBottomSheet<Place>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const PlacePickerSheet(),
  );
}

class PlacePickerSheet extends ConsumerStatefulWidget {
  const PlacePickerSheet({super.key});

  @override
  ConsumerState<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<PlacePickerSheet> {
  final _nameCtrl = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _createPlace(NearbyResult data) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _creating = true);
    try {
      final place = await ref.read(placeRepositoryProvider).create(
            name: name,
            lat: data.position.latitude,
            lng: data.position.longitude,
            address: data.address,
          );
      if (mounted) Navigator.pop(context, place);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan tempat. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(nearbyPlacesProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: state.when(
        loading: () => const SizedBox(
          height: 180,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Mencari lokasi kamu...'),
              ],
            ),
          ),
        ),
        error: (e, _) => _ErrorView(
          error: e,
          onRetry: () => ref.invalidate(nearbyPlacesProvider),
        ),
        data: (data) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kamu di sini', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(data.address ?? 'Alamat tidak ditemukan'),
              const Divider(height: 32),
              Text('Tempat tersimpan di sekitar',
                  style: Theme.of(context).textTheme.titleSmall),
              if (data.places.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Belum ada tempat tersimpan di dekat sini.'),
                )
              else
                ...data.places.map(
                  (p) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.storefront),
                    title: Text(p.name),
                    subtitle: Text(p.address ?? ''),
                    trailing: Text(formatDistance(p.distanceM ?? 0)),
                    onTap: () => Navigator.pop(context, p),
                  ),
                ),
              const Divider(height: 32),
              Text('Tempat baru di sini',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama tempat makan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _creating ? null : () => _createPlace(data),
                child: _creating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan & pakai tempat ini'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isLocation = error is LocationException;
    final failure = isLocation ? (error as LocationException).failure : null;
    final message = isLocation
        ? (error as LocationException).message
        : 'Tidak bisa mendapatkan lokasi atau data tempat. Coba lagi.';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_off, size: 48),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          if (failure == LocationFailure.deniedForever)
            FilledButton(
              onPressed: Geolocator.openAppSettings,
              child: const Text('Buka Pengaturan'),
            )
          else if (failure == LocationFailure.serviceDisabled)
            FilledButton(
              onPressed: Geolocator.openLocationSettings,
              child: const Text('Nyalakan Lokasi'),
            )
          else
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}