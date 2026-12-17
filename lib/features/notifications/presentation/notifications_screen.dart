import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/notification_item.dart';
import '../../../data/repositories/app_state_providers.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(notificationsProvider);
    final filtered = _filter == 'All'
        ? all
        : all.where((n) => n.type.label == _filter).toList();
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Notifications & Communication',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Notification Centre (${all.where((n) => !n.isRead).length} Unread)',
              subtitle: 'Appointment reminders, parent messages, staff announcements, and payment alerts',
              trailing: OutlinedButton.icon(
                onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('Mark All Read'),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'All',
                ...NotificationType.values.map((t) => t.label),
              ].map((label) {
                return ChoiceChip(
                  label: Text(label),
                  selected: _filter == label,
                  onSelected: (_) => setState(() => _filter = label),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ...filtered.map((n) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: (n.isRead ? AppColors.textSecondary : AppColors.primary)
                          .withValues(alpha: 0.14),
                      child: Icon(
                        n.isRead ? Icons.notifications_none : Icons.notifications_active,
                        color: n.isRead ? AppColors.textSecondary : AppColors.primary,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: TextStyle(
                              fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                            ),
                          ),
                        ),
                        StatusBadge(
                          label: n.type.label,
                          tone: n.isRead ? BadgeTone.neutral : BadgeTone.info,
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${n.body}\n${AppFormatters.dateTime(n.createdAt)}'),
                    ),
                    isThreeLine: true,
                    onTap: () => ref.read(notificationsProvider.notifier).toggleRead(n.id),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
