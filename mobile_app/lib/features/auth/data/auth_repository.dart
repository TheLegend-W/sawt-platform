import 'package:supabase_flutter/supabase_flutter.dart';

/// Sign-in and registration. Email verification is handled by Supabase Auth.
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  /// Returns true when the session is active immediately, and false when the
  /// user must first confirm their email address.
  Future<bool> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
    required String country,
    required String userType,
  }) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'username': username,
        'full_name': fullName,
        'country': country,
        'user_type': userType,
      },
    );
    final signedIn = res.session != null;
    if (signedIn && userType == 'singer') {
      await _client.from('singer_profiles').insert({
        'user_id': res.user!.id,
        'artist_name': fullName,
      });
    }
    return signedIn;
  }
}
