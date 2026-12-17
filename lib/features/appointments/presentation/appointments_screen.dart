import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/role_permission_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/child.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/app_state_providers.dart';
import '../../authentication/auth_provider.dart';

class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  String _viewFilter = 'All'; // Today, Upcoming, Completed, All

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final enforcedBranch = permissions.enforcedBranchId(user, ref.watch(selectedBranchIdProvider));

    final now = DateTime.now();
    final all = ref.watch(appointmentsProvider).where((a) {
      if (enforcedBranch != null && a.branchId != enforcedBranch) return false;
      if (user?.role == UserRole.therapist && a.therapistId != (user?.therapistId ?? 'stf_1')) {
        return false;
      }
      if (_viewFilter == 'Today') {
        return a.dateTime.year == now.year && a.dateTime.month == now.month && a.dateTime.day == now.day;
      }
      if (_viewFilter == 'Upcoming') {
        return a.status == AppointmentStatus.scheduled;
      }
      if (_viewFilter == 'Completed') {
        return a.status == AppointmentStatus.completed;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    final canManage = permissions.hasPermission(user, AppPermission.manageAppointments);
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Appointments & Schedule',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Schedule (${all.length} Appointments)',
              subtitle: 'Book, check in, reschedule, and track therapy attendance',
              trailing: canManage
                  ? ElevatedButton.icon(
                      onPressed: () => _showBookAppointmentDialog(context, ref),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Book Appointment'),
                    )
                  : null,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: ['All', 'Today', 'Upcoming', 'Completed'].map((tab) {
                return ChoiceChip(
                  label: Text(tab),
                  selected: _viewFilter == tab,
                  onSelected: (_) => setState(() => _viewFilter = tab),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ...all.map((apt) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text('${apt.childName} • ${apt.therapyType}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${AppFormatters.dateTime(apt.dateTime)} (${apt.durationMinutes}m) • ${apt.therapistName} • ${apt.branchName}\nParent: ${apt.parentName} • Fee: ${AppFormatters.inr(apt.feeAmount)}',
                    ),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge.fromStatus(apt.status.label),
                        PopupMenuButton<AppointmentStatus>(
                          tooltip: 'Update Status',
                          onSelected: (st) =>
                              ref.read(appointmentsProvider.notifier).updateStatus(apt.id, st),
                          itemBuilder: (_) => AppointmentStatus.values
                              .map((s) => PopupMenuItem(value: s, child: Text('Mark ${s.label}')))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _showBookAppointmentDialog(BuildContext context, WidgetRef ref) {
    final children = ref.read(childrenProvider);
    final therapists = ref.read(staffProvider).where((s) => s.isTherapist).toList();
    ChildRecord selectedChild = children.first;
    String therapistId = selectedChild.assignedTherapistId;
    String therapy = selectedChild.therapyCategories.first;
    int duration = 45;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Book New Appointment'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<ChildRecord>(
                  value: selectedChild,
                  decoration: const InputDecoration(labelText: 'Select Child'),
                  items: children.map((c) => DropdownMenuItem(value: c, child: Text('${c.fullName} (${c.branchName})'))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDlgState(() {
                        selectedChild = v;
                        therapistId = v.assignedTherapistId;
                        therapy = v.therapyCategories.first;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: therapists.any((t) => t.id == therapistId) ? therapistId : therapists.first.id,
                  decoration: const InputDecoration(labelText: 'Therapist'),
                  items: therapists.map((t) => DropdownMenuItem(value: t.id, child: Text(t.fullName))).toList(),
                  onChanged: (v) => setDlgState(() => therapistId = v ?? therapistId),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: therapy,
                  decoration: const InputDecoration(labelText: 'Therapy Type'),
                  items: AppConstants.therapyCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDlgState(() => therapy = v ?? therapy),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: duration,
                  decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                  items: const [30, 45, 60].map((m) => DropdownMenuItem(value: m, child: Text('$m mins'))).toList(),
                  onChanged: (v) => setDlgState(() => duration = v ?? 45),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final th = therapists.firstWhere((t) => t.id == therapistId, orElse: () => therapists.first);
                ref.read(appointmentsProvider.notifier).addAppointment(
                      Appointment(
                        id: 'apt_${DateTime.now().millisecondsSinceEpoch}',
                        childId: selectedChild.id,
                        childName: selectedChild.fullName,
                        parentName: selectedChild.parentName,
                        therapistId: th.id,
                        therapistName: th.fullName,
                        branchId: selectedChild.branchId,
                        branchName: selectedChild.branchName,
                        therapyType: therapy,
                        dateTime: DateTime.now().add(const Duration(hours: 2)),
                        durationMinutes: duration,
                        feeAmount: duration == 60 ? 1100 : 850,
                      ),
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Booked $therapy for ${selectedChild.fullName}.')),
                );
              },
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
