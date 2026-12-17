import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'System Settings',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: 'Appearance & SaaS Configuration',
                  subtitle: 'Theme preferences, multi-tenant readiness, and API integration status',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Theme Mode', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 10),
                        SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Light')),
                            ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Dark')),
                            ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('System')),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (set) {
                            if (set.isNotEmpty) {
                              ref.read(themeModeProvider.notifier).state = set.first;
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Backend Integration Readiness', style: Theme.of(context).textTheme.titleLarge),
                            ),
                            const StatusBadge(
                              label: ApiConstants.useMockRepositories ? 'Mock Mode Active' : 'Live Laravel API',
                              tone: BadgeTone.info,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text('Target Laravel REST API Base URL:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(ApiConstants.baseUrl, style: const TextStyle(color: AppColors.primary, fontSize: 13)),
                        const SizedBox(height: 10),
                        const Text(
                          'All UI screens consume Riverpod providers backed by abstract repository interfaces so Laravel Sanctum/Passport endpoints can be connected without rewriting widgets.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.verified_outlined, color: AppColors.primary),
                    title: Text(AppConstants.fullBrandName),
                    subtitle: Text('Official Website: ${AppConstants.websiteUrl}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
