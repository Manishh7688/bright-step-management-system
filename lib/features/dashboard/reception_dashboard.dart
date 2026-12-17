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
import '../../data/repositories/app_state_providers.dart';
import '../authentication/auth_provider.dart';

class ReceptionDashboard extends ConsumerStatefulWidget {
  const ReceptionDashboard({super.key});

  @override
  ConsumerState<ReceptionDashboard> createState() => _ReceptionDashboardState();
}

class _ReceptionDashboardState extends ConsumerState<ReceptionDashboard> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _therapistFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final branchId = user?.branchId ?? 'br_1';
    final branchName = user?.branchName ?? 'Bhilwara';

    final allApts = ref
        .watch(appointmentsProvider)
        .where((a) => a.branchId == branchId)
        .toList();
    final now = DateTime.now();
    final todayApts = allApts
        .where((a) =>
            a.dateTime.year == now.year &&
            a.dateTime.month == now.month &&
            a.dateTime.day == now.day)
        .toList();
    final displayBase = todayApts.isNotEmpty ? todayApts : allApts;

    final therapists = ['All', ...displayBase.map((a) => a.therapistName).toSet()];

    final filtered = displayBase.where((a) {
      final matchesSearch = _searchQuery.isEmpty ||
          a.childName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.parentName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.therapistName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus =
          _statusFilter == 'All' || a.status.label == _statusFilter;
      final matchesTherapist =
          _therapistFilter == 'All' || a.therapistName == _therapistFilter;
      return matchesSearch && matchesStatus && matchesTherapist;
    }).toList();

    final checkedIn = displayBase
        .where((a) =>
            a.status == AppointmentStatus.checkedIn ||
            a.status == AppointmentStatus.inProgress)
        .length;
    final waiting = displayBase
        .where((a) => a.status == AppointmentStatus.scheduled)
        .length;
    final completed = displayBase
        .where((a) => a.status == AppointmentStatus.completed)
        .length;
    final pendingPayments = displayBase
        .where((a) => a.paymentStatus != PaymentStatus.paid)
        .length;

    final pad = ResponsiveLayout.pagePadding(context);
    final isMobile = ResponsiveLayout.isMobile(context);
    final kpiCols = ResponsiveLayout.gridColumns(context, mobile: 2, tablet: 3, desktop: 6);

    return AppShell(
      title: 'Front Desk — $branchName',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Daily Reception Desk',
              subtitle: 'Fast check-in, appointment flow, and fee collection',
              trailing: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/children'),
                    icon: const Icon(Icons.person_add_outlined, size: 18),
                    label: const Text('Register Child'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/appointments'),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Book Appointment'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: kpiCols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: isMobile ? 1.25 : 1.35,
              children: [
                KpiCard(title: "Today's Appointments", value: '${displayBase.length}', icon: Icons.event_outlined),
                KpiCard(title: 'Checked-In', value: '$checkedIn', icon: Icons.how_to_reg_outlined, accentColor: AppColors.secondary),
                KpiCard(title: 'Waiting', value: '$waiting', icon: Icons.hourglass_bottom_outlined, accentColor: AppColors.warning),
                KpiCard(title: 'Completed', value: '$completed', icon: Icons.check_circle_outline, accentColor: AppColors.success),
                KpiCard(title: 'New Enquiries', value: '5', icon: Icons.support_agent_outlined, accentColor: AppColors.accent),
                KpiCard(title: 'Pending Payments', value: '$pendingPayments', icon: Icons.currency_rupee, accentColor: AppColors.error),
              ],
            ),
            const SizedBox(height: 20),

            // Search & Filters
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: isMobile ? double.infinity : 260,
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Search child, parent, therapist...',
                              prefixIcon: Icon(Icons.search, size: 19),
                              isDense: true,
                            ),
                            onChanged: (v) => setState(() => _searchQuery = v),
                          ),
                        ),
                        DropdownButton<String>(
                          value: _statusFilter,
                          items: const ['All', 'Scheduled', 'Checked In', 'In Progress', 'Completed', 'Cancelled']
                              .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s')))
                              .toList(),
                          onChanged: (v) => setState(() => _statusFilter = v ?? 'All'),
                        ),
                        DropdownButton<String>(
                          value: therapists.contains(_therapistFilter) ? _therapistFilter : 'All',
                          items: therapists
                              .map((t) => DropdownMenuItem(value: t, child: Text('Therapist: $t')))
                              .toList(),
                          onChanged: (v) => setState(() => _therapistFilter = v ?? 'All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (isMobile)
                      ...filtered.map((a) => _MobileReceptionCard(apt: a))
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Time')),
                            DataColumn(label: Text('Child Name')),
                            DataColumn(label: Text('Parent Name')),
                            DataColumn(label: Text('Therapist')),
                            DataColumn(label: Text('Therapy Type')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Payment')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: filtered.map((apt) {
                            return DataRow(
                              cells: [
                                DataCell(Text(AppFormatters.time(apt.dateTime), style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text(apt.childName, style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text(apt.parentName)),
                                DataCell(Text(apt.therapistName)),
                                DataCell(Text(apt.therapyType)),
                                DataCell(StatusBadge.fromStatus(apt.status.label)),
                                DataCell(StatusBadge.fromStatus(apt.paymentStatus.label)),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (apt.status == AppointmentStatus.scheduled)
                                        TextButton(
                                          onPressed: () => ref
                                              .read(appointmentsProvider.notifier)
                                              .updateStatus(apt.id, AppointmentStatus.checkedIn),
                                          child: const Text('Check In'),
                                        ),
                                      if (apt.status == AppointmentStatus.checkedIn ||
                                          apt.status == AppointmentStatus.inProgress)
                                        TextButton(
                                          onPressed: () => ref
                                              .read(appointmentsProvider.notifier)
                                              .updateStatus(apt.id, AppointmentStatus.completed),
                                          child: const Text('Check Out'),
                                        ),
                                      if (apt.paymentStatus != PaymentStatus.paid)
                                        TextButton(
                                          onPressed: () {
                                            ref
                                                .read(appointmentsProvider.notifier)
                                                .updatePaymentStatus(apt.id, PaymentStatus.paid);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Collected ${AppFormatters.inr(apt.feeAmount)} for ${apt.childName} — Receipt generated.',
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text('Collect Fee'),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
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

class _MobileReceptionCard extends ConsumerWidget {
  final Appointment apt;

  const _MobileReceptionCard({required this.apt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppFormatters.time(apt.dateTime)} • ${apt.childName}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
              ),
              StatusBadge.fromStatus(apt.status.label),
            ],
          ),
          const SizedBox(height: 6),
          Text('Parent: ${apt.parentName} • ${apt.therapyType}'),
          Text('Therapist: ${apt.therapistName} • Fee: ${AppFormatters.inr(apt.feeAmount)}'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              StatusBadge.fromStatus(apt.paymentStatus.label),
              if (apt.status == AppointmentStatus.scheduled)
                OutlinedButton(
                  onPressed: () => ref
                      .read(appointmentsProvider.notifier)
                      .updateStatus(apt.id, AppointmentStatus.checkedIn),
                  child: const Text('Check In'),
                ),
              if (apt.paymentStatus != PaymentStatus.paid)
                ElevatedButton(
                  onPressed: () => ref
                      .read(appointmentsProvider.notifier)
                      .updatePaymentStatus(apt.id, PaymentStatus.paid),
                  child: const Text('Collect Fee'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
