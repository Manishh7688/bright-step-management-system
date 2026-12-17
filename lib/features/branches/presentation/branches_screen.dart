import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/branch.dart';
import '../../../data/repositories/app_state_providers.dart';

class BranchesScreen extends ConsumerWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider);
    final children = ref.watch(childrenProvider);
    final staff = ref.watch(staffProvider);
    final pad = ResponsiveLayout.pagePadding(context);

    return AppShell(
      title: 'Centre / Branch Management',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Bright Steps Centres (${branches.length})',
              subtitle: 'Manage active branches, targets, staff allocation, and add new locations dynamically',
              trailing: ElevatedButton.icon(
                onPressed: () => _showBranchDialog(context, ref),
                icon: const Icon(Icons.add_business, size: 18),
                label: const Text('Add Branch'),
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 1100
                    ? 3
                    : (constraints.maxWidth >= 700 ? 2 : 1);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: branches.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 268,
                  ),
                  itemBuilder: (context, index) {
                    final branch = branches[index];
                    final branchChildren =
                        children.where((c) => c.branchId == branch.id).length;
                    final branchStaff =
                        staff.where((s) => s.branchId == branch.id).length;
                    final branchTherapists = staff
                        .where((s) => s.branchId == branch.id && s.isTherapist)
                        .length;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.location_city, color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(branch.name, style: Theme.of(context).textTheme.titleLarge),
                                      Text(branch.code, style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                StatusBadge.fromStatus(branch.isActive ? 'Active' : 'Inactive'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              branch.address,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Manager: ${branch.managerName} • ${branch.contact}',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                            ),
                            const Spacer(),
                            const Divider(),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _MiniMetric(label: 'Children', value: '$branchChildren'),
                                _MiniMetric(label: 'Therapists', value: '$branchTherapists'),
                                _MiniMetric(label: 'Staff', value: '$branchStaff'),
                                _MiniMetric(
                                  label: 'Revenue',
                                  value: AppFormatters.inrCompact(branch.monthlyRevenue),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _showBranchDialog(context, ref, existing: branch),
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  label: const Text('Edit'),
                                ),
                                const SizedBox(width: 4),
                                TextButton.icon(
                                  onPressed: () => _showBranchDetailsSheet(
                                    context,
                                    branch,
                                    branchChildren,
                                    branchStaff,
                                  ),
                                  icon: const Icon(Icons.visibility_outlined, size: 16),
                                  label: const Text('Details'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBranchDialog(BuildContext context, WidgetRef ref, {Branch? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? 'BS-NEW');
    final cityCtrl = TextEditingController(text: existing?.city ?? 'Rajasthan');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final contactCtrl = TextEditingController(text: existing?.contact ?? '+91 98290 ');
    final managerCtrl = TextEditingController(text: existing?.managerName ?? '');
    final targetCtrl = TextEditingController(
      text: (existing?.monthlyTarget ?? 350000).toStringAsFixed(0),
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add New Bright Steps Centre' : 'Edit ${existing.name}'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Branch Name (e.g. Jaipur)')),
                const SizedBox(height: 12),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Branch Code')),
                const SizedBox(height: 12),
                TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City & State')),
                const SizedBox(height: 12),
                TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Full Address')),
                const SizedBox(height: 12),
                TextField(controller: contactCtrl, decoration: const InputDecoration(labelText: 'Contact Number')),
                const SizedBox(height: 12),
                TextField(controller: managerCtrl, decoration: const InputDecoration(labelText: 'Centre Manager Name')),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Monthly Target (INR)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final target = double.tryParse(targetCtrl.text.trim()) ?? 350000;
              if (existing == null) {
                ref.read(branchesProvider.notifier).addBranch(
                      Branch(
                        id: 'br_${DateTime.now().millisecondsSinceEpoch}',
                        code: codeCtrl.text.trim(),
                        name: nameCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        address: addressCtrl.text.trim().isEmpty
                            ? cityCtrl.text.trim()
                            : addressCtrl.text.trim(),
                        contact: contactCtrl.text.trim(),
                        email: '${nameCtrl.text.trim().toLowerCase()}@brightsteps.in',
                        managerName: managerCtrl.text.trim().isEmpty
                            ? 'Unassigned'
                            : managerCtrl.text.trim(),
                        monthlyTarget: target,
                        monthlyRevenue: 125000,
                        enquiriesCount: 6,
                        establishedDate: DateTime.now(),
                      ),
                    );
              } else {
                ref.read(branchesProvider.notifier).updateBranch(
                      existing.copyWith(
                        code: codeCtrl.text.trim(),
                        name: nameCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        address: addressCtrl.text.trim(),
                        contact: contactCtrl.text.trim(),
                        managerName: managerCtrl.text.trim(),
                        monthlyTarget: target,
                      ),
                    );
              }
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Create Centre' : 'Save Changes'),
          ),
        ],
      ),
    );
  }

  void _showBranchDetailsSheet(
    BuildContext context,
    Branch branch,
    int childCount,
    int staffCount,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${branch.name} (${branch.code})', style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(branch.address),
            const SizedBox(height: 12),
            Text('Centre Manager: ${branch.managerName}'),
            Text('Contact: ${branch.contact} • ${branch.email}'),
            Text('Established: ${AppFormatters.date(branch.establishedDate)}'),
            Text('Registered Children: $childCount • Assigned Staff: $staffCount'),
            Text('Monthly Revenue: ${AppFormatters.inr(branch.monthlyRevenue)} / Target: ${AppFormatters.inr(branch.monthlyTarget)}'),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
