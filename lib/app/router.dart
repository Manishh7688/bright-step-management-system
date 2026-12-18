import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/services/role_permission_service.dart';
import '../data/models/user.dart';
import '../features/appointments/presentation/appointments_screen.dart';
import '../features/assessments/presentation/assessments_screen.dart';
import '../features/authentication/auth_provider.dart';
import '../features/authentication/auth_recovery_screens.dart';
import '../features/authentication/login_screen.dart';
import '../features/billing/presentation/billing_screen.dart';
import '../features/branches/presentation/branches_screen.dart';
import '../features/children/presentation/children_screen.dart';
import '../features/dashboard/clinic_manager_dashboard.dart';
import '../features/dashboard/parent_dashboard.dart';
import '../features/dashboard/reception_dashboard.dart';
import '../features/dashboard/super_admin_dashboard.dart';
import '../features/dashboard/therapist_dashboard.dart';
import '../features/media/presentation/gallery_videos_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/staff/presentation/staff_screen.dart';
import '../features/therapy/presentation/therapy_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final permissions = ref.watch(rolePermissionServiceProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState != null;
      final loc = state.matchedLocation;
      final isPublicRoute =
          loc == '/login' || loc == '/splash' || loc == '/forgot-password';

      if (!isLoggedIn && !isPublicRoute) {
        return '/login';
      }
      if (isLoggedIn && (loc == '/login' || loc == '/splash')) {
        return authState.role.homeRoute;
      }
      if (isLoggedIn && loc != '/role-select' && !permissions.canAccessRoute(authState, loc)) {
        return authState.role.homeRoute;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/role-select', builder: (context, state) => const RoleSelectionScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const UserProfileScreen()),

      // Role Dashboards
      GoRoute(path: '/super-admin', builder: (context, state) => const SuperAdminDashboard()),
      GoRoute(path: '/clinic-manager', builder: (context, state) => const ClinicManagerDashboard()),
      GoRoute(path: '/reception', builder: (context, state) => const ReceptionDashboard()),
      GoRoute(path: '/therapist', builder: (context, state) => const TherapistDashboard()),
      GoRoute(path: '/parent', builder: (context, state) => const ParentDashboard()),

      // Management Modules
      GoRoute(path: '/branches', builder: (context, state) => const BranchesScreen()),
      GoRoute(
        path: '/children',
        builder: (context, state) => const ChildrenListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => ChildProfileScreen(
              childId: state.pathParameters['id'] ?? '',
            ),
          ),
        ],
      ),
      GoRoute(path: '/staff', builder: (context, state) => const StaffScreen()),
      GoRoute(path: '/appointments', builder: (context, state) => const AppointmentsScreen()),
      GoRoute(path: '/therapy', builder: (context, state) => const TherapyScreen()),
      GoRoute(path: '/assessments', builder: (context, state) => const AssessmentsScreen()),
      GoRoute(path: '/billing', builder: (context, state) => const BillingScreen()),
      GoRoute(path: '/reports', builder: (context, state) => const ReportsScreen()),
      GoRoute(path: '/gallery', builder: (context, state) => const GalleryVideosScreen()),
      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
    ],
  );
});
