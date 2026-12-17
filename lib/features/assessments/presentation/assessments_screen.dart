import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../core/services/role_permission_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/assessment.dart';
import '../../../data/models/child.dart';
import '../../../data/repositories/app_state_providers.dart';
import '../../authentication/auth_provider.dart';

class AssessmentsScreen extends ConsumerWidget {
  const AssessmentsScreen({super.key});

  static const List<String> _templates = [
    'Speech & Communication Intake Template',
    'Sensory & Motor Intake Template',
    'Social-Emotional & Play Observation Template',
    'Early Milestone Developmental Template',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final enforcedBranch = permissions.enforcedBranchId(user, ref.watch(selectedBranchIdProvider));

    final list = ref.watch(assessmentsProvider).where((a) {
      if (enforcedBranch != null && a.branchId != enforcedBranch) return false;
      return true;
    }).toList();

    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Assessment Management',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Developmental Assessments (${list.length})',
              subtitle: 'Configurable observation templates with strengths, support areas, and recommendations',
              trailing: permissions.hasPermission(user, AppPermission.manageAssessments)
                  ? ElevatedButton.icon(
                      onPressed: () => _showNewAssessmentDialog(context, ref),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New Assessment'),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            ...list.map((a) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('${a.childName} — ${a.developmentArea}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            ),
                            StatusBadge.fromStatus(a.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${a.templateName} • ${a.therapistName} • Assessed: ${AppFormatters.date(a.assessmentDate)} • Follow-up: ${AppFormatters.date(a.followUpDate)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 10),
                        Text('Observations: ${a.observations}'),
                        const SizedBox(height: 4),
                        Text('Strengths: ${a.strengths}'),
                        const SizedBox(height: 4),
                        Text('Areas Needing Support: ${a.areasNeedingSupport}'),
                        const SizedBox(height: 4),
                        Text('Recommendations: ${a.recommendations}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _showNewAssessmentDialog(BuildContext context, WidgetRef ref) {
    final children = ref.read(childrenProvider);
    ChildRecord selectedChild = children.first;
    String template = _templates.first;
    final areaCtrl = TextEditingController(text: 'Expressive & Receptive Communication');
    final obsCtrl = TextEditingController();
    final strengthsCtrl = TextEditingController();
    final supportCtrl = TextEditingController();
    final recCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('New Assessment Record'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<ChildRecord>(
                    value: selectedChild,
                    decoration: const InputDecoration(labelText: 'Child'),
                    items: children.map((c) => DropdownMenuItem(value: c, child: Text(c.fullName))).toList(),
                    onChanged: (v) {
                      if (v != null) setDlgState(() => selectedChild = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: template,
                    decoration: const InputDecoration(labelText: 'Assessment Template'),
                    items: _templates.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setDlgState(() => template = v ?? template),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: areaCtrl, decoration: const InputDecoration(labelText: 'Development Area')),
                  const SizedBox(height: 12),
                  TextField(controller: obsCtrl, decoration: const InputDecoration(labelText: 'Observations')),
                  const SizedBox(height: 12),
                  TextField(controller: strengthsCtrl, decoration: const InputDecoration(labelText: 'Strengths')),
                  const SizedBox(height: 12),
                  TextField(controller: supportCtrl, decoration: const InputDecoration(labelText: 'Areas Needing Support')),
                  const SizedBox(height: 12),
                  TextField(controller: recCtrl, decoration: const InputDecoration(labelText: 'Recommendations')),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                ref.read(assessmentsProvider.notifier).addAssessment(
                      AssessmentRecord(
                        id: 'asm_${DateTime.now().millisecondsSinceEpoch}',
                        childId: selectedChild.id,
                        childName: selectedChild.fullName,
                        branchId: selectedChild.branchId,
                        therapistId: selectedChild.assignedTherapistId,
                        therapistName: selectedChild.assignedTherapistName,
                        templateName: template,
                        developmentArea: areaCtrl.text.trim(),
                        assessmentDate: DateTime.now(),
                        observations: obsCtrl.text.trim().isEmpty ? 'Initial intake observation recorded.' : obsCtrl.text.trim(),
                        strengths: strengthsCtrl.text.trim().isEmpty ? 'Engaged and curious.' : strengthsCtrl.text.trim(),
                        areasNeedingSupport: supportCtrl.text.trim().isEmpty ? 'Structured skill practice.' : supportCtrl.text.trim(),
                        recommendations: recCtrl.text.trim().isEmpty ? 'Follow up in 90 days.' : recCtrl.text.trim(),
                        followUpDate: DateTime.now().add(const Duration(days: 90)),
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save Assessment'),
            ),
          ],
        ),
      ),
    );
  }
}
