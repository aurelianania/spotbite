import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../places/presentation/place_picker_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(authRepositoryProvider);
    final email = repo.currentUser?.email ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: const Text('SPOTBITE'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => repo.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Halo, $email'),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.place),
              label: const Text('Tes pilih tempat'),
              onPressed: () async {
                final place = await showPlacePicker(context);
                if (place != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Dipilih: ${place.name}')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}