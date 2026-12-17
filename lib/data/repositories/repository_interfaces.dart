import '../models/appointment.dart';
import '../models/assessment.dart';
import '../models/billing.dart';
import '../models/branch.dart';
import '../models/child.dart';
import '../models/notification_item.dart';
import '../models/staff.dart';
import '../models/therapy.dart';
import '../models/user.dart';

/// Repository contracts designed so Mock and Laravel REST API implementations
/// can be swapped cleanly without changing any UI widget.

abstract class AuthRepository {
  Future<User> login({required String identifier, required String password});
  Future<void> logout();
  Future<bool> sendPasswordReset(String email);
  Future<bool> verifyOtp(String identifier, String otp);
  Future<bool> changePassword(String currentPassword, String newPassword);
}

abstract class BranchRepository {
  Future<List<Branch>> getBranches();
  Future<Branch> createBranch(Branch branch);
  Future<Branch> updateBranch(Branch branch);
  Future<void> deleteBranch(String id);
}

abstract class ChildRepository {
  Future<List<ChildRecord>> getChildren({String? branchId});
  Future<ChildRecord> registerChild(ChildRecord child);
  Future<ChildRecord> updateChild(ChildRecord child);
  Future<void> deleteChild(String id);
}

abstract class StaffRepository {
  Future<List<StaffMember>> getStaff({String? branchId});
  Future<StaffMember> addStaff(StaffMember staff);
  Future<StaffMember> updateStaff(StaffMember staff);
}

abstract class AppointmentRepository {
  Future<List<Appointment>> getAppointments({String? branchId});
  Future<Appointment> createAppointment(Appointment appointment);
  Future<Appointment> updateAppointment(Appointment appointment);
}

abstract class TherapyRepository {
  Future<List<TherapyServiceItem>> getServices();
  Future<List<TherapyGoal>> getGoals({String? childId});
  Future<List<TherapySessionNote>> getSessionNotes({String? childId});
  Future<TherapySessionNote> addSessionNote(TherapySessionNote note);
  Future<TherapyGoal> saveGoal(TherapyGoal goal);
}

abstract class AssessmentRepository {
  Future<List<AssessmentRecord>> getAssessments({String? branchId});
  Future<AssessmentRecord> createAssessment(AssessmentRecord record);
}

abstract class BillingRepository {
  Future<List<InvoiceRecord>> getInvoices({String? branchId});
  Future<List<PaymentRecord>> getPayments({String? branchId});
  Future<List<ExpenseRecord>> getExpenses({String? branchId});
  Future<InvoiceRecord> createInvoice(InvoiceRecord invoice);
  Future<PaymentRecord> collectPayment(PaymentRecord payment);
  Future<ExpenseRecord> addExpense(ExpenseRecord expense);
}

abstract class NotificationRepository {
  Future<List<NotificationItem>> getNotifications();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
}
