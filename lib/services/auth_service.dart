import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

class AuthService {
  static final _client = Supabase.instance.client;

  /// Signs in and returns the user's role string
  static Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) throw Exception('Login failed. Check your credentials.');

    final data = await _client
        .from('profiles')
        .select('role')
        .eq('id', response.user!.id)
        .single();

    return data['role'] as String? ?? 'user';
  }

  /// Signs up, inserts a profile row, returns nothing (navigates to home as user)
  static Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );
    if (response.user == null) throw Exception('Signup failed. Please try again.');

    await _client.from('profiles').insert({
      'id': response.user!.id,
      'email': email,
      'full_name': fullName,
      'role': 'user',
    });
  }

  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Fetches the full profile of the currently logged-in user
  static Future<UserProfile?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return UserProfile.fromMap(data);
  }

  static User? get currentUser => _client.auth.currentUser;
  static bool get isLoggedIn => _client.auth.currentUser != null;
}
