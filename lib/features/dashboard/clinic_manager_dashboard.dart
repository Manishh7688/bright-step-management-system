import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/responsive/responsive_layout.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/appointment.dart';
import '../../data/models/child.dart';
import '../../data/repositories/app_state_providers.dart';
import '../authentication/auth_provider.dart';

class ClinicManagerDashboard extends ConsumerWidget {
  const ClinicManagerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final branchId = user?.branchId ?? 'br_1';
    final branchName = user?.branchName ?? 'Bhilwara';

    final children = ref.watch(childrenProvider).where((c) => c.branchId == branchId).toList();
    final staff = ref.watch(staffProvider).where((s) => s.branchId == branchId).toList();
    final therapists = staff.where((s) => s.isTherapist).toList();
    final appointments = ref.watch(appointmentsProvider).where((a) => a.branchId == branchId).toList();
    final assessments = ref.watch(assessmentsProvider).where((a) => a.branchId == branchId).toList();
    final invoices = ref.watch(invoicesProvider).where((i) => i.branchId == branchId).toList();

    final now = DateTime.now();
    final todayApts = appointments
        .where((a) => a.dateTime.year == now.year && a.dateTime.month == now.month && a.dateTime.day == now.day)
        .toList();
    final completedSessions = appointments.where((a) => a.status == AppointmentStatus.completed).length;
    final pendingAssessments = assessments.where((a) => a.status != 'Completed').length;
    final monthlyCollections = invoices.fold<double>(0, (s, i) => s + i.paidAmount);
    final pendingFees = invoices.fold<double>(0, (s, i) => s + i.balanceDue);

    final pad = ResponsiveLayout.pagePadding(context);
    final kpiCols = ResponsiveLayout.gridColumns(context, mobile: 2, tablet: 2, desktop: 4);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return AppShell(
      title: '$branchName Centre Dashboard',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Centre Operations — $branchName',
              subtitle: 'Branch-scoped overview for ${user?.name ?? 'Clinic Manager'}',
              trailing: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/billing'),
                    icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                    label: const Text('Collections & Expenses'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/appointments'),
                    icon: const Icon(Icons.calendar_month, size: 18),
                    label: const Text('Schedule'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: kpiCols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: isDesktop ? 1.55 : 1.25,
              children: [
                KpiCard(
                  title: 'Total Children',
                  value: '${children.length}',
                  subtitle: '$branchName branch',
                  icon: Icons.child_care_outlined,
                  onTap: () => context.go('/children'),
                ),
                KpiCard(
                  title: 'Active Children',
                  value: '${children.where((c) => c.status == ChildStatus.active).length}',
                  icon: Icons.verified_outlined,
                  accentColor: AppColors.success,
                  onTap: () => context.go('/children'),
                ),
                KpiCard(
                  title: "Today's Appointments",
                  value: '${todayApts.length}',
                  icon: Icons.calendar_today_outlined,
                  accentColor: AppColors.secondary,
                  onTap: () => context.go('/appointments'),
                ),
                KpiCard(
                  title: 'Therapists Available',
                  value: '${therapists.where((t) => t.isAvailableToday).length}/${therapists.length}',
                  icon: Icons.medical_services_outlined,
                  accentColor: const Color(0xFF5B8DEF),
                  onTap: () => context.go('/staff'),
                ),
                KpiCard(
                  title: 'Sessions Completed',
                  value: '$completedSessions',
                  icon: Icons.task_alt_outlined,
                  accentColor: AppColors.primary,
                  onTap: () => context.go('/therapy'),
                ),
                KpiCard(
                  title: 'Pending Assessments',
                  value: '$pendingAssessments',
                  icon: Icons.assignment_late_outlined,
                  accentColor: AppColors.warning,
                  onTap: () => context.go('/assessments'),
                ),
                KpiCard(
                  title: 'Monthly Collections',
                  value: AppFormatters.inr(monthlyCollections),
                  icon: Icons.currency_rupee,
                  accentColor: AppColors.success,
                  onTap: () => context.go('/billing'),
                ),
                KpiCard(
                  title: 'Pending Fees',
                  value: AppFormatters.inr(pendingFees),
                  icon: Icons.pending_actions_outlined,
                  accentColor: AppColors.error,
                  onTap: () => context.go('/billing'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Therapist Availability & Attendance',
                      subtitle: 'Toggle daily availability for $branchName specialists',
                      trailing: TextButton(
                        onPressed: () => context.go('/staff'),
                        child: const Text('All Staff'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...therapists.map((t) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                            child: Text(t.fullName[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                          ),
                          title: Text(t.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${t.specialization ?? t.designation} • ${t.workingHours} • Attendance ${t.attendancePercent}%'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusBadge.fromStatus(t.isAvailableToday ? 'Available' : 'Inactive'),
                              const SizedBox(width: 8),
                              Switch(
                                value: t.isAvailableToday,
                                activeColor: AppColors.primary,
                                onChanged: (_) => ref.read(staffProvider.notifier).toggleAvailability(t.id),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
