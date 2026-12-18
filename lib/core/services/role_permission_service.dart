import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/child.dart';
import '../../data/models/user.dart';

enum AppPermission {
  viewAllBranches,
  manageBranches,
  viewChildren,
  manageChildren,
  viewStaff,
  manageStaff,
  viewAppointments,
  manageAppointments,
  checkInOut,
  viewTherapy,
  manageSessionNotes,
  viewAssessments,
  manageAssessments,
  viewBilling,
  collectPayments,
  manageExpenses,
  viewReports,
  viewNotifications,
  viewSettings,
  viewActivityLogs,
  viewParentPortal,
  viewMediaLibrary,
}

class RolePermissionService {
  const RolePermissionService();

  static const Map<UserRole, Set<AppPermission>> _matrix = {
    UserRole.superAdmin: {
      AppPermission.viewAllBranches,
      AppPermission.manageBranches,
      AppPermission.viewChildren,
      AppPermission.manageChildren,
      AppPermission.viewStaff,
      AppPermission.manageStaff,
      AppPermission.viewAppointments,
      AppPermission.manageAppointments,
      AppPermission.checkInOut,
      AppPermission.viewTherapy,
      AppPermission.manageSessionNotes,
      AppPermission.viewAssessments,
      AppPermission.manageAssessments,
      AppPermission.viewBilling,
      AppPermission.collectPayments,
      AppPermission.manageExpenses,
      AppPermission.viewReports,
      AppPermission.viewNotifications,
      AppPermission.viewSettings,
      AppPermission.viewActivityLogs,
      AppPermission.viewMediaLibrary,
    },
    UserRole.clinicManager: {
      AppPermission.viewChildren,
      AppPermission.manageChildren,
      AppPermission.viewStaff,
      AppPermission.manageStaff,
      AppPermission.viewAppointments,
      AppPermission.manageAppointments,
      AppPermission.checkInOut,
      AppPermission.viewTherapy,
      AppPermission.viewAssessments,
      AppPermission.viewBilling,
      AppPermission.collectPayments,
      AppPermission.manageExpenses,
      AppPermission.viewReports,
      AppPermission.viewNotifications,
      AppPermission.viewSettings,
      AppPermission.viewMediaLibrary,
    },
    UserRole.receptionist: {
      AppPermission.viewChildren,
      AppPermission.manageChildren,
      AppPermission.viewAppointments,
      AppPermission.manageAppointments,
      AppPermission.checkInOut,
      AppPermission.viewBilling,
      AppPermission.collectPayments,
      AppPermission.viewNotifications,
      AppPermission.viewMediaLibrary,
    },
    UserRole.therapist: {
      AppPermission.viewChildren,
      AppPermission.viewAppointments,
      AppPermission.viewTherapy,
      AppPermission.manageSessionNotes,
      AppPermission.viewAssessments,
      AppPermission.manageAssessments,
      AppPermission.viewReports,
      AppPermission.viewNotifications,
      AppPermission.viewMediaLibrary,
    },
    UserRole.parent: {
      AppPermission.viewParentPortal,
      AppPermission.viewNotifications,
      AppPermission.viewMediaLibrary,
    },
  };

  bool hasPermission(User? user, AppPermission permission) {
    if (user == null) return false;
    return _matrix[user.role]?.contains(permission) ?? false;
  }

  bool canAccessRoute(User? user, String location) {
    if (user == null) return false;
    if (location.startsWith('/profile')) return true;
    if (location.startsWith('/notifications')) return true;
    if (location.startsWith('/gallery')) return true;

    switch (user.role) {
      case UserRole.superAdmin:
        return !location.startsWith('/parent') &&
            !location.startsWith('/clinic-manager') &&
            !location.startsWith('/reception') &&
            !location.startsWith('/therapist');
      case UserRole.clinicManager:
        return location.startsWith('/clinic-manager') ||
            location.startsWith('/children') ||
            location.startsWith('/staff') ||
            location.startsWith('/appointments') ||
            location.startsWith('/therapy') ||
            location.startsWith('/assessments') ||
            location.startsWith('/billing') ||
            location.startsWith('/reports') ||
            location.startsWith('/settings');
      case UserRole.receptionist:
        return location.startsWith('/reception') ||
            location.startsWith('/children') ||
            location.startsWith('/appointments') ||
            location.startsWith('/billing');
      case UserRole.therapist:
        return location.startsWith('/therapist') ||
            location.startsWith('/children') ||
            location.startsWith('/appointments') ||
            location.startsWith('/therapy') ||
            location.startsWith('/assessments') ||
            location.startsWith('/reports');
      case UserRole.parent:
        return location.startsWith('/parent') ||
            location.startsWith('/notifications') ||
            location.startsWith('/profile');
    }
  }

  /// Enforces branch-level, assigned-therapist, and parent-child scoping in UI.
  /// Note: Laravel backend MUST enforce the same authorization rules on all API endpoints.
  bool canAccessChild(User? user, ChildRecord child) {
    if (user == null) return false;
    switch (user.role) {
      case UserRole.superAdmin:
        return true;
      case UserRole.clinicManager:
      case UserRole.receptionist:
        return user.branchId == null || user.branchId == child.branchId;
      case UserRole.therapist:
        return child.assignedTherapistId == user.therapistId ||
            child.assignedTherapistId == user.id;
      case UserRole.parent:
        return user.linkedChildIds.contains(child.id);
    }
  }

  String? enforcedBranchId(User? user, String selectedBranchId) {
    if (user == null) return null;
    if (user.role == UserRole.superAdmin) {
      return selectedBranchId == 'all' ? null : selectedBranchId;
    }
    return user.branchId;
  }
}

final rolePermissionServiceProvider = Provider<RolePermissionService>(
  (ref) => const RolePermissionService(),
);
