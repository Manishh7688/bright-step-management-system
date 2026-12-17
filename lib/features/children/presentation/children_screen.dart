import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/role_permission_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/child.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/app_state_providers.dart';
import '../../authentication/auth_provider.dart';

class ChildrenListScreen extends ConsumerStatefulWidget {
  const ChildrenListScreen({super.key});

  @override
  ConsumerState<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends ConsumerState<ChildrenListScreen> {
  String _search = '';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final selectedBranch = ref.watch(selectedBranchIdProvider);
    final enforcedBranch = permissions.enforcedBranchId(user, selectedBranch);
    final allChildren = ref.watch(childrenProvider);

    final scoped = allChildren.where((c) {
      if (!permissions.canAccessChild(user, c)) return false;
      if (enforcedBranch != null && c.branchId != enforcedBranch) return false;
      final matchesSearch = _search.isEmpty ||
          c.fullName.toLowerCase().contains(_search.toLowerCase()) ||
          c.childCode.toLowerCase().contains(_search.toLowerCase()) ||
          c.parentName.toLowerCase().contains(_search.toLowerCase());
      final matchesStatus = _statusFilter == 'All' || c.status.label == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

    final canManage = permissions.hasPermission(user, AppPermission.manageChildren);
    final isMobile = ResponsiveLayout.isMobile(context);
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Child Management',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Registered Children (${scoped.length})',
              subtitle: 'Search, filter, and open full 9-tab child development profiles',
              trailing: canManage
                  ? ElevatedButton.icon(
                      onPressed: () => _showRegisterChildDialog(context, ref, user),
                      icon: const Icon(Icons.person_add_outlined, size: 18),
                      label: const Text('Register Child'),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: isMobile ? double.infinity : 280,
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Search by name, ID, or parent...',
                              prefixIcon: Icon(Icons.search, size: 19),
                              isDense: true,
                            ),
                            onChanged: (v) => setState(() => _search = v),
                          ),
                        ),
                        DropdownButton<String>(
                          value: _statusFilter,
                          items: const ['All', 'Active', 'Assessment Pending', 'On Hold', 'Discharged']
                              .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s')))
                              .toList(),
                          onChanged: (v) => setState(() => _statusFilter = v ?? 'All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (scoped.isEmpty)
                      const EmptyStateView(
                        icon: Icons.child_care_outlined,
                        title: 'No matching children',
                        message: 'Try adjusting your search or filter criteria.',
                      )
                    else if (isMobile)
                      ...scoped.map((c) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                              child: Text(c.fullName[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            ),
                            title: Text('${c.fullName} (${c.childCode})', style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${c.parentName} • ${c.branchName} • ${c.assignedTherapistName}'),
                            trailing: StatusBadge.fromStatus(c.status.label),
                            onTap: () => context.go('/children/${c.id}'),
                          ))
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Child ID')),
                            DataColumn(label: Text('Full Name')),
                            DataColumn(label: Text('Age')),
                            DataColumn(label: Text('Parent / Contact')),
                            DataColumn(label: Text('Branch')),
                            DataColumn(label: Text('Therapist')),
                            DataColumn(label: Text('Therapies')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Profile')),
                          ],
                          rows: scoped.map((c) {
                            return DataRow(
                              cells: [
                                DataCell(Text(c.childCode, style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text(c.fullName, style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text(AppFormatters.ageFromDob(c.dateOfBirth))),
                                DataCell(Text('${c.parentName}\n${c.contactNumber}', style: const TextStyle(fontSize: 12.5))),
                                DataCell(Text(c.branchName)),
                                DataCell(Text(c.assignedTherapistName)),
                                DataCell(Text(c.therapyCategories.join(', '), style: const TextStyle(fontSize: 12.5))),
                                DataCell(StatusBadge.fromStatus(c.status.label)),
                                DataCell(
                                  TextButton(
                                    onPressed: () => context.go('/children/${c.id}'),
                                    child: const Text('Open'),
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

  void _showRegisterChildDialog(BuildContext context, WidgetRef ref, User? user) {
    final branches = ref.read(branchesProvider);
    final therapists = ref.read(staffProvider).where((s) => s.isTherapist).toList();
    final nameCtrl = TextEditingController();
    final parentCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+91 ');
    final emailCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    String gender = 'Male';
    String branchId = user?.branchId ?? branches.first.id;
    String therapistId = therapists.first.id;
    String therapy = AppConstants.therapyCategories.first;
    String referral = AppConstants.referralSources.first;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Register New Child'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Child Full Name *')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: gender,
                    decoration: const InputDecoration(labelText: 'Gender'),
                    items: const ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (v) => setDlgState(() => gender = v ?? 'Male'),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: parentCtrl, decoration: const InputDecoration(labelText: 'Parent / Guardian Name *')),
                  const SizedBox(height: 12),
                  TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Indian Mobile Number *')),
                  const SizedBox(height: 12),
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Parent Email')),
                  const SizedBox(height: 12),
                  TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Residential Address')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: branchId,
                    decoration: const InputDecoration(labelText: 'Centre / Branch'),
                    items: branches.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (v) => setDlgState(() => branchId = v ?? branchId),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: therapistId,
                    decoration: const InputDecoration(labelText: 'Assigned Therapist'),
                    items: therapists.map((t) => DropdownMenuItem(value: t.id, child: Text('${t.fullName} (${t.branchName})'))).toList(),
                    onChanged: (v) => setDlgState(() => therapistId = v ?? therapistId),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: therapy,
                    decoration: const InputDecoration(labelText: 'Primary Therapy Category'),
                    items: AppConstants.therapyCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setDlgState(() => therapy = v ?? therapy),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: referral,
                    decoration: const InputDecoration(labelText: 'Referral Source'),
                    items: AppConstants.referralSources.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (v) => setDlgState(() => referral = v ?? referral),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty || parentCtrl.text.trim().isEmpty) return;
                final br = branches.firstWhere((b) => b.id == branchId);
                final th = therapists.firstWhere((t) => t.id == therapistId);
                final count = ref.read(childrenProvider).length + 1;
                ref.read(childrenProvider.notifier).addChild(
                      ChildRecord(
                        id: 'ch_${DateTime.now().millisecondsSinceEpoch}',
                        childCode: 'BS-2026-${count.toString().padLeft(3, '0')}',
                        fullName: nameCtrl.text.trim(),
                        dateOfBirth: DateTime(2021, 6, 15),
                        gender: gender,
                        parentName: parentCtrl.text.trim(),
                        contactNumber: phoneCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        address: addressCtrl.text.trim(),
                        branchId: br.id,
                        branchName: br.name,
                        referralSource: referral,
                        assignedTherapistId: th.id,
                        assignedTherapistName: th.fullName,
                        therapyCategories: [therapy],
                        registrationDate: DateTime.now(),
                        status: ChildStatus.active,
                      ),
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${nameCtrl.text.trim()} registered successfully.')),
                );
              },
              child: const Text('Register Child'),
            ),
          ],
        ),
      ),
    );
  }
}

class ChildProfileScreen extends ConsumerWidget {
  final String childId;

  const ChildProfileScreen({super.key, required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final matches = ref.watch(childrenProvider).where((c) => c.id == childId).toList();

    if (matches.isEmpty || !permissions.canAccessChild(user, matches.first)) {
      return AppShell(
        title: 'Child Profile',
        child: ErrorStateView(
          title: 'Record Unavailable',
          message: 'This child record either does not exist or is restricted for your role.',
          onRetry: () => context.go('/children'),
        ),
      );
    }

    final child = matches.first;
    final assessments = ref.watch(assessmentsProvider).where((a) => a.childId == child.id).toList();
    final notes = ref.watch(sessionNotesProvider).where((n) => n.childId == child.id).toList();
    final goals = ref.watch(therapyGoalsProvider).where((g) => g.childId == child.id).toList();
    final appointments = ref.watch(appointmentsProvider).where((a) => a.childId == child.id).toList();
    final invoices = ref.watch(invoicesProvider).where((i) => i.childId == child.id).toList();

    return AppShell(
      title: '${child.fullName} (${child.childCode})',
      child: DefaultTabController(
        length: 9,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              color: Theme.of(context).cardTheme.color,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          child.fullName[0],
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(child.fullName, style: Theme.of(context).textTheme.headlineSmall),
                            Text(
                              '${child.childCode} • ${AppFormatters.ageFromDob(child.dateOfBirth)} • ${child.branchName} • ${child.assignedTherapistName}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      StatusBadge.fromStatus(child.status.label),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(text: 'Overview'),
                      Tab(text: 'Parents'),
                      Tab(text: 'Assessment'),
                      Tab(text: 'Therapy'),
                      Tab(text: 'Goals'),
                      Tab(text: 'Attendance'),
                      Tab(text: 'Reports'),
                      Tab(text: 'Documents'),
                      Tab(text: 'Billing'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // 1. Overview
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Child Information', style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 12),
                              _InfoRow('Child ID', child.childCode),
                              _InfoRow('Date of Birth', '${AppFormatters.date(child.dateOfBirth)} (${AppFormatters.ageFromDob(child.dateOfBirth)})'),
                              _InfoRow('Gender', child.gender),
                              _InfoRow('Branch', child.branchName),
                              _InfoRow('Referral Source', child.referralSource),
                              _InfoRow('Assigned Therapist', child.assignedTherapistName),
                              _InfoRow('Therapy Categories', child.therapyCategories.join(', ')),
                              _InfoRow('Registration Date', AppFormatters.date(child.registrationDate)),
                              const Divider(height: 24),
                              Text('Medical History', style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 4),
                              Text(child.medicalHistory.isEmpty ? 'No medical alerts recorded.' : child.medicalHistory),
                              const SizedBox(height: 12),
                              Text('Development History', style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 4),
                              Text(child.developmentHistory.isEmpty ? 'Standard developmental intake completed.' : child.developmentHistory),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 2. Parents
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Parent & Guardian Details', style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 12),
                              _InfoRow('Primary Parent / Guardian', child.parentName),
                              if (child.secondaryGuardian.isNotEmpty)
                                _InfoRow('Secondary Guardian', child.secondaryGuardian),
                              _InfoRow('Contact Number', child.contactNumber),
                              _InfoRow('Email', child.email),
                              _InfoRow('Residential Address', child.address),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 3. Assessment
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: assessments.isEmpty
                        ? const [EmptyStateView(icon: Icons.assignment_outlined, title: 'No Assessments', message: 'No assessments logged for this child yet.')]
                        : assessments
                            .map((a) => Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(a.developmentArea, style: const TextStyle(fontWeight: FontWeight.w700))),
                                            StatusBadge.fromStatus(a.status),
                                          ],
                                        ),
                                        Text('${a.templateName} • ${a.therapistName} • ${AppFormatters.date(a.assessmentDate)}',
                                            style: Theme.of(context).textTheme.bodySmall),
                                        const SizedBox(height: 8),
                                        Text('Observations: ${a.observations}'),
                                        Text('Strengths: ${a.strengths}'),
                                        Text('Recommendations: ${a.recommendations}'),
                                      ],
                                    ),
                                  ),
                                ))
                            .toList(),
                  ),
                  // 4. Therapy
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: notes.isEmpty
                        ? const [EmptyStateView(icon: Icons.psychology_outlined, title: 'No Session Notes', message: 'Therapy session notes will appear here.')]
                        : notes
                            .map((n) => Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${n.therapyCategory} • ${AppFormatters.dateTime(n.sessionDateTime)}',
                                            style: const TextStyle(fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 6),
                                        Text('Activities: ${n.activitiesPerformed}'),
                                        Text('Observations: ${n.observations}'),
                                        Text('Progress Rating: ${n.progressRating}/5'),
                                        Text('Next Plan: ${n.nextSessionPlan}'),
                                      ],
                                    ),
                                  ),
                                ))
                            .toList(),
                  ),
                  // 5. Goals
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: goals.isEmpty
                        ? const [EmptyStateView(icon: Icons.flag_outlined, title: 'No Therapy Goals', message: 'Assigned therapy goals will be tracked here.')]
                        : goals
                            .map((g) => Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w700))),
                                            StatusBadge.fromStatus(g.status),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text('${g.category} • Target: ${AppFormatters.date(g.targetDate)}'),
                                        const SizedBox(height: 8),
                                        LinearProgressIndicator(value: g.progressPercent / 100, color: AppColors.primary),
                                      ],
                                    ),
                                  ),
                                ))
                            .toList(),
                  ),
                  // 6. Attendance
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Attendance Rate: ${child.attendanceRate.toStringAsFixed(1)}%',
                                  style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 10),
                              ...appointments.map((a) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text('${a.therapyType} — ${AppFormatters.dateTime(a.dateTime)}'),
                                    subtitle: Text(a.therapistName),
                                    trailing: StatusBadge.fromStatus(a.status.label),
                                  )),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 7. Reports
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.primary),
                          title: const Text('Quarterly Therapy Progress Report (Q4 2026)'),
                          subtitle: Text('Prepared by ${child.assignedTherapistName}'),
                          trailing: OutlinedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Progress report exported (mock PDF).')),
                              );
                            },
                            child: const Text('Download'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 8. Documents
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: child.documents.isEmpty
                        ? const [EmptyStateView(icon: Icons.folder_open, title: 'No Uploaded Documents', message: 'Upload referral letters, reports, or consent forms.')]
                        : child.documents
                            .map((d) => Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: ListTile(
                                    leading: const Icon(Icons.description_outlined, color: AppColors.secondary),
                                    title: Text(d.title),
                                    subtitle: Text('${d.category} • Uploaded ${AppFormatters.date(d.uploadedAt)} by ${d.uploadedBy}'),
                                    trailing: StatusBadge(label: d.fileType, tone: BadgeTone.info),
                                  ),
                                ))
                            .toList(),
                  ),
                  // 9. Billing
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: invoices.isEmpty
                        ? const [EmptyStateView(icon: Icons.receipt_long, title: 'No Invoices', message: 'Billing records for this child will appear here.')]
                        : invoices
                            .map((inv) => Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: ListTile(
                                    title: Text('${inv.invoiceNumber} — ${inv.description}'),
                                    subtitle: Text('Total: ${AppFormatters.inr(inv.totalAmount)} • Paid: ${AppFormatters.inr(inv.paidAmount)} • Due: ${AppFormatters.inr(inv.balanceDue)}'),
                                    trailing: StatusBadge.fromStatus(inv.status),
                                  ),
                                ))
                            .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}
