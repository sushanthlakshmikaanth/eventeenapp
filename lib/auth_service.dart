import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  // Get current user
  User? get currentUser => _client.auth.currentUser;

  // Auth state stream
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // Check if user is logged in (simplified with better debugging)
  bool get isLoggedIn {
    final user = currentUser;
    final session = _client.auth.currentSession;

    print('🔍 Checking login status:');
    print('   User: ${user?.email ?? 'null'}');
    print('   Session: ${session != null ? 'exists' : 'null'}');

    if (user == null) {
      print('❌ No user found');
      return false;
    }

    if (session == null) {
      print('❌ No session found');
      return false;
    }

    // For now, just check if user and session exist
    // Supabase handles session expiry automatically
    print('✅ User and session found - user is logged in');
    return true;
  }

  // Get session info for debugging
  Map<String, dynamic> get sessionInfo {
    final session = _client.auth.currentSession;
    if (session == null) {
      return {'status': 'No session'};
    }

    final expiresAt =
        DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);
    final now = DateTime.now();

    return {
      'status': 'Session exists',
      'user_id': session.user.id,
      'email': session.user.email,
      'expires_at': expiresAt.toIso8601String(),
      'is_expired': now.isAfter(expiresAt),
      'time_until_expiry': expiresAt.difference(now).inMinutes,
    };
  }

  // Get user email
  String? get userEmail => currentUser?.email;

  // Get user display name
  String get userDisplayName {
    if (currentUser?.userMetadata?['full_name'] != null) {
      return currentUser!.userMetadata!['full_name'];
    } else if (currentUser?.email != null) {
      // Extract name from email if no full name is set
      return currentUser!.email!.split('@')[0];
    }
    return 'User';
  }

  Future<void> signUp(String email, String password, {String? fullName}) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: fullName != null ? {'full_name': fullName} : null,
    );
    if (response.user == null) {
      throw Exception('Sign up failed');
    }
    // Save user has seen onboarding
    await _saveOnboardingStatus(true);
  }

  Future<void> signIn(String email, String password) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) {
      throw Exception('Sign in failed');
    }

    // Log successful sign in
    print('✅ Successfully signed in: ${response.user!.email}');
    print('📊 Session info: ${sessionInfo}');
  }

  Future<void> signOut() async {
    print('🔓 Signing out user: ${userEmail}');
    await _client.auth.signOut();
    // Clear onboarding status when user logs out
    await _saveOnboardingStatus(false);
    print('✅ Successfully signed out');
  }

  // Refresh session if needed
  Future<bool> refreshSessionIfNeeded() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) {
        return false;
      }

      // Check if session expires within the next 5 minutes
      final expiresAt =
          DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);
      final now = DateTime.now();
      final timeUntilExpiry = expiresAt.difference(now);

      if (timeUntilExpiry.inMinutes <= 5) {
        print(
            '🔄 Refreshing session - expires in ${timeUntilExpiry.inMinutes} minutes');
        final response = await _client.auth.refreshSession();
        return response.session != null;
      }

      return true;
    } catch (e) {
      print('❌ Failed to refresh session: $e');
      return false;
    }
  }

  // Update user profile
  Future<void> updateProfile({String? fullName}) async {
    if (currentUser != null) {
      await _client.auth.updateUser(
        UserAttributes(
          data: {'full_name': fullName},
        ),
      );
    }
  }

  // Save onboarding status
  Future<void> _saveOnboardingStatus(bool hasSeenOnboarding) async {
    if (currentUser != null) {
      try {
        print(
            '💾 Saving onboarding status: $hasSeenOnboarding for user: ${currentUser!.id}');
        await _client.from('user_preferences').upsert({
          'user_id': currentUser!.id,
          'has_seen_onboarding': hasSeenOnboarding,
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id');
        print('✅ Onboarding status saved successfully');
      } catch (e) {
        print('❌ Error saving onboarding status: $e');
      }
    }
  }

  // Mark onboarding as completed (public method)
  Future<void> markOnboardingCompleted() async {
    await _saveOnboardingStatus(true);
  }

  // Check if user has seen onboarding
  Future<bool> hasSeenOnboarding() async {
    print('🔍 Checking onboarding status...');

    if (currentUser == null) {
      print('❌ No current user for onboarding check');
      return false;
    }

    try {
      print('📊 Querying user_preferences for user: ${currentUser!.id}');

      final response = await _client
          .from('user_preferences')
          .select('has_seen_onboarding')
          .eq('user_id', currentUser!.id)
          .single();

      final hasSeenOnboarding = response['has_seen_onboarding'] ?? false;
      print('✅ Onboarding status: $hasSeenOnboarding');
      return hasSeenOnboarding;
    } catch (e) {
      print('❌ Error checking onboarding status: $e');
      print(
          '📝 This might mean no record exists yet - treating as first time user');
      return false;
    }
  }

  // Test session persistence (for debugging)
  void debugSessionState() {
    print('\n🔍 === SESSION DEBUG INFO ===');
    print('Current User: ${currentUser?.email ?? 'null'}');
    print('Session exists: ${_client.auth.currentSession != null}');
    print('IsLoggedIn result: $isLoggedIn');
    if (_client.auth.currentSession != null) {
      final session = _client.auth.currentSession!;
      final expiresAt =
          DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);
      print('Session expires: $expiresAt');
      print(
          'Time until expiry: ${expiresAt.difference(DateTime.now()).inMinutes} minutes');
    }
    print('=== END SESSION DEBUG ===\n');
  }
}
