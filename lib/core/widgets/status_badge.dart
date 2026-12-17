import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';

enum BadgeTone { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeTone tone;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
    this.icon,
  });

  factory StatusBadge.fromStatus(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('paid') ||
        lower.contains('active') ||
        lower.contains('completed') ||
        lower.contains('achieved') ||
        lower.contains('available')) {
      return StatusBadge(label: status, tone: BadgeTone.success);
    }
    if (lower.contains('pending') ||
        lower.contains('partial') ||
        lower.contains('waiting') ||
        lower.contains('hold') ||
        lower.contains('review')) {
      return StatusBadge(label: status, tone: BadgeTone.warning);
    }
    if (lower.contains('cancel') ||
        lower.contains('overdue') ||
        lower.contains('no show') ||
        lower.contains('inactive') ||
        lower.contains('unpaid')) {
      return StatusBadge(label: status, tone: BadgeTone.error);
    }
    if (lower.contains('checked in') ||
        lower.contains('in progress') ||
        lower.contains('scheduled')) {
      return StatusBadge(label: status, tone: BadgeTone.info);
    }
    return StatusBadge(label: status, tone: BadgeTone.neutral);
  }

  Color _foreground() {
    switch (tone) {
      case BadgeTone.success:
        return AppColors.success;
      case BadgeTone.warning:
        return AppColors.warning;
      case BadgeTone.error:
        return AppColors.error;
      case BadgeTone.info:
        return AppColors.info;
      case BadgeTone.neutral:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = _foreground();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
