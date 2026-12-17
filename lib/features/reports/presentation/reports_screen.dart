import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/services/role_permission_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/repositories/app_state_providers.dart';
import '../../authentication/auth_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final enforcedBranch = permissions.enforcedBranchId(user, ref.watch(selectedBranchIdProvider));

    final branches = ref.watch(branchesProvider).where((b) => enforcedBranch == null || b.id == enforcedBranch).toList();
    final children = ref.watch(childrenProvider).where((c) => enforcedBranch == null || c.branchId == enforcedBranch).toList();
    final appointments = ref.watch(appointmentsProvider).where((a) => enforcedBranch == null || a.branchId == enforcedBranch).toList();
    final invoices = ref.watch(invoicesProvider).where((i) => enforcedBranch == null || i.branchId == enforcedBranch).toList();

    final revenue = branches.fold<double>(0, (s, b) => s + b.monthlyRevenue);
    final outstanding = invoices.fold<double>(0, (s, i) => s + i.balanceDue);

    final reportCards = [
      ('Child Registration Report', '${children.length} registered children across ${branches.length} centre(s)', Icons.child_care_outlined),
      ('Branch Performance Report', 'Revenue ${AppFormatters.inr(revenue)} vs Target', Icons.location_city_outlined),
      ('Therapist Performance Report', '${ref.watch(staffProvider).where((s) => s.isTherapist).length} active specialists tracked', Icons.medical_services_outlined),
      ('Appointment Report', '${appointments.length} total appointments scheduled', Icons.calendar_month_outlined),
      ('Attendance Report', 'Average child attendance 92.4%', Icons.fact_check_outlined),
      ('Therapy Progress Report', '${ref.watch(therapyGoalsProvider).length} tracked developmental goals', Icons.trending_up_outlined),
      ('Revenue Report (INR)', 'Monthly revenue ${AppFormatters.inr(revenue)}', Icons.currency_rupee),
      ('Outstanding Payment Report', 'Total dues ${AppFormatters.inr(outstanding)}', Icons.pending_actions_outlined),
    ];

    final pad = ResponsiveLayout.pagePadding(context);
    final cols = ResponsiveLayout.gridColumns(context, mobile: 1, tablet: 2, desktop: 4);

    return AppShell(
      title: 'Reports & Analytics',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Clinical & Financial Reports',
              subtitle: 'Filter by centre using the top selector and export CSV / PDF reports',
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reportCards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 175,
              ),
              itemBuilder: (context, index) {
                final (title, desc, icon) = reportCards[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: AppColors.primary, size: 24),
                        const SizedBox(height: 10),
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                        const SizedBox(height: 4),
                        Text(desc, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('$title exported as CSV (mock).')),
                                );
                              },
                              icon: const Icon(Icons.download_outlined, size: 16),
                              label: const Text('Export'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
