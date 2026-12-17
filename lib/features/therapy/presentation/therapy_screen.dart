import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/repositories/app_state_providers.dart';

class TherapyScreen extends ConsumerWidget {
  const TherapyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(therapyGoalsProvider);
    final notes = ref.watch(sessionNotesProvider);
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Therapy Services, Goals & Notes',
      child: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Container(
              color: Theme.of(context).cardTheme.color,
              child: const TabBar(
                tabs: [
                  Tab(text: 'Services & Categories'),
                  Tab(text: 'Therapy Goals'),
                  Tab(text: 'Session Notes'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Services
                  ListView(
                    padding: EdgeInsets.all(pad),
                    children: [
                      const SectionHeader(
                        title: 'Bright Steps Therapy Disciplines',
                        subtitle: 'Standard durations and INR session fees across centres',
                      ),
                      const SizedBox(height: 14),
                      ...MockData.therapyServices.map((srv) => Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                                child: const Icon(Icons.psychology_outlined, color: AppColors.primary),
                              ),
                              title: Text('${srv.category} — ${srv.name}', style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('${srv.description}\nDuration: ${srv.defaultDurationMinutes} mins'),
                              ),
                              isThreeLine: true,
                              trailing: Text(
                                AppFormatters.inr(srv.standardFee),
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary),
                              ),
                            ),
                          )),
                    ],
                  ),
                  // Goals
                  ListView(
                    padding: EdgeInsets.all(pad),
                    children: goals.map((g) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('${g.childName} • ${g.title}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                    ),
                                    StatusBadge.fromStatus(g.status),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${g.category} • Criteria: ${g.targetCriteria}', style: Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Slider(
                                        value: g.progressPercent.clamp(0, 100),
                                        min: 0,
                                        max: 100,
                                        divisions: 20,
                                        activeColor: AppColors.primary,
                                        label: '${g.progressPercent.round()}%',
                                        onChanged: (v) => ref.read(therapyGoalsProvider.notifier).updateProgress(g.id, v),
                                      ),
                                    ),
                                    Text('${g.progressPercent.round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )).toList(),
                  ),
                  // Session Notes
                  ListView(
                    padding: EdgeInsets.all(pad),
                    children: notes.map((n) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('${n.childName} • ${n.therapyCategory}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                    ),
                                    StatusBadge(label: 'Progress ${n.progressRating}/5', tone: BadgeTone.success),
                                  ],
                                ),
                                Text('${n.therapistName} • ${AppFormatters.dateTime(n.sessionDateTime)} (${n.durationMinutes} mins)',
                                    style: Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: 8),
                                Text('Activities: ${n.activitiesPerformed}'),
                                Text('Observations: ${n.observations}'),
                                Text('Child Response: ${n.childResponse}'),
                                Text('Next Session Plan: ${n.nextSessionPlan}', style: const TextStyle(fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        )).toList(),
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
