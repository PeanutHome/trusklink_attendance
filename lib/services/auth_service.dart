import 'package:supabase_flutter/supabase_flutter.dart';
import '../constant/supabase_constants.dart';
import '../models/user_profile.dart';

class AuthService {
  final SupabaseClient _client;

  AuthService(this._client);

  /// Sign up with email, password, and full name.
  /// The database trigger auto-creates the profile row.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  /// Sign in with email and password.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Get the current user's profile from the profiles table.
  Future<UserProfile?> fetchProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final data = await _client
        .from(SupabaseConstants.profilesTable)
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return data != null ? UserProfile.fromJson(data) : null;
  }

  /// Stream of auth state changes.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Current user, or null if not signed in.
  User? get currentUser => _client.auth.currentUser;
}
