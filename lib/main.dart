import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/dashboard_screen.dart';
import 'screens/event_organizers_screen.dart';
import 'screens/vendors_screen.dart';
import 'debug_vendor_test.dart';
import 'test_vendor_service.dart';
import 'onboarding_screen.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'splash_screen.dart';
import 'auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ueyregtblgzaodmyqjnv.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVleXJlZ3RibGd6YW9kbXlxam52Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM3MTcxMDYsImV4cCI6MjA2OTI5MzEwNn0.Nrw-Zy8JevY_ahzMB0TyTZhNYJmMAAhknN_hRmOfNA0',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eventeen App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignupPage(),
        '/home': (context) => const DashboardScreen(),
        '/event_organizers': (context) => const EventOrganizersScreen(),
        '/vendors': (context) {
          final args = ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?;
          final category = args?['category'] as String?;
          return VendorsScreen(initialCategory: category);
        },
        '/debug_vendors': (context) => const DebugVendorTest(),
        '/test_vendor_service': (context) => const TestVendorService(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // Show splash screen for a minimum duration while Supabase initializes
    await Future.delayed(const Duration(seconds: 2));

    // Force Supabase to restore any existing session
    await _forceSupabaseSessionRestore();

    // Set up auth state listener for future changes
    _authService.authStateChanges.listen((AuthState authState) {
      if (mounted && !_isLoading) {
        // Only handle auth changes after initial load is complete
        _handleRuntimeAuthStateChange(authState);
      }
    });

    // Check current authentication state
    await _checkInitialAuthState();
  }

  Future<void> _forceSupabaseSessionRestore() async {
    print('🔄 Force restoring Supabase session...');

    try {
      // Try to get session from Supabase
      final client = Supabase.instance.client;
      // Try to access current session (this triggers session restoration)
      final _ = client.auth.currentSession;

      // Wait a bit more for the session to be processed
      await Future.delayed(const Duration(milliseconds: 1000));

      final currentUser = client.auth.currentUser;
      final session = client.auth.currentSession;

      if (currentUser != null && session != null) {
        print('✅ Session force-restored successfully!');
        print('📊 User: ${currentUser.email}');
        print(
            '📊 Session valid until: ${DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000)}');
      } else {
        print('❌ No session could be restored');
      }
    } catch (e) {
      print('❌ Error during session restoration: $e');
    }
  }

  Future<void> _waitForSupabaseSessionRestore() async {
    print('🔄 Waiting for Supabase session restoration...');

    // Give Supabase more time to restore session from local storage
    int attempts = 0;
    const maxAttempts = 15; // Increased attempts

    while (attempts < maxAttempts) {
      await Future.delayed(
          const Duration(milliseconds: 400)); // Increased delay
      attempts++;

      // Check if session is restored
      final currentUser = Supabase.instance.client.auth.currentUser;
      final session = Supabase.instance.client.auth.currentSession;

      print(
          '📊 Attempt $attempts: User=${currentUser?.email ?? 'null'}, Session=${session != null ? 'exists' : 'null'}');

      if (currentUser != null && session != null) {
        print('✅ Session restored successfully!');
        print('📊 User: ${currentUser.email}');
        print(
            '📊 Session expires at: ${DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000)}');
        break;
      }
    }

    if (attempts >= maxAttempts) {
      print(
          '⚠️ Session restoration timeout - no session found after ${maxAttempts} attempts');
    }
  }

  Future<void> _checkInitialAuthState() async {
    if (!mounted) return;

    try {
      print('🔍 Starting initial auth state check...');

      bool isAuthenticated = _authService.isLoggedIn;

      // If not authenticated on first try, wait a bit and try again
      if (!isAuthenticated) {
        print('⏳ First check failed, retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
        isAuthenticated = _authService.isLoggedIn;
      }

      if (isAuthenticated) {
        print('✅ User is authenticated: ${_authService.userEmail}');

        // Since user is authenticated, go directly to home
        // (Skip onboarding check until user_preferences table is created)
        print('🏠 Authenticated user going directly to home screen');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        print(
            '❌ No authenticated user found after retries - showing onboarding');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/onboarding');
        }
      }
    } catch (e) {
      print('❌ Error checking auth state: $e');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/onboarding');
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleRuntimeAuthStateChange(AuthState authState) {
    // Handle auth changes that happen while the app is running
    if (authState.event == AuthChangeEvent.signedOut) {
      // User signed out - navigate to onboarding
      print('🔓 User signed out - navigating to onboarding');
      Navigator.pushReplacementNamed(context, '/onboarding');
    } else if (authState.event == AuthChangeEvent.signedIn &&
        authState.session != null) {
      // User signed in during runtime - navigate to home
      print('🔐 User signed in during runtime - navigating to home');
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}
