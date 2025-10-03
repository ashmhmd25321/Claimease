import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/claims/claim_form_screen.dart';
import '../../screens/claims/claim_history_screen.dart';
import '../../screens/claims/claim_detail_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/user_management_screen.dart';
import '../../screens/admin/claims_management_screen.dart';
import '../../screens/debug/supabase_test_screen.dart';
import '../../services/auth_service.dart';

// Authentication state provider
final authStateProvider = StreamProvider<User?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange
      .map((data) => data.session?.user);
});

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  // Always start with splash screen
  final initialLocation = '/splash';

  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) async {
      final isLoggedIn = authState.value != null;
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';
      final isOnSplash = state.matchedLocation == '/splash';

      // If user is not logged in and not on auth pages, redirect to login
      if (!isLoggedIn && !isLoggingIn && !isOnSplash) {
        return '/login';
      }

      // If user is logged in and on auth pages, redirect based on role
      if (isLoggedIn && isLoggingIn) {
        // Check if user is admin
        final isAdmin = await AuthService.isAdminEnhanced();
        final isAdminByEmail = AuthService.isAdminByEmail;
        print(
            '🔍 DEBUG: Router redirect - isAdmin: $isAdmin, isAdminByEmail: $isAdminByEmail');

        if (isAdmin || isAdminByEmail) {
          return '/admin';
        } else {
          return '/home';
        }
      }

      // If user is logged in and on splash screen, redirect based on role
      if (isLoggedIn && isOnSplash) {
        // Check if user is admin
        final isAdmin = await AuthService.isAdminEnhanced();
        final isAdminByEmail = AuthService.isAdminByEmail;
        print(
            '🔍 DEBUG: Router splash redirect - isAdmin: $isAdmin, isAdminByEmail: $isAdminByEmail');

        if (isAdmin || isAdminByEmail) {
          return '/admin';
        } else {
          return '/home';
        }
      }

      return null; // No redirect needed
    },
    routes: [
      // Splash Route
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),

      // Main App Routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/claims',
        name: 'claims',
        builder: (context, state) => const ClaimHistoryScreen(),
      ),
      GoRoute(
        path: '/claims/new',
        name: 'new-claim',
        builder: (context, state) => const ClaimFormScreen(),
      ),
      GoRoute(
        path: '/claims/:claimId',
        name: 'claim-detail',
        builder: (context, state) {
          final claimId = state.pathParameters['claimId']!;
          return ClaimDetailScreen(claimId: claimId);
        },
      ),
      GoRoute(
        path: '/claims/:claimId/edit',
        name: 'edit-claim',
        builder: (context, state) {
          final claimId = state.pathParameters['claimId']!;
          return ClaimFormScreen(claimId: claimId);
        },
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        name: 'user-management',
        builder: (context, state) => const UserManagementScreen(),
      ),
      GoRoute(
        path: '/admin/claims',
        name: 'claims-management',
        builder: (context, state) => const ClaimsManagementScreen(),
      ),
      GoRoute(
        path: '/debug/supabase',
        name: 'supabase-test',
        builder: (context, state) => const SupabaseTestScreen(),
      ),
    ],
  );
});

class AppRouter {
  static late final GoRouter router;

  static void initialize(ProviderContainer container) {
    router = container.read(routerProvider);
  }
}
