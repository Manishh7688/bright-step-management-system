import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/responsive/responsive_layout.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/care_insights_widgets.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/appointment.dart';
import '../../data/repositories/app_state_providers.dart';
import '../authentication/auth_provider.dart';

class ParentDashboard extends ConsumerWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final linkedIds = user?.linkedChildIds ?? const [];

    // Strict parent-child scoping: never expose another family's child record.
    final myChildren = ref
        .watch(childrenProvider)
        .where((c) => linkedIds.contains(c.id))
        .toList();

    if (myChildren.isEmpty) {
      return const AppShell(
        title: 'Parent Portal',
        child: EmptyStateView(
          icon: Icons.family_restroom,
          title: 'No Linked Child Profile',
          message: 'Please contact your Bright Steps Centre reception to link your child account.',
        ),
      );
    }

    final child = myChildren.first;
    final appointments = ref
        .watch(appointmentsProvider)
        .where((a) => a.childId == child.id)
        .toList();
    final goals = ref
        .watch(therapyGoalsProvider)
        .where((g) => g.childId == child.id)
        .toList();
    final notes = ref
        .watch(sessionNotesProvider)
        .where((n) => n.childId == child.id)
        .toList();
    final invoices = ref
        .watch(invoicesProvider)
        .where((i) => i.childId == child.id)
        .toList();
    final payments = ref
        .watch(paymentsProvider)
        .where((p) => p.childId == child.id)
        .toList();

    final upcoming = appointments
        .where((a) => a.status == AppointmentStatus.scheduled || a.status == AppointmentStatus.checkedIn)
        .toList();
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Parent Portal',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Child Summary Hero Card
                Card(
                  color: AppColors.secondary,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            child.fullName[0],
                            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                child.fullName,
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${child.childCode} • ${AppFormatters.ageFromDob(child.dateOfBirth)} • ${child.branchName} Centre',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Therapist: ${child.assignedTherapistName} • Attendance: ${child.attendanceRate.toStringAsFixed(0)}%',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Upcoming Appointments
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Upcoming Appointments (${upcoming.length})',
                          subtitle: 'Scheduled therapy sessions at ${child.branchName}',
                        ),
                        const SizedBox(height: 10),
                        if (upcoming.isEmpty)
                          const Text('No upcoming sessions scheduled.')
                        else
                          ...upcoming.take(4).map((a) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.event, color: AppColors.secondary, size: 20),
                                ),
                                title: Text(a.therapyType, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${AppFormatters.dateTime(a.dateTime)} • ${a.therapistName}'),
                                trailing: StatusBadge.fromStatus(a.status.label),
                              )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Structured Developmental Growth (Baseline -> Current)
                DevelopmentalDomainProgressCard(
                  title: '${child.fullName}\'s Developmental Growth',
                  subtitle: 'Clear milestone progress from baseline assessment to recent sessions',
                ),
                const SizedBox(height: 16),
                const CareFocusRecommendationsCard(
                  title: 'At-Home Practice & Care Focus',
                  subtitle: 'Simple daily routines recommended by your Bright Steps therapist',
                ),
                const SizedBox(height: 16),
                const ClinicMediaPreviewStrip(
                  title: 'Clinic Moments & Parent Therapy Videos',
                  subtitle: 'Photos from Bright Steps centres and guided home-activity videos',
                ),
                const SizedBox(height: 16),

                // Development Goals & Therapy Progress
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Development Goals & Progress',
                          subtitle: 'Active milestones tracked by your child\'s therapist',
                        ),
                        const SizedBox(height: 12),
                        ...goals.map((g) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ),
                                      StatusBadge.fromStatus(g.status),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text('${g.category} • Target: ${AppFormatters.date(g.targetDate)}',
                                      style: Theme.of(context).textTheme.bodySmall),
                                  const SizedBox(height: 6),
                                  LinearProgressIndicator(
                                    value: (g.progressPercent / 100).clamp(0.0, 1.0),
                                    minHeight: 7,
                                    borderRadius: BorderRadius.circular(6),
                                    color: AppColors.primary,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                                  ),
                                ],
                              ),
                            )),
                        if (notes.isNotEmpty) ...[
                          const Divider(),
                          const SizedBox(height: 10),
                          Text('Latest Session Summary', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(notes.first.observations, style: const TextStyle(fontSize: 13.5)),
                          const SizedBox(height: 4),
                          Text('Next Plan: ${notes.first.nextSessionPlan}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Fees & Payment Receipts
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Fee Details & Receipts',
                          subtitle: 'Invoices and downloadable payment receipts (INR)',
                        ),
                        const SizedBox(height: 10),
                        ...invoices.map((inv) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${inv.invoiceNumber} — ${inv.description}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                              subtitle: Text('Total: ${AppFormatters.inr(inv.totalAmount)} • Balance: ${AppFormatters.inr(inv.balanceDue)}'),
                              trailing: StatusBadge.fromStatus(inv.status),
                            )),
                        if (payments.isNotEmpty) ...[
                          const Divider(),
                          ...payments.map((p) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.receipt_long, color: AppColors.primary),
                                title: Text('Receipt ${p.receiptNumber} (${AppFormatters.inr(p.amount)})'),
                                subtitle: Text('${p.method} • ${AppFormatters.date(p.paidAt)}'),
                                trailing: TextButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Receipt ${p.receiptNumber} downloaded (mock PDF).')),
                                    );
                                  },
                                  icon: const Icon(Icons.download_outlined, size: 16),
                                  label: const Text('Receipt'),
                                ),
                              )),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Contact Centre
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.support_agent, color: AppColors.primary),
                    ),
                    title: Text('Contact Bright Steps ${child.branchName}'),
                    subtitle: const Text('${AppConstants.supportPhone} • ${AppConstants.supportEmail}'),
                    trailing: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Callback request sent to centre reception.')),
                        );
                      },
                      child: const Text('Request Call'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
