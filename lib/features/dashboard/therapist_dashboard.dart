import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/responsive/responsive_layout.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/care_insights_widgets.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/appointment.dart';
import '../../data/models/child.dart';
import '../../data/models/therapy.dart';
import '../../data/repositories/app_state_providers.dart';
import '../authentication/auth_provider.dart';

class TherapistDashboard extends ConsumerWidget {
  const TherapistDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final therapistId = user?.therapistId ?? 'stf_1';

    final assignedChildren = ref
        .watch(childrenProvider)
        .where((c) => c.assignedTherapistId == therapistId)
        .toList();
    final myAppointments = ref
        .watch(appointmentsProvider)
        .where((a) => a.therapistId == therapistId)
        .toList();
    final myNotes = ref
        .watch(sessionNotesProvider)
        .where((n) => n.therapistId == therapistId)
        .toList();

    final now = DateTime.now();
    final todaySessions = myAppointments
        .where((a) =>
            a.dateTime.year == now.year &&
            a.dateTime.month == now.month &&
            a.dateTime.day == now.day)
        .toList();
    final completed = myAppointments.where((a) => a.status == AppointmentStatus.completed).length;
    final upcoming = myAppointments.where((a) => a.status == AppointmentStatus.scheduled).length;
    final pendingNotes = (completed - myNotes.length).clamp(0, 99);

    final pad = ResponsiveLayout.pagePadding(context);
    final kpiCols = ResponsiveLayout.gridColumns(context, mobile: 2, tablet: 3, desktop: 5);

