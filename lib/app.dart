import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/supabase_client.dart';

class SpotBiteApp extends StatelessWidget {
  const SpotBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SPOTBITE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const _SetupCheckScreen(),
    );
  }
}

/// Layar sementara untuk memastikan fondasi berjalan.
/// Akan diganti oleh router + layar login di Tahap 1.
class _SetupCheckScreen extends ConsumerWidget {
  const _SetupCheckScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.watch(supabaseProvider);
    final loggedIn = client.auth.currentSession != null;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.restaurant_menu, size: 64),
            const SizedBox(height: 16),
            Text('SPOTBITE', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Supabase terhubung ✓\nStatus login: ${loggedIn ? "masuk" : "belum masuk"}',
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}