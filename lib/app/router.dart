import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/auth_provider.dart';
import '../features/authentication/login_screen.dart';
import '../features/dashboard/super_admin_dashboard.dart';
import '../features/dashboard/clinic_manager_dashboard.dart';
import '../features/dashboard/reception_dashboard.dart';
import '../features/dashboard/therapist_dashboard.dart';
import '../features/dashboard/parent_dashboard.dart';
import '../data/models/user.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState != null;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) {
        return _getHomeRoute(authState!.role);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/super-admin', builder: (context, state) => const SuperAdminDashboard()),
      GoRoute(path: '/clinic-manager', builder: (context, state) => const ClinicManagerDashboard()),
      GoRoute(path: '/reception', builder: (context, state) => const ReceptionDashboard()),
      GoRoute(path: '/therapist', builder: (context, state) => const TherapistDashboard()),
      GoRoute(path: '/parent', builder: (context, state) => const ParentDashboard()),
    ],
  );
});

String _getHomeRoute(UserRole role) {
  switch (role) {
    case UserRole.superAdmin:
      return '/super-admin';
    case UserRole.clinicManager:
      return '/clinic-manager';
    case UserRole.receptionist:
      return '/reception';
    case UserRole.therapist:
      return '/therapist';
    case UserRole.parent:
      return '/parent';
  }
}
