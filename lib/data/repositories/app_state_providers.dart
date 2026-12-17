import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../mock/mock_data.dart';
import '../models/appointment.dart';
import '../models/assessment.dart';
import '../models/billing.dart';
import '../models/branch.dart';
import '../models/child.dart';
import '../models/notification_item.dart';
import '../models/staff.dart';
import '../models/therapy.dart';

/// Selected branch filter for Super Admin ('all' or specific branchId).
final selectedBranchIdProvider = StateProvider<String>(
  (ref) => AppConstants.allBranchesId,
);

/// Branches state (dynamic add/edit/delete).
class BranchesNotifier extends StateNotifier<List<Branch>> {
  BranchesNotifier() : super(List<Branch>.from(MockData.branches));

  void addBranch(Branch branch) {
    state = [...state, branch];
  }

  void updateBranch(Branch updated) {
    state = [
      for (final b in state)
        if (b.id == updated.id) updated else b,
    ];
  }

  void deleteBranch(String id) {
    state = state.where((b) => b.id != id).toList();
  }
}

final branchesProvider =
    StateNotifierProvider<BranchesNotifier, List<Branch>>((ref) {
  return BranchesNotifier();
});

/// Children state.
class ChildrenNotifier extends StateNotifier<List<ChildRecord>> {
  ChildrenNotifier() : super(List<ChildRecord>.from(MockData.children));

  void addChild(ChildRecord child) {
    state = [child, ...state];
  }

  void updateChild(ChildRecord updated) {
    state = [
      for (final c in state)
        if (c.id == updated.id) updated else c,
    ];
  }

  void deleteChild(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}

final childrenProvider =
    StateNotifierProvider<ChildrenNotifier, List<ChildRecord>>((ref) {
  return ChildrenNotifier();
});

/// Staff state.
class StaffNotifier extends StateNotifier<List<StaffMember>> {
  StaffNotifier() : super(List<StaffMember>.from(MockData.staffMembers));

  void addStaff(StaffMember member) {
    state = [member, ...state];
  }

  void updateStaff(StaffMember updated) {
    state = [
      for (final s in state)
        if (s.id == updated.id) updated else s,
    ];
  }

  void toggleAvailability(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isAvailableToday: !s.isAvailableToday) else s,
    ];
  }
}

final staffProvider =
    StateNotifierProvider<StaffNotifier, List<StaffMember>>((ref) {
  return StaffNotifier();
});

/// Appointments state.
class AppointmentsNotifier extends StateNotifier<List<Appointment>> {
  AppointmentsNotifier() : super(MockData.buildInitialAppointments());

  void addAppointment(Appointment apt) {
    state = [apt, ...state];
  }

  void updateStatus(String id, AppointmentStatus status) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(status: status) else a,
    ];
  }

  void updatePaymentStatus(String id, PaymentStatus paymentStatus) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(paymentStatus: paymentStatus) else a,
    ];
  }

  void updateAppointment(Appointment updated) {
    state = [
      for (final a in state)
        if (a.id == updated.id) updated else a,
    ];
  }
}

final appointmentsProvider =
    StateNotifierProvider<AppointmentsNotifier, List<Appointment>>((ref) {
  return AppointmentsNotifier();
});

/// Therapy Goals state.
class TherapyGoalsNotifier extends StateNotifier<List<TherapyGoal>> {
  TherapyGoalsNotifier() : super(List<TherapyGoal>.from(MockData.therapyGoals));

  void addGoal(TherapyGoal goal) {
    state = [goal, ...state];
  }

  void updateProgress(String id, double progress) {
    state = [
      for (final g in state)
        if (g.id == id)
          g.copyWith(
            progressPercent: progress,
            status: progress >= 100 ? 'Achieved' : 'In Progress',
          )
        else
          g,
    ];
  }
}

final therapyGoalsProvider =
    StateNotifierProvider<TherapyGoalsNotifier, List<TherapyGoal>>((ref) {
  return TherapyGoalsNotifier();
});

/// Therapy Session Notes state.
class SessionNotesNotifier extends StateNotifier<List<TherapySessionNote>> {
  SessionNotesNotifier() : super(List<TherapySessionNote>.from(MockData.sessionNotes));

  void addNote(TherapySessionNote note) {
    state = [note, ...state];
  }
}

final sessionNotesProvider =
    StateNotifierProvider<SessionNotesNotifier, List<TherapySessionNote>>((ref) {
  return SessionNotesNotifier();
});

/// Assessments state.
class AssessmentsNotifier extends StateNotifier<List<AssessmentRecord>> {
  AssessmentsNotifier() : super(List<AssessmentRecord>.from(MockData.assessments));

  void addAssessment(AssessmentRecord record) {
    state = [record, ...state];
  }
}

final assessmentsProvider =
    StateNotifierProvider<AssessmentsNotifier, List<AssessmentRecord>>((ref) {
  return AssessmentsNotifier();
});

/// Billing: Invoices, Payments, Expenses.
class InvoicesNotifier extends StateNotifier<List<InvoiceRecord>> {
  InvoicesNotifier() : super(List<InvoiceRecord>.from(MockData.invoices));

  void addInvoice(InvoiceRecord invoice) {
    state = [invoice, ...state];
  }

  void recordPayment(String invoiceId, double amount) {
    state = [
      for (final inv in state)
        if (inv.id == invoiceId)
          inv.copyWith(
            paidAmount: (inv.paidAmount + amount).clamp(0, inv.totalAmount),
            status: (inv.paidAmount + amount) >= inv.totalAmount
                ? 'Paid'
                : 'Partial',
          )
        else
          inv,
    ];
  }
}

final invoicesProvider =
    StateNotifierProvider<InvoicesNotifier, List<InvoiceRecord>>((ref) {
  return InvoicesNotifier();
});

class PaymentsNotifier extends StateNotifier<List<PaymentRecord>> {
  PaymentsNotifier() : super(List<PaymentRecord>.from(MockData.payments));

  void addPayment(PaymentRecord payment) {
    state = [payment, ...state];
  }
}

final paymentsProvider =
    StateNotifierProvider<PaymentsNotifier, List<PaymentRecord>>((ref) {
  return PaymentsNotifier();
});

class ExpensesNotifier extends StateNotifier<List<ExpenseRecord>> {
  ExpensesNotifier() : super(List<ExpenseRecord>.from(MockData.expenses));

  void addExpense(ExpenseRecord expense) {
    state = [expense, ...state];
  }
}

final expensesProvider =
    StateNotifierProvider<ExpensesNotifier, List<ExpenseRecord>>((ref) {
  return ExpensesNotifier();
});

/// Notifications state.
class NotificationsNotifier extends StateNotifier<List<NotificationItem>> {
  NotificationsNotifier() : super(List<NotificationItem>.from(MockData.notifications));

  void toggleRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: !n.isRead) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }

  void addNotification(NotificationItem item) {
    state = [item, ...state];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationItem>>((ref) {
  return NotificationsNotifier();
});

/// Activity logs state.
class ActivityLogsNotifier extends StateNotifier<List<ActivityLogItem>> {
  ActivityLogsNotifier() : super(List<ActivityLogItem>.from(MockData.activityLogs));

  void addLog(ActivityLogItem item) {
    state = [item, ...state];
  }
}

final activityLogsProvider =
    StateNotifierProvider<ActivityLogsNotifier, List<ActivityLogItem>>((ref) {
  return ActivityLogsNotifier();
});
