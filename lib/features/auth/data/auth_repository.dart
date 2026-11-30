import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn({required String email, required String password}) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({required String email, required String password}) {
    return _client.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();
}

/// Mengubah error Supabase menjadi pesan Bahasa Indonesia.
String authErrorMessage(Object error) {
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah.';
    }
    if (msg.contains('already registered')) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Cek kotak masuk kamu.';
    }
    if (msg.contains('at least')) {
      return 'Kata sandi terlalu pendek (minimal 6 karakter).';
    }
    if (msg.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
    }
    return error.message;
  }
  return 'Tidak dapat terhubung. Periksa koneksi internet kamu.';
}