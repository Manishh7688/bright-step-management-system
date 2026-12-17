import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/role_permission_service.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/staff.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/app_state_providers.dart';
import '../../authentication/auth_provider.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  String _roleFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final enforcedBranch = permissions.enforcedBranchId(user, ref.watch(selectedBranchIdProvider));

    final staffList = ref.watch(staffProvider).where((s) {
      if (enforcedBranch != null && s.branchId != enforcedBranch) return false;
      if (_roleFilter == 'Therapists') return s.isTherapist;
      if (_roleFilter == 'Operations') return !s.isTherapist;
      return true;
    }).toList();

    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Staff & Therapists',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Team Directory (${staffList.length})',
              subtitle: 'Manage therapists, centre managers, schedules, and daily availability',
              trailing: permissions.hasPermission(user, AppPermission.manageStaff)
                  ? ElevatedButton.icon(
                      onPressed: () => _showAddStaffDialog(context, ref),
                      icon: const Icon(Icons.person_add_outlined, size: 18),
                      label: const Text('Add Staff'),
                    )
                  : null,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: ['All', 'Therapists', 'Operations'].map((f) {
                return ChoiceChip(
                  label: Text(f),
                  selected: _roleFilter == f,
                  onSelected: (_) => setState(() => _roleFilter = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ...staffList.map((s) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: (s.isTherapist ? AppColors.primary : AppColors.secondary)
                          .withValues(alpha: 0.14),
                      child: Text(
                        s.fullName[0],
                        style: TextStyle(
                          color: s.isTherapist ? AppColors.primary : AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text('${s.fullName} (${s.employeeCode})', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${s.designation} • ${s.branchName} • ${s.workingHours}\n${s.phone} • Attendance ${s.attendancePercent}%',
                    ),
                    isThreeLine: true,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StatusBadge.fromStatus(s.isAvailableToday ? 'Available' : 'Inactive'),
                        if (s.specialization != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(s.specialization!, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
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

  void _showAddStaffDialog(BuildContext context, WidgetRef ref) {
    final branches = ref.read(branchesProvider);
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+91 ');
    final desigCtrl = TextEditingController();
    UserRole role = UserRole.therapist;
    String branchId = branches.first.id;
    String spec = AppConstants.therapyCategories.first;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Add Staff Member'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *')),
                  const SizedBox(height: 12),
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email *')),
                  const SizedBox(height: 12),
                  TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
                  const SizedBox(height: 12),
                  TextField(controller: desigCtrl, decoration: const InputDecoration(labelText: 'Designation')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserRole>(
                    value: role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: const [UserRole.therapist, UserRole.clinicManager, UserRole.receptionist]
                        .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                        .toList(),
                    onChanged: (v) => setDlgState(() => role = v ?? UserRole.therapist),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: branchId,
                    decoration: const InputDecoration(labelText: 'Assigned Branch'),
                    items: branches.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (v) => setDlgState(() => branchId = v ?? branchId),
                  ),
                  if (role == UserRole.therapist) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: spec,
                      decoration: const InputDecoration(labelText: 'Specialization'),
                      items: AppConstants.therapyCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setDlgState(() => spec = v ?? spec),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final br = branches.firstWhere((b) => b.id == branchId);
                ref.read(staffProvider.notifier).addStaff(
                      StaffMember(
                        id: 'stf_${DateTime.now().millisecondsSinceEpoch}',
                        employeeCode: 'BS-${ref.read(staffProvider).length + 1}',
                        fullName: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        role: role,
                        designation: desigCtrl.text.trim().isEmpty ? role.label : desigCtrl.text.trim(),
                        branchId: br.id,
                        branchName: br.name,
                        specialization: role == UserRole.therapist ? spec : null,
                        isTherapist: role == UserRole.therapist,
                        joiningDate: DateTime.now(),
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Add Staff'),
            ),
          ],
        ),
      ),
    );
  }
}
