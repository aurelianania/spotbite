import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';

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
      body: Center(child: Text('Halo, $email')),
    );
  }
}