    return AppShell(
      title: 'Therapist Clinical Workspace',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Welcome, ${user?.name ?? 'Therapist'}',
              subtitle: 'Showing only your assigned children and clinical sessions',
              trailing: ElevatedButton.icon(
                onPressed: assignedChildren.isEmpty
                    ? null
                    : () => _openSessionNoteDialog(context, ref, assignedChildren, therapistId, user?.name ?? 'Therapist'),
                icon: const Icon(Icons.note_add_outlined, size: 18),
                label: const Text('New Session Note'),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: kpiCols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: ResponsiveLayout.isMobile(context) ? 1.2 : 1.4,
              children: [
                KpiCard(title: "Today's Sessions", value: '${todaySessions.length}', icon: Icons.today_outlined),
                KpiCard(title: 'Assigned Children', value: '${assignedChildren.length}', icon: Icons.child_care_outlined, accentColor: AppColors.secondary),
                KpiCard(title: 'Completed Sessions', value: '$completed', icon: Icons.check_circle_outline, accentColor: AppColors.success),
                KpiCard(title: 'Upcoming Sessions', value: '$upcoming', icon: Icons.schedule_outlined, accentColor: const Color(0xFF5B8DEF)),
                KpiCard(title: 'Pending Notes', value: '$pendingNotes', icon: Icons.edit_note_outlined, accentColor: AppColors.warning),
              ],
            ),
            const SizedBox(height: 22),
            if (ResponsiveLayout.isDesktop(context))
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: DevelopmentalDomainProgressCard(
                      title: 'Caseload Developmental Progress',
                      subtitle: 'Baseline intake vs. latest therapy observations across assigned children',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: CareFocusRecommendationsCard(
                      title: 'Next-Session Clinical Priorities',
                      subtitle: 'Structured carryover cues for therapist & parent alignment',
                    ),
                  ),
                ],
              )
            else ...[
              const DevelopmentalDomainProgressCard(
                title: 'Caseload Developmental Progress',
                subtitle: 'Baseline intake vs. latest therapy observations across assigned children',
              ),
              const SizedBox(height: 16),
              const CareFocusRecommendationsCard(
                title: 'Next-Session Clinical Priorities',
                subtitle: 'Structured carryover cues for therapist & parent alignment',
              ),
            ],
            const SizedBox(height: 16),
            const ClinicMediaPreviewStrip(
              title: 'Therapy Reference Videos & Clinic Moments',
              subtitle: 'Shareable guided exercises and Bright Steps session highlights',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Assigned Children (${assignedChildren.length})',
                      subtitle: 'Tap any child to open clinical profile, goals, and session history',
                      trailing: TextButton(
                        onPressed: () => context.go('/therapy'),
                        child: const Text('Goals & Notes'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...assignedChildren.map((c) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                            child: Text(c.fullName[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                          ),
                          title: Text('${c.fullName} (${c.childCode})', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${AppFormatters.ageFromDob(c.dateOfBirth)} • ${c.therapyCategories.join(', ')}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusBadge.fromStatus(c.status.label),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () => context.go('/children/${c.id}'),
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Recent Therapy Session Notes',
                      subtitle: 'Clinical observations, progress ratings, and next session plans',
                    ),
                    const SizedBox(height: 12),
                    ...myNotes.map((n) => Container(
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
                                      '${n.childName} • ${n.therapyCategory}',
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: 'Rating ${n.progressRating}/5',
                                    tone: BadgeTone.success,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${AppFormatters.dateTime(n.sessionDateTime)} • ${n.durationMinutes} mins',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Text('Activities: ${n.activitiesPerformed}', style: const TextStyle(fontSize: 13)),
                              Text('Observations: ${n.observations}', style: const TextStyle(fontSize: 13)),
                              Text('Next Plan: ${n.nextSessionPlan}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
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

  void _openSessionNoteDialog(
    BuildContext context,
    WidgetRef ref,
    List<ChildRecord> assignedChildren,
    String therapistId,
    String therapistName,
  ) {
    ChildRecord selectedChild = assignedChildren.first;
    final activitiesCtrl = TextEditingController();
    final observationsCtrl = TextEditingController();
    final responseCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();
    final nextPlanCtrl = TextEditingController();
    int rating = 4;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Create Therapy Session Note'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<ChildRecord>(
                    value: selectedChild,
                    decoration: const InputDecoration(labelText: 'Assigned Child'),
                    items: assignedChildren
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.fullName)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlgState(() => selectedChild = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: activitiesCtrl, decoration: const InputDecoration(labelText: 'Activities Performed')),
                  const SizedBox(height: 12),
                  TextField(controller: observationsCtrl, decoration: const InputDecoration(labelText: 'Clinical Observations')),
                  const SizedBox(height: 12),
                  TextField(controller: responseCtrl, decoration: const InputDecoration(labelText: 'Child Response')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Progress Rating (1–5): '),
                      Expanded(
                        child: Slider(
                          value: rating.toDouble(),
                          min: 1,
                          max: 5,
                          divisions: 4,
                          activeColor: AppColors.primary,
                          label: '$rating/5',
                          onChanged: (v) => setDlgState(() => rating = v.round()),
                        ),
                      ),
                      Text('$rating/5', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  TextField(controller: remarksCtrl, decoration: const InputDecoration(labelText: 'Therapist Remarks')),
                  const SizedBox(height: 12),
                  TextField(controller: nextPlanCtrl, decoration: const InputDecoration(labelText: 'Next Session Plan')),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                ref.read(sessionNotesProvider.notifier).addNote(
                      TherapySessionNote(
                        id: 'sn_${DateTime.now().millisecondsSinceEpoch}',
                        childId: selectedChild.id,
                        childName: selectedChild.fullName,
                        therapistId: therapistId,
                        therapistName: therapistName,
                        branchId: selectedChild.branchId,
                        therapyCategory: selectedChild.therapyCategories.first,
                        sessionDateTime: DateTime.now(),
                        durationMinutes: 45,
                        goalsAddressed: const ['Individualized Therapy Goal'],
                        activitiesPerformed: activitiesCtrl.text.trim().isEmpty
                            ? 'Structured guided therapy session'
                            : activitiesCtrl.text.trim(),
                        observations: observationsCtrl.text.trim().isEmpty
                            ? 'Good engagement throughout session.'
                            : observationsCtrl.text.trim(),
                        childResponse: responseCtrl.text.trim().isEmpty
                            ? 'Cooperative and responsive.'
                            : responseCtrl.text.trim(),
                        progressRating: rating,
                        therapistRemarks: remarksCtrl.text.trim(),
                        nextSessionPlan: nextPlanCtrl.text.trim().isEmpty
                            ? 'Continue progressive milestone activities.'
                            : nextPlanCtrl.text.trim(),
                      ),
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Session note saved.')),
                );
              },
              child: const Text('Save Note'),
            ),
          ],
        ),
      ),
    );
  }
}
