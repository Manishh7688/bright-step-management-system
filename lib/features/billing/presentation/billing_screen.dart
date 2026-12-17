import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/role_permission_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/kpi_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/models/billing.dart';
import '../../../data/repositories/app_state_providers.dart';
import '../../authentication/auth_provider.dart';

class BillingScreen extends ConsumerWidget {
  const BillingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final permissions = ref.watch(rolePermissionServiceProvider);
    final enforcedBranch = permissions.enforcedBranchId(user, ref.watch(selectedBranchIdProvider));

    final invoices = ref
        .watch(invoicesProvider)
        .where((i) => enforcedBranch == null || i.branchId == enforcedBranch)
        .toList();
    final payments = ref
        .watch(paymentsProvider)
        .where((p) => enforcedBranch == null || p.branchId == enforcedBranch)
        .toList();
    final expenses = ref
        .watch(expensesProvider)
        .where((e) => enforcedBranch == null || e.branchId == enforcedBranch)
        .toList();

    final totalBilled = invoices.fold<double>(0, (s, i) => s + i.totalAmount);
    final totalCollected = invoices.fold<double>(0, (s, i) => s + i.paidAmount);
    final totalPending = invoices.fold<double>(0, (s, i) => s + i.balanceDue);
    final totalExpenses = expenses.fold<double>(0, (s, e) => s + e.amount);

    final pad = ResponsiveLayout.pagePadding(context);
    final cols = ResponsiveLayout.gridColumns(context, mobile: 2, tablet: 2, desktop: 4);

    return AppShell(
      title: 'Billing & Accounts (INR)',
      child: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Container(
              color: Theme.of(context).cardTheme.color,
              child: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: 'Invoices & Dues'),
                  Tab(text: 'Payments & Receipts'),
                  Tab(text: 'Fee Plans'),
                  Tab(text: 'Expenses'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Invoices
                  SingleChildScrollView(
                    padding: EdgeInsets.all(pad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GridView.count(
                          crossAxisCount: cols,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: ResponsiveLayout.isMobile(context) ? 1.25 : 1.6,
                          children: [
                            KpiCard(title: 'Total Billed', value: AppFormatters.inr(totalBilled), icon: Icons.receipt_outlined),
                            KpiCard(title: 'Collected', value: AppFormatters.inr(totalCollected), icon: Icons.check_circle_outline, accentColor: AppColors.success),
                            KpiCard(title: 'Outstanding', value: AppFormatters.inr(totalPending), icon: Icons.pending_actions_outlined, accentColor: AppColors.warning),
                            KpiCard(title: 'Expenses', value: AppFormatters.inr(totalExpenses), icon: Icons.outbound_outlined, accentColor: AppColors.error),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SectionHeader(
                          title: 'Invoices (${invoices.length})',
                          subtitle: 'Collect partial or full INR payments and auto-generate receipts',
                        ),
                        const SizedBox(height: 12),
                        ...invoices.map((inv) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                title: Text('${inv.invoiceNumber} • ${inv.childName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  '${inv.description}\n${inv.branchName} • Total: ${AppFormatters.inr(inv.totalAmount)} • Paid: ${AppFormatters.inr(inv.paidAmount)} • Due: ${AppFormatters.inr(inv.balanceDue)}',
                                ),
                                isThreeLine: true,
                                trailing: Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusBadge.fromStatus(inv.status),
                                    if (inv.balanceDue > 0)
                                      ElevatedButton(
                                        onPressed: () => _showCollectPaymentDialog(context, ref, inv, user?.name ?? 'Staff'),
                                        child: const Text('Collect'),
                                      ),
                                  ],
                                ),
                              ),
                            )),
                      ],
                    ),
                  ),
                  // Payments
                  ListView(
                    padding: EdgeInsets.all(pad),
                    children: payments
                        .map((p) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.primaryLight,
                                  child: Icon(Icons.receipt_long, color: AppColors.primary),
                                ),
                                title: Text('${p.receiptNumber} — ${p.childName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${p.method} • ${p.branchName} • Collected by ${p.collectedBy} on ${AppFormatters.dateTime(p.paidAt)}'),
                                trailing: Text(
                                  AppFormatters.inr(p.amount),
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success, fontSize: 15),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  // Fee Plans
                  ListView(
                    padding: EdgeInsets.all(pad),
                    children: MockData.feePlans
                        .map((fp) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(fp.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${fp.therapyCategory} • ${fp.sessionsIncluded} sessions • ${fp.billingCycle}'),
                                trailing: Text(
                                  AppFormatters.inr(fp.amount),
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  // Expenses
                  ListView(
                    padding: EdgeInsets.all(pad),
                    children: expenses
                        .map((e) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.error.withValues(alpha: 0.12),
                                  child: const Icon(Icons.outbound, color: AppColors.error),
                                ),
                                title: Text('${e.category} — ${e.branchName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${e.description} • ${AppFormatters.date(e.date)} by ${e.recordedBy}'),
                                trailing: Text(
                                  AppFormatters.inr(e.amount),
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.error),
                                ),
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

  void _showCollectPaymentDialog(
    BuildContext context,
    WidgetRef ref,
    InvoiceRecord inv,
    String collectedBy,
  ) {
    final amountCtrl = TextEditingController(text: inv.balanceDue.toStringAsFixed(0));
    String method = AppConstants.paymentMethods.first;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Collect Payment — ${inv.invoiceNumber}'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Child: ${inv.childName} • Balance Due: ${AppFormatters.inr(inv.balanceDue)}'),
                const SizedBox(height: 14),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount Received (INR)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: method,
                  decoration: const InputDecoration(labelText: 'Payment Mode'),
                  items: AppConstants.paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) => setDlgState(() => method = v ?? 'UPI'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountCtrl.text.trim()) ?? inv.balanceDue;
                if (amt <= 0) return;
                ref.read(invoicesProvider.notifier).recordPayment(inv.id, amt);
                final rcptNum = 'RCPT-2026-${8800 + ref.read(paymentsProvider).length + 1}';
                ref.read(paymentsProvider.notifier).addPayment(
                      PaymentRecord(
                        id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
                        receiptNumber: rcptNum,
                        invoiceId: inv.id,
                        childId: inv.childId,
                        childName: inv.childName,
                        branchId: inv.branchId,
                        branchName: inv.branchName,
                        amount: amt,
                        method: method,
                        paidAt: DateTime.now(),
                        collectedBy: collectedBy,
                      ),
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Payment ${AppFormatters.inr(amt)} recorded • Receipt $rcptNum created.')),
                );
              },
              child: const Text('Record & Issue Receipt'),
            ),
          ],
        ),
      ),
    );
  }
}
