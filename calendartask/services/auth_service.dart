import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final GoTrueClient _auth = Supabase.instance.client.auth;
  final SupabaseClient _client = Supabase.instance.client;

  // Get the stream of user authentication state
  Stream<User?> get user {
    return _auth.onAuthStateChange.map((data) => data.session?.user);
  }

  // Sign up with email, password, and role
  Future<AuthResponse?> signUp(String email, String password, String role) async {
    try {
      final AuthResponse res = await _auth.signUp(
        email: email,
        password: password,
        // Store the role in the user's metadata
        data: {'role': role},
      );

      // After creating the user, we also store their profile in our public `users` table.
      // Note: Supabase triggers can also automate this.
      if (res.user != null) {
        await _client.from('users').insert({
          'id': res.user!.id,
          'email': email,
          'role': role,
        });
      }

      return res;
    } on AuthException catch (e) {
      print(e.message);
      return null;
    }
  }

  // Log in with email and password
  Future<AuthResponse?> logIn(String email, String password) async {
    try {
      final AuthResponse res = await _auth.signInWithPassword(
        email: email,
        password: password,
      );
      return res;
    } on AuthException catch (e) {
      print(e.message);
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user role from the 'users' table
  Future<String?> getUserRole(String uid) async {
    try {
      final response = await _client
          .from('users')
          .select('role')
          .eq('id', uid)
          .single();

      return response['role'] as String?;
    } catch (e) {
      print(e);
      return null;
    }
  }
}